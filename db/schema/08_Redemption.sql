/* =============================================================
   Table: dbo.Redemption
   Umorzenie (wypłata) jednostek przez inwestora w danej klasie.
   Units – liczba umorzonych jednostek; Amount – kwota wypłaty.
   ============================================================= */
CREATE TABLE dbo.Redemption
(
    RedemptionId INT            NOT NULL CONSTRAINT PK_Redemption PRIMARY KEY,
    ShareClassId INT            NOT NULL CONSTRAINT FK_Redemption_ShareClass REFERENCES dbo.ShareClass(ShareClassId),
    InvestorId   INT            NOT NULL CONSTRAINT FK_Redemption_Investor REFERENCES dbo.Investor(InvestorId),
    TradeDate    DATE           NOT NULL,
    Units        DECIMAL(18,4)  NOT NULL,
    Amount       DECIMAL(18,2)  NOT NULL
);
