/* =============================================================
   Table: dbo.Fund
   Fundusz inwestycyjny (jednostka nadrzędna). Jeden wiersz = jeden fundusz.
   FundId  – surogat (klucz techniczny).
   FundCode – kod biznesowy widoczny w domenie, np. 'FUND-A'.
   ============================================================= */
CREATE TABLE dbo.Fund
(
    FundId        INT           NOT NULL CONSTRAINT PK_Fund PRIMARY KEY,
    FundCode      NVARCHAR(20)  NOT NULL CONSTRAINT UQ_Fund_FundCode UNIQUE,
    FundName      NVARCHAR(100) NOT NULL,
    BaseCurrency  CHAR(3)       NOT NULL,
    InceptionDate DATE          NOT NULL
);
