/* =====================================================================
   AgriMeca — base agrimeca-sap
   Schéma ctl : filigranes de l'extraction incrémentale ADF (pl_ingest_sap)

   1. schéma ctl
   2. table ctl.watermark : une ligne par table SAP extraite
   3. procédure ctl.usp_set_watermark : seule porte d'écriture pour ADF
   4. droit EXECUTE pour l'identité managée d'ADF
   5. les 15 tables SAP (8 incrémentales, 7 en full)
   6. contrôles

   Rejouable : chaque objet n'est créé que s'il n'existe pas, et l'insertion
   des 15 tables ne touche pas aux lignes déjà présentes (donc aux filigranes).
   À exécuter avec le compte administrateur Entra de la base.
   ===================================================================== */

-- 1. Schéma de contrôle
IF SCHEMA_ID('ctl') IS NULL EXEC('CREATE SCHEMA ctl');
GO

-- 2. Table des filigranes
IF OBJECT_ID('ctl.watermark', 'U') IS NULL
CREATE TABLE ctl.watermark (
    source_system      NVARCHAR(30)  NOT NULL,             -- 'sap'
    table_name         NVARCHAR(100) NOT NULL,             -- nom exact dans le schéma sap
    load_mode          NVARCHAR(12)  NOT NULL,             -- 'incremental' ou 'full'
    watermark_column   NVARCHAR(100) NULL,                 -- NULL en mode full
    watermark_format   NVARCHAR(20)  NULL,                 -- 'yyyyMMdd' ou 'yyyyMMddHHmmss'
    watermark_value    NVARCHAR(20)  NULL,                 -- dernière borne haute extraite
    is_active          BIT           NOT NULL DEFAULT 1,
    last_copied_count  BIGINT        NULL,
    updated_at_utc     DATETIME2(3)  NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_by_run_id  NVARCHAR(64)  NULL,                 -- @pipeline().RunId de l'exécution ADF
    CONSTRAINT pk_watermark PRIMARY KEY (source_system, table_name),
    CONSTRAINT ck_load_mode CHECK (load_mode IN ('incremental', 'full')),
    CONSTRAINT ck_incremental_has_column CHECK (
        load_mode = 'full' OR (watermark_column IS NOT NULL AND watermark_format IS NOT NULL))
);
GO

-- 3. Seule porte d'écriture pour ADF
CREATE OR ALTER PROCEDURE ctl.usp_set_watermark
    @source_system   NVARCHAR(30),
    @table_name      NVARCHAR(100),
    @watermark_value NVARCHAR(20) = NULL,   -- NULL pour une table en mode full : l'ancienne valeur est gardée
    @copied_count    BIGINT       = NULL,
    @run_id          NVARCHAR(64) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- Garde-fou : un filigrane ne recule jamais (sinon le passage suivant recopierait des lignes).
    -- Avec @watermark_value NULL, la comparaison vaut UNKNOWN : pas d'erreur pour les tables en full.
    IF EXISTS (SELECT 1 FROM ctl.watermark
               WHERE source_system = @source_system AND table_name = @table_name
                 AND @watermark_value < watermark_value)
        THROW 50002, 'Le nouveau filigrane est antérieur au filigrane actuel.', 1;

    UPDATE ctl.watermark
       SET watermark_value   = COALESCE(@watermark_value, watermark_value),
           last_copied_count = @copied_count,
           updated_at_utc    = SYSUTCDATETIME(),
           updated_by_run_id = @run_id
     WHERE source_system = @source_system AND table_name = @table_name;

    IF @@ROWCOUNT = 0
        THROW 50001, 'Table absente de ctl.watermark.', 1;
END;
GO

-- 4. ADF lit déjà (db_datareader) ; il peut seulement exécuter la procédure
GRANT EXECUTE ON OBJECT::ctl.usp_set_watermark TO [adf-agrimeca-charles];
GO

-- 5. Les 15 tables : filigrane initial en zéros, à la longueur du format (le premier passage prend tout)
INSERT INTO ctl.watermark (source_system, table_name, load_mode, watermark_column, watermark_format, watermark_value)
SELECT v.source_system, v.table_name, v.load_mode, v.watermark_column, v.watermark_format, v.watermark_value
FROM (VALUES
 ('sap', 'EKKO_po_headers',         'incremental', 'LASTCHANGEDATETIME', 'yyyyMMddHHmmss', '00000000000000'),
 ('sap', 'VBAK_sales_headers',      'incremental', 'UPD_TMSTMP',         'yyyyMMddHHmmss', '00000000000000'),
 ('sap', 'MARA_materials',          'incremental', 'LAEDA',              'yyyyMMdd',       '00000000'),
 ('sap', 'MSEG_goods_movements',    'incremental', 'CPUDT_MKPF',         'yyyyMMdd',       '00000000'),
 ('sap', 'EKPO_po_items',           'incremental', 'AEDAT',              'yyyyMMdd',       '00000000'),
 ('sap', 'VBAP_sales_items',        'incremental', 'AEDAT',              'yyyyMMdd',       '00000000'),
 ('sap', 'AFKO_production_orders',  'incremental', 'AEDAT',              'yyyyMMdd',       '00000000'),
 ('sap', 'STPO_bom_items',          'incremental', 'AEDAT',              'yyyyMMdd',       '00000000'),
 ('sap', 'T001W_plants',            'full', NULL, NULL, NULL),
 ('sap', 'T001L_storage_locations', 'full', NULL, NULL, NULL),
 ('sap', 'T179T_prodh_texts',       'full', NULL, NULL, NULL),
 ('sap', 'MARC_plant_materials',    'full', NULL, NULL, NULL),
 ('sap', 'LFA1_suppliers',          'full', NULL, NULL, NULL),
 ('sap', 'KNA1_dealers',            'full', NULL, NULL, NULL),
 ('sap', 'ADR6_emails',             'full', NULL, NULL, NULL)
) AS v (source_system, table_name, load_mode, watermark_column, watermark_format, watermark_value)
WHERE NOT EXISTS (SELECT 1 FROM ctl.watermark w
                  WHERE w.source_system = v.source_system AND w.table_name = v.table_name);
GO

-- 6. Contrôles
-- a. Toute table déclarée existe dans le schéma sap (attendu : 0 ligne)
SELECT w.table_name AS table_inconnue
FROM ctl.watermark w
LEFT JOIN INFORMATION_SCHEMA.TABLES t
       ON t.TABLE_SCHEMA = 'sap' AND t.TABLE_NAME = w.table_name
WHERE t.TABLE_NAME IS NULL;

-- b. Contenu (attendu : 15 lignes, 8 incremental et 7 full)
SELECT * FROM ctl.watermark ORDER BY load_mode, table_name;

/* ---------------------------------------------------------------------
   Remise à zéro manuelle (rejouer tout l'historique), à lancer à la main
   seulement, après avoir vidé landing/sap. La procédure refuse de reculer,
   d'où cette mise à jour directe par l'administrateur :

UPDATE ctl.watermark
   SET watermark_value   = REPLICATE('0', LEN(watermark_format)),
       last_copied_count = NULL,
       updated_at_utc    = SYSUTCDATETIME(),
       updated_by_run_id = 'reset manuel'
 WHERE source_system = 'sap' AND load_mode = 'incremental';
   --------------------------------------------------------------------- */
