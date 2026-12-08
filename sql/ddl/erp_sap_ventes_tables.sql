-- AgriMeca v3 : ventes SAP dans Azure SQL (base agrimeca-sap, schéma sap)
-- Mêmes règles : textes élargis, clé primaire avec MANDT, pas de clé étrangère.

-- En-têtes de commande de vente (5 M) ; BSTNK = parfois le n° de commande historique
DROP TABLE IF EXISTS sap.VBAK_sales_headers;
CREATE TABLE sap.VBAK_sales_headers (
    MANDT        NVARCHAR(20) NOT NULL,
    VBELN        NVARCHAR(20) NOT NULL,
    ERDAT        NVARCHAR(20) NULL,
    ERZET        NVARCHAR(20) NULL,
    ERNAM        NVARCHAR(24) NULL,
    AUDAT        NVARCHAR(20) NULL,
    VBTYP        NVARCHAR(20) NULL,
    AUART        NVARCHAR(20) NULL,
    AUGRU        NVARCHAR(20) NULL,
    NETWR        NVARCHAR(30) NULL,
    WAERK        NVARCHAR(20) NULL,
    VKORG        NVARCHAR(20) NULL,
    VTWEG        NVARCHAR(20) NULL,
    SPART        NVARCHAR(20) NULL,
    VKGRP        NVARCHAR(20) NULL,
    VKBUR        NVARCHAR(20) NULL,
    KUNNR        NVARCHAR(20) NULL,
    BSTNK        NVARCHAR(40) NULL,
    BSTDK        NVARCHAR(20) NULL,
    VDATU        NVARCHAR(20) NULL,
    LIFSK        NVARCHAR(20) NULL,
    FAKSK        NVARCHAR(20) NULL,
    AEDAT        NVARCHAR(20) NULL,
    UPD_TMSTMP   NVARCHAR(28) NULL,
    CONSTRAINT PK_VBAK_sales_headers PRIMARY KEY (MANDT, VBELN)
);

-- Postes de commande de vente (23 M)
DROP TABLE IF EXISTS sap.VBAP_sales_items;
CREATE TABLE sap.VBAP_sales_items (
    MANDT        NVARCHAR(20) NOT NULL,
    VBELN        NVARCHAR(20) NOT NULL,
    POSNR        NVARCHAR(20) NOT NULL,
    MATNR        NVARCHAR(36) NULL,
    MATKL        NVARCHAR(20) NULL,
    ARKTX        NVARCHAR(80) NULL,
    PSTYV        NVARCHAR(20) NULL,
    ABGRU        NVARCHAR(20) NULL,
    GBSTA        NVARCHAR(20) NULL,
    KWMENG       NVARCHAR(30) NULL,
    VRKME        NVARCHAR(20) NULL,
    MEINS        NVARCHAR(20) NULL,
    KPEIN        NVARCHAR(20) NULL,
    KMEIN        NVARCHAR(20) NULL,
    NETPR        NVARCHAR(30) NULL,
    NETWR        NVARCHAR(30) NULL,
    KZWI1        NVARCHAR(30) NULL,
    MWSBP        NVARCHAR(30) NULL,
    WAERK        NVARCHAR(20) NULL,
    WERKS        NVARCHAR(20) NULL,
    LGORT        NVARCHAR(20) NULL,
    VSTEL        NVARCHAR(20) NULL,
    PRCTR        NVARCHAR(20) NULL,
    SPART        NVARCHAR(20) NULL,
    ERDAT        NVARCHAR(20) NULL,
    ERNAM        NVARCHAR(24) NULL,
    AEDAT        NVARCHAR(20) NULL,
    CONSTRAINT PK_VBAP_sales_items PRIMARY KEY (MANDT, VBELN, POSNR)
);
