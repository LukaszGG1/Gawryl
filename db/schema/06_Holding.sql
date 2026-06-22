/* =============================================================
   Table: dbo.Holding
   Pozycja funduszu w instrumencie na dany dzień (AsOfDate).
   Używana m.in. przez dbo.usp_SearchHoldings.
   ============================================================= */
CREATE TABLE dbo.Holding
(
    HoldingId    INT            NOT NULL CONSTRAINT PK_Holding PRIMARY KEY,
    FundId       INT            NOT NULL CONSTRAINT FK_Holding_Fund REFERENCES dbo.Fund(FundId),
    InstrumentId INT            NOT NULL CONSTRAINT FK_Holding_Instrument REFERENCES dbo.Instrument(InstrumentId),
    AsOfDate     DATE           NOT NULL,
    Quantity     DECIMAL(18,4)  NOT NULL
);
