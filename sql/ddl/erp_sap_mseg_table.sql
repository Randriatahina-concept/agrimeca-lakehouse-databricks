-- AgriMeca v3 : mouvements de marchandises SAP (MKPF + MSEG) dans Azure SQL (base agrimeca-sap, schéma sap)
-- Mêmes règles : textes élargis, clé primaire avec MANDT, pas de clé étrangère.

DROP TABLE IF EXISTS sap.MSEG_goods_movements;
CREATE TABLE sap.MSEG_goods_movements (
    MANDT        NVARCHAR(20) NOT NULL,
    MBLNR        NVARCHAR(20) NOT NULL,
    MJAHR        NVARCHAR(20) NOT NULL,
    ZEILE        NVARCHAR(20) NOT NULL,
    BWART        NVARCHAR(20) NULL,
    XAUTO        NVARCHAR(20) NULL,
    MATNR        NVARCHAR(36) NULL,
    WERKS        NVARCHAR(20) NULL,
    LGORT        NVARCHAR(20) NULL,
    CHARG        NVARCHAR(20) NULL,
    SOBKZ        NVARCHAR(20) NULL,
    LIFNR        NVARCHAR(20) NULL,
    KUNNR        NVARCHAR(20) NULL,
    SHKZG        NVARCHAR(20) NULL,
    WAERS        NVARCHAR(20) NULL,
    DMBTR        NVARCHAR(30) NULL,
    MENGE        NVARCHAR(30) NULL,
    MEINS        NVARCHAR(20) NULL,
    ERFMG        NVARCHAR(30) NULL,
    ERFME        NVARCHAR(20) NULL,
    EBELN        NVARCHAR(20) NULL,
    EBELP        NVARCHAR(20) NULL,
    KDAUF        NVARCHAR(20) NULL,
    KDPOS        NVARCHAR(20) NULL,
    AUFNR        NVARCHAR(24) NULL,
    SMBLN        NVARCHAR(20) NULL,
    SGTXT        NVARCHAR(100) NULL,
    BUDAT_MKPF   NVARCHAR(20) NULL,
    CPUDT_MKPF   NVARCHAR(20) NULL,
    CPUTM_MKPF   NVARCHAR(20) NULL,
    USNAM_MKPF   NVARCHAR(24) NULL,
    XBLNR_MKPF   NVARCHAR(32) NULL,
    CONSTRAINT PK_MSEG_goods_movements PRIMARY KEY (MANDT, MBLNR, MJAHR, ZEILE)
);
