/* =============================================================
   Table: dbo.Valuation
   Dzienna wycena klasy jednostek.
     NetAssetValue – wartość aktywów netto (NAV) klasy na dzień.
     NavPerUnit    – NAV na jednostkę = NetAssetValue / jednostki w obrocie.
                     NULL dopuszczalne, gdy jednostek w obrocie brak (=0).
   Para (ShareClassId, ValuationDate) jest unikalna.
   ============================================================= */
CREATE TABLE dbo.Valuation
(
    ValuationId    INT            NOT NULL CONSTRAINT PK_Valuation PRIMARY KEY,
    ShareClassId   INT            NOT NULL CONSTRAINT FK_Valuation_ShareClass REFERENCES dbo.ShareClass(ShareClassId),
    ValuationDate  DATE           NOT NULL,
    NetAssetValue  DECIMAL(18,2)  NOT NULL,
    NavPerUnit     DECIMAL(18,6)  NULL,
    CONSTRAINT UQ_Valuation_ShareClass_Date UNIQUE (ShareClassId, ValuationDate)
);
