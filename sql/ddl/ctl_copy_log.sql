/* =====================================================================
   AgriMeca — base agrimeca-sap
   ctl.copy_log : journal des copies de pl_ingest_sap

   Une ligne par table et par exécution, jamais modifiée ni supprimée
   (append-only). ctl.watermark garde l'état courant ; ctl.copy_log garde
   l'historique. Les lignes sont écrites par ctl.usp_set_watermark, dans la
   même transaction que le filigrane.

   À exécuter après ctl_watermark.sql. Rejouable.
   ===================================================================== */

-- 1. Journal des copies : append-only, une ligne par table et par exécution
IF OBJECT_ID('ctl.copy_log', 'U') IS NULL
CREATE TABLE ctl.copy_log (
    log_id          BIGINT IDENTITY(1,1) NOT NULL,
    run_id          NVARCHAR(64)  NULL,                 -- @pipeline().RunId de pl_ingest_sap
    load_date       DATE          NULL,                 -- journée traitée
    source_system   NVARCHAR(30)  NOT NULL,
    table_name      NVARCHAR(100) NOT NULL,
    load_mode       NVARCHAR(12)  NOT NULL,
    window_from     NVARCHAR(20)  NULL,                 -- filigrane avant la copie (exclu)
    window_to       NVARCHAR(20)  NULL,                 -- filigrane après la copie (inclus)
    rows_copied     BIGINT        NULL,
    copy_seconds    INT           NULL,
    file_name       NVARCHAR(260) NULL,
    logged_at_utc   DATETIME2(3)  NOT NULL CONSTRAINT df_copy_log_logged DEFAULT SYSUTCDATETIME(),
    CONSTRAINT pk_copy_log PRIMARY KEY (log_id)
);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_copy_log_table_date'
                                           AND object_id = OBJECT_ID('ctl.copy_log'))
CREATE NONCLUSTERED INDEX IX_copy_log_table_date ON ctl.copy_log (table_name, load_date);
GO

-- 2. Contrôles
-- a. Journal : les dernières copies (après un run de pl_ingest_sap : 15 lignes par run)
SELECT TOP (30) log_id, run_id, load_date, table_name, load_mode,
       window_from, window_to, rows_copied, copy_seconds, file_name, logged_at_utc
FROM ctl.copy_log
ORDER BY log_id DESC;

-- b. Journal : un run = autant de lignes que de tables actives (attendu : 15 par run_id)
SELECT run_id, load_date, COUNT(*) AS nb_tables, SUM(rows_copied) AS total_rows,
       MIN(logged_at_utc) AS debut, MAX(logged_at_utc) AS fin
FROM ctl.copy_log
GROUP BY run_id, load_date
ORDER BY fin DESC;