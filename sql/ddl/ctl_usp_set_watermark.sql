/* =====================================================================
   AgriMeca — base agrimeca-sap
   ctl.usp_set_watermark : seule porte d'écriture d'ADF dans le schéma ctl

   Appelée par l'activité sp_set_watermark de pl_ingest_sap, après une copie
   réussie. Dans une seule transaction :
     - refuse un filigrane qui recule (THROW 50002) ;
     - met à jour ctl.watermark (état courant) ;
     - ajoute une ligne dans ctl.copy_log (historique).

   À exécuter après ctl_watermark.sql et ctl_copy_log.sql.
   Rejouable (CREATE OR ALTER).
   ===================================================================== */

-- 1. Procédure
CREATE OR ALTER PROCEDURE ctl.usp_set_watermark
    @source_system   NVARCHAR(30),
    @table_name      NVARCHAR(100),
    @watermark_value NVARCHAR(20)  = NULL,  -- NULL pour une table en mode full : l'ancienne valeur est gardée
    @copied_count    BIGINT        = NULL,
    @run_id          NVARCHAR(64)  = NULL,
    -- ajoutés pour le journal ; facultatifs, donc l'ancien appel d'ADF fonctionne toujours
    @load_date       DATE          = NULL,
    @copy_seconds    INT           = NULL,
    @file_name       NVARCHAR(260) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;   -- toute erreur annule la transaction entière

    DECLARE @old_value NVARCHAR(20), @load_mode NVARCHAR(12);

    BEGIN TRANSACTION;

    -- Lecture de l'état actuel, ligne verrouillée jusqu'à la fin de la transaction
    SELECT @old_value = watermark_value,
           @load_mode = load_mode
    FROM ctl.watermark WITH (UPDLOCK, HOLDLOCK)
    WHERE source_system = @source_system AND table_name = @table_name;

    IF @load_mode IS NULL
        THROW 50001, 'Table absente de ctl.watermark.', 1;

    -- Garde-fou : un filigrane ne recule jamais (sinon le passage suivant recopierait des lignes).
    -- Avec @watermark_value NULL, la comparaison vaut UNKNOWN : pas d'erreur pour les tables en full.
    IF @watermark_value < @old_value
        THROW 50002, 'Le nouveau filigrane est antérieur au filigrane actuel.', 1;

    UPDATE ctl.watermark
       SET watermark_value   = COALESCE(@watermark_value, watermark_value),
           last_copied_count = @copied_count,
           updated_at_utc    = SYSUTCDATETIME(),
           updated_by_run_id = @run_id
     WHERE source_system = @source_system AND table_name = @table_name;

    -- Le journal et le filigrane avancent ensemble, ou pas du tout
    INSERT INTO ctl.copy_log (run_id, load_date, source_system, table_name, load_mode,
                              window_from, window_to, rows_copied, copy_seconds, file_name)
    VALUES (@run_id, @load_date, @source_system, @table_name, @load_mode,
            CASE WHEN @load_mode = 'incremental' THEN @old_value END,
            CASE WHEN @load_mode = 'incremental' THEN COALESCE(@watermark_value, @old_value) END,
            @copied_count, @copy_seconds, @file_name);

    COMMIT TRANSACTION;
END;
GO

-- 2. ADF lit déjà (db_datareader) ; il peut seulement exécuter la procédure
GRANT EXECUTE ON OBJECT::ctl.usp_set_watermark TO [adf-agrimeca-charles];
GO