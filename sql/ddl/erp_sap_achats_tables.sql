-- AgriMeca v3 : achats SAP dans Azure SQL (base agrimeca-sap, schéma sap)
-- Même règles que erp_s001_sap_tables.sql : textes élargis, clé primaire avec MANDT, pas de clé étrangère.

-- En-têtes de commande d'achat (3 M)
DROP TABLE IF EXISTS sap.EKKO_po_headers;
CREATE TABLE sap.EKKO_po_headers (
    MANDT                NVARCHAR(20) NOT NULL,
    EBELN                NVARCHAR(20) NOT NULL,
    BUKRS                NVARCHAR(20) NULL,
    BSTYP                NVARCHAR(20) NULL,
    BSART                NVARCHAR(20) NULL,
    LOEKZ                NVARCHAR(20) NULL,
    STATU                NVARCHAR(20) NULL,
    AEDAT                NVARCHAR(20) NULL,
    ERNAM                NVARCHAR(24) NULL,
    LIFNR                NVARCHAR(20) NULL,
    SPRAS                NVARCHAR(20) NULL,
    ZTERM                NVARCHAR(20) NULL,
    EKORG                NVARCHAR(20) NULL,
    EKGRP                NVARCHAR(20) NULL,
    WAERS                NVARCHAR(20) NULL,
    WKURS                NVARCHAR(24) NULL,
    BEDAT                NVARCHAR(20) NULL,
    INCO1                NVARCHAR(20) NULL,
    INCO2                NVARCHAR(56) NULL,
    FRGKE                NVARCHAR(20) NULL,
    PROCSTAT             NVARCHAR(20) NULL,
    LASTCHANGEDATETIME   NVARCHAR(28) NULL,
    ZZ_LEGACY_REF        NVARCHAR(20) NULL,
    ZZ_LEGACY_BEDAT      NVARCHAR(20) NULL,
    CONSTRAINT PK_EKKO_po_headers PRIMARY KEY (MANDT, EBELN)
);
GO

-- Postes de commande d'achat + échéancier EKET (15 M)
DROP TABLE IF EXISTS sap.EKPO_po_items;
CREATE TABLE sap.EKPO_po_items (
    MANDT                NVARCHAR(20) NOT NULL,
    EBELN                NVARCHAR(20) NOT NULL,
    EBELP                NVARCHAR(20) NOT NULL,
    LOEKZ                NVARCHAR(20) NULL,
    STATU                NVARCHAR(20) NULL,
    AEDAT                NVARCHAR(20) NULL,
    TXZ01                NVARCHAR(80) NULL,
    MATNR                NVARCHAR(36) NULL,
    BUKRS                NVARCHAR(20) NULL,
    WERKS                NVARCHAR(20) NULL,
    LGORT                NVARCHAR(20) NULL,
    MATKL                NVARCHAR(20) NULL,
    KNTTP                NVARCHAR(20) NULL,
    PSTYP                NVARCHAR(20) NULL,
    MENGE                NVARCHAR(34) NULL,
    MEINS                NVARCHAR(20) NULL,
    BPRME                NVARCHAR(20) NULL,
    NETPR                NVARCHAR(30) NULL,
    PEINH                NVARCHAR(20) NULL,
    NETWR                NVARCHAR(34) NULL,
    MWSKZ                NVARCHAR(20) NULL,
    WEPOS                NVARCHAR(20) NULL,
    REPOS                NVARCHAR(20) NULL,
    ELIKZ                NVARCHAR(20) NULL,
    EINDT                NVARCHAR(20) NULL,
    SLFDT                NVARCHAR(20) NULL,
    WEMNG                NVARCHAR(34) NULL,
    CONSTRAINT PK_EKPO_po_items PRIMARY KEY (MANDT, EBELN, EBELP)
);
GO
