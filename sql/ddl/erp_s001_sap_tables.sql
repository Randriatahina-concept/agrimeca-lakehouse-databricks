-- =====================================================================
-- AgriMeca v3 : tables SAP dans Azure SQL (base erp_s001, schéma sap)
-- À exécuter une fois, connecté en Entra ID, avant le premier chargement.
-- Toutes les colonnes sont des textes : on stocke l'extrait brut, défauts compris.
-- Largeurs élargies par rapport à SAP pour accueillir les défauts injectés.
-- Pas de clé étrangère : SAP n'en déclare pas au niveau de la base non plus.
-- =====================================================================

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'sap') EXEC('CREATE SCHEMA sap');
GO

-- Usines (12) ; adresse non publiée (anonymisation)
DROP TABLE IF EXISTS sap.T001W_plants;
CREATE TABLE sap.T001W_plants (
    MANDT          NVARCHAR(20) NOT NULL,
    WERKS          NVARCHAR(20) NOT NULL,
    NAME1          NVARCHAR(70) NULL,
    BWKEY          NVARCHAR(20) NULL,
    KUNNR          NVARCHAR(20) NULL,
    LIFNR          NVARCHAR(20) NULL,
    FABKL          NVARCHAR(20) NULL,
    NAME2          NVARCHAR(70) NULL,
    STRAS          NVARCHAR(70) NULL,
    PFACH          NVARCHAR(20) NULL,
    PSTLZ          NVARCHAR(20) NULL,
    ORT01          NVARCHAR(70) NULL,
    EKORG          NVARCHAR(20) NULL,
    VKORG          NVARCHAR(20) NULL,
    CHAZV          NVARCHAR(20) NULL,
    KKOWK          NVARCHAR(20) NULL,
    KORDB          NVARCHAR(20) NULL,
    BEDPL          NVARCHAR(20) NULL,
    LAND1          NVARCHAR(20) NULL,
    REGIO          NVARCHAR(20) NULL,
    SPRAS          NVARCHAR(20) NULL,
    TXJCD          NVARCHAR(30) NULL,
    VTWEG          NVARCHAR(20) NULL,
    SPART          NVARCHAR(20) NULL,
    BUKRS          NVARCHAR(20) NULL,
    ADRNR          NVARCHAR(20) NULL,
    CONSTRAINT PK_T001W_plants PRIMARY KEY (MANDT, WERKS)
);
GO

-- Magasins (40)
DROP TABLE IF EXISTS sap.T001L_storage_locations;
CREATE TABLE sap.T001L_storage_locations (
    MANDT          NVARCHAR(20) NOT NULL,
    WERKS          NVARCHAR(20) NOT NULL,
    LGORT          NVARCHAR(20) NOT NULL,
    LGOBE          NVARCHAR(32) NULL,
    SPART          NVARCHAR(20) NULL,
    XLONG          NVARCHAR(20) NULL,
    XBUFX          NVARCHAR(20) NULL,
    DISKZ          NVARCHAR(20) NULL,
    XBLGO          NVARCHAR(20) NULL,
    XRESS          NVARCHAR(20) NULL,
    XHUPF          NVARCHAR(20) NULL,
    PARLG          NVARCHAR(20) NULL,
    VKORG          NVARCHAR(20) NULL,
    VTWEG          NVARCHAR(20) NULL,
    VSTEL          NVARCHAR(20) NULL,
    LIFNR          NVARCHAR(20) NULL,
    KUNNR          NVARCHAR(20) NULL,
    MESBS          NVARCHAR(20) NULL,
    MESST          NVARCHAR(20) NULL,
    OIH_LICNO      NVARCHAR(30) NULL,
    OIG_ITRFL      NVARCHAR(20) NULL,
    OIB_TNKASSIGN  NVARCHAR(20) NULL,
    CONSTRAINT PK_T001L_storage_locations PRIMARY KEY (MANDT, WERKS, LGORT)
);
GO

-- Articles SAP (210 k) : repris + créés dans SAP
DROP TABLE IF EXISTS sap.MARA_materials;
CREATE TABLE sap.MARA_materials (
    MANDT          NVARCHAR(20) NOT NULL,
    MATNR          NVARCHAR(36) NOT NULL,
    ERSDA          NVARCHAR(20) NULL,
    ERNAM          NVARCHAR(24) NULL,
    LAEDA          NVARCHAR(20) NULL,
    AENAM          NVARCHAR(24) NULL,
    PSTAT          NVARCHAR(30) NULL,
    LVORM          NVARCHAR(20) NULL,
    MTART          NVARCHAR(20) NULL,
    MBRSH          NVARCHAR(20) NULL,
    MATKL          NVARCHAR(20) NULL,
    BISMT          NVARCHAR(36) NULL,
    MEINS          NVARCHAR(20) NULL,
    ZEINR          NVARCHAR(44) NULL,
    BRGEW          NVARCHAR(26) NULL,
    NTGEW          NVARCHAR(26) NULL,
    GEWEI          NVARCHAR(20) NULL,
    VOLUM          NVARCHAR(26) NULL,
    VOLEH          NVARCHAR(20) NULL,
    SPART          NVARCHAR(20) NULL,
    EAN11          NVARCHAR(36) NULL,
    NUMTP          NVARCHAR(20) NULL,
    XCHPF          NVARCHAR(20) NULL,
    MSTAE          NVARCHAR(20) NULL,
    MSTDE          NVARCHAR(20) NULL,
    MTPOS_MARA     NVARCHAR(20) NULL,
    PRODH          NVARCHAR(36) NULL,
    MAKTX          NVARCHAR(80) NULL,
    CONSTRAINT PK_MARA_materials PRIMARY KEY (MANDT, MATNR)
);
GO

-- Article par usine (420 k)
DROP TABLE IF EXISTS sap.MARC_plant_materials;
CREATE TABLE sap.MARC_plant_materials (
    MANDT          NVARCHAR(20) NOT NULL,
    MATNR          NVARCHAR(36) NOT NULL,
    WERKS          NVARCHAR(20) NOT NULL,
    PSTAT          NVARCHAR(30) NULL,
    LVORM          NVARCHAR(20) NULL,
    MAABC          NVARCHAR(20) NULL,
    EKGRP          NVARCHAR(20) NULL,
    DISPO          NVARCHAR(20) NULL,
    DISMM          NVARCHAR(20) NULL,
    DISLS          NVARCHAR(20) NULL,
    MINBE          NVARCHAR(26) NULL,
    EISBE          NVARCHAR(26) NULL,
    BSTMI          NVARCHAR(26) NULL,
    BSTRF          NVARCHAR(26) NULL,
    BESKZ          NVARCHAR(20) NULL,
    SOBSL          NVARCHAR(20) NULL,
    LGPRO          NVARCHAR(20) NULL,
    PLIFZ          NVARCHAR(20) NULL,
    WEBAZ          NVARCHAR(20) NULL,
    FHORI          NVARCHAR(20) NULL,
    MMSTA          NVARCHAR(20) NULL,
    MMSTD          NVARCHAR(20) NULL,
    AUSDT          NVARCHAR(20) NULL,
    NFMAT          NVARCHAR(36) NULL,
    PRCTR          NVARCHAR(20) NULL,
    XCHAR          NVARCHAR(20) NULL,
    CONSTRAINT PK_MARC_plant_materials PRIMARY KEY (MANDT, MATNR, WERKS)
);
GO

-- Fournisseurs SAP (20 k) ; lien historique par ALTKN, sinon STCD1 = SIRET_TVA
DROP TABLE IF EXISTS sap.LFA1_suppliers;
CREATE TABLE sap.LFA1_suppliers (
    MANDT          NVARCHAR(20) NOT NULL,
    LIFNR          NVARCHAR(20) NOT NULL,
    LAND1          NVARCHAR(20) NULL,
    NAME1          NVARCHAR(70) NULL,
    NAME2          NVARCHAR(70) NULL,
    ORT01          NVARCHAR(70) NULL,
    PSTLZ          NVARCHAR(20) NULL,
    REGIO          NVARCHAR(20) NULL,
    SORTL          NVARCHAR(20) NULL,
    STRAS          NVARCHAR(70) NULL,
    ADRNR          NVARCHAR(20) NULL,
    KTOKK          NVARCHAR(20) NULL,
    SPRAS          NVARCHAR(20) NULL,
    STCD1          NVARCHAR(32) NULL,
    STCEG          NVARCHAR(40) NULL,
    TELF1          NVARCHAR(32) NULL,
    TELFX          NVARCHAR(62) NULL,
    BRSCH          NVARCHAR(20) NULL,
    KONZS          NVARCHAR(20) NULL,
    ALTKN          NVARCHAR(20) NULL,
    ERDAT          NVARCHAR(20) NULL,
    ERNAM          NVARCHAR(24) NULL,
    LOEVM          NVARCHAR(20) NULL,
    SPERR          NVARCHAR(20) NULL,
    SPERM          NVARCHAR(20) NULL,
    CONSTRAINT PK_LFA1_suppliers PRIMARY KEY (MANDT, LIFNR)
);
GO

-- Concessionnaires SAP (8 k)
DROP TABLE IF EXISTS sap.KNA1_dealers;
CREATE TABLE sap.KNA1_dealers (
    MANDT          NVARCHAR(20) NOT NULL,
    KUNNR          NVARCHAR(20) NOT NULL,
    LAND1          NVARCHAR(20) NULL,
    NAME1          NVARCHAR(70) NULL,
    NAME2          NVARCHAR(70) NULL,
    ORT01          NVARCHAR(70) NULL,
    PSTLZ          NVARCHAR(20) NULL,
    REGIO          NVARCHAR(20) NULL,
    SORTL          NVARCHAR(20) NULL,
    STRAS          NVARCHAR(70) NULL,
    TELF1          NVARCHAR(32) NULL,
    TELFX          NVARCHAR(62) NULL,
    ADRNR          NVARCHAR(20) NULL,
    KTOKD          NVARCHAR(20) NULL,
    KUKLA          NVARCHAR(20) NULL,
    BRSCH          NVARCHAR(20) NULL,
    BRAN1          NVARCHAR(20) NULL,
    SPRAS          NVARCHAR(20) NULL,
    STCEG          NVARCHAR(40) NULL,
    KONZS          NVARCHAR(20) NULL,
    ALTKN          NVARCHAR(20) NULL,
    ERDAT          NVARCHAR(20) NULL,
    ERNAM          NVARCHAR(24) NULL,
    LOEVM          NVARCHAR(20) NULL,
    AUFSD          NVARCHAR(20) NULL,
    FAKSD          NVARCHAR(20) NULL,
    LIFSD          NVARCHAR(20) NULL,
    CONSTRAINT PK_KNA1_dealers PRIMARY KEY (MANDT, KUNNR)
);
GO

-- E-mails des concessionnaires (12 k) ; 16 champs, comme la table réelle
DROP TABLE IF EXISTS sap.ADR6_emails;
CREATE TABLE sap.ADR6_emails (
    CLIENT         NVARCHAR(20) NOT NULL,
    ADDRNUMBER     NVARCHAR(20) NOT NULL,
    PERSNUMBER     NVARCHAR(20) NULL,
    DATE_FROM      NVARCHAR(20) NULL,
    CONSNUMBER     NVARCHAR(20) NOT NULL,
    FLGDEFAULT     NVARCHAR(20) NULL,
    FLG_NOUSE      NVARCHAR(20) NULL,
    HOME_FLAG      NVARCHAR(20) NULL,
    SMTP_ADDR      NVARCHAR(255) NULL,
    SMTP_SRCH      NVARCHAR(40) NULL,
    DFT_RECEIV     NVARCHAR(20) NULL,
    R3_USER        NVARCHAR(20) NULL,
    ENCODE         NVARCHAR(20) NULL,
    TNEF           NVARCHAR(20) NULL,
    VALID_FROM     NVARCHAR(28) NULL,
    VALID_TO       NVARCHAR(28) NULL,
    CONSTRAINT PK_ADR6_emails PRIMARY KEY (CLIENT, ADDRNUMBER, CONSNUMBER)
);
GO
