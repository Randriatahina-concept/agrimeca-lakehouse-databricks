/* =====================================================================
   AgriMeca — base agrimeca-sap
   Index sur les colonnes de filigrane, pour l'extraction incrémentale ADF
   (pl_ingest_sap : WHERE <colonne> > '<ancien>' AND <colonne> <= '<borne>')

   Sans index, chaque extraction lit toute la table (MSEG ≈ 4 M lignes, VBAP ≈ 2,3 M)
   pour n'en garder que quelques milliers. Avec un index non cluster sur la colonne,
   SQL Server cherche directement la plage (Index Seek) puis lit les lignes trouvées
   dans la table (Key Lookup).

   Rejouable : chaque index n'est créé que s'il n'existe pas.
   À exécuter avec ton compte administrateur Entra (pas avec l'identité d'ADF).
   ===================================================================== */

-- 0. Situation avant : taille de la base et des tables concernées
SELECT t.name AS table_name,
       SUM(CASE WHEN p.index_id IN (0, 1) THEN p.rows END)          AS nb_lignes,
       CAST(SUM(a.used_pages) * 8 / 1024.0 AS DECIMAL(10, 1))        AS taille_mo
FROM sys.tables t
JOIN sys.schemas s          ON s.schema_id = t.schema_id AND s.name = 'sap'
JOIN sys.partitions p       ON p.object_id = t.object_id
JOIN sys.allocation_units a ON a.container_id = p.partition_id
GROUP BY t.name
ORDER BY taille_mo DESC;
GO

-- 1. Un index par table incrémentale, sur sa colonne de filigrane (lue dans ctl.watermark)
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_MSEG_CPUDT_MKPF')
    CREATE NONCLUSTERED INDEX IX_MSEG_CPUDT_MKPF   ON sap.MSEG_goods_movements (CPUDT_MKPF);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_VBAP_AEDAT')
    CREATE NONCLUSTERED INDEX IX_VBAP_AEDAT        ON sap.VBAP_sales_items (AEDAT);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_EKPO_AEDAT')
    CREATE NONCLUSTERED INDEX IX_EKPO_AEDAT        ON sap.EKPO_po_items (AEDAT);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_VBAK_UPD_TMSTMP')
    CREATE NONCLUSTERED INDEX IX_VBAK_UPD_TMSTMP   ON sap.VBAK_sales_headers (UPD_TMSTMP);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_EKKO_LASTCHANGEDATETIME')
    CREATE NONCLUSTERED INDEX IX_EKKO_LASTCHANGEDATETIME ON sap.EKKO_po_headers (LASTCHANGEDATETIME);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_STPO_AEDAT')
    CREATE NONCLUSTERED INDEX IX_STPO_AEDAT        ON sap.STPO_bom_items (AEDAT);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_AFKO_AEDAT')
    CREATE NONCLUSTERED INDEX IX_AFKO_AEDAT        ON sap.AFKO_production_orders (AEDAT);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_MARA_LAEDA')
    CREATE NONCLUSTERED INDEX IX_MARA_LAEDA        ON sap.MARA_materials (LAEDA);
GO

-- 2. Contrôle : chaque colonne de filigrane de ctl.watermark a son index (attendu : 8 lignes, toutes « oui »)
SELECT w.table_name, w.watermark_column,
       CASE WHEN i.name IS NULL THEN 'NON' ELSE 'oui' END AS indexee, i.name AS index_name
FROM ctl.watermark w
LEFT JOIN sys.indexes i
       ON i.object_id = OBJECT_ID('sap.' + w.table_name)
      AND i.index_id > 1
      AND EXISTS (SELECT 1 FROM sys.index_columns ic
                  JOIN sys.columns c ON c.object_id = ic.object_id AND c.column_id = ic.column_id
                  WHERE ic.object_id = i.object_id AND ic.index_id = i.index_id
                    AND ic.key_ordinal = 1 AND c.name = w.watermark_column)
WHERE w.load_mode = 'incremental'
ORDER BY w.table_name;
GO

-- 3. Statistiques à jour, pour que l'optimiseur estime bien la taille de la fenêtre
UPDATE STATISTICS sap.MSEG_goods_movements;
UPDATE STATISTICS sap.VBAP_sales_items;
UPDATE STATISTICS sap.EKPO_po_items;
GO
