/* =============================================================
   Table: dbo.Subscription
   Nabycie (wpłata) jednostek przez inwestora w danej klasie.
   Units – liczba nabytych jednostek; Amount – kwota wpłaty.
   ============================================================= */
CREATE TABLE dbo.Subscription
(
    SubscriptionId INT            NOT NULL CONSTRAINT PK_Subscription PRIMARY KEY,
    ShareClassId   INT            NOT NULL CONSTRAINT FK_Subscription_ShareClass REFERENCES dbo.ShareClass(ShareClassId),
    InvestorId     INT            NOT NULL CONSTRAINT FK_Subscription_Investor REFERENCES dbo.Investor(InvestorId),
    TradeDate      DATE           NOT NULL,
    Units          DECIMAL(18,4)  NOT NULL,
    Amount         DECIMAL(18,2)  NOT NULL
);
