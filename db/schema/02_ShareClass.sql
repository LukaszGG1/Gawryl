/* =============================================================
   Table: dbo.ShareClass
   Klasa jednostek uczestnictwa w ramach funduszu. Tu mieszkają
   parametry opłat: ManagementFeeBps, PerformanceFeeBps, HurdleRateBps
   (wszystkie w punktach bazowych, bps; 100 bps = 1,00%).
   ============================================================= */
CREATE TABLE dbo.ShareClass
(
    ShareClassId     INT           NOT NULL CONSTRAINT PK_ShareClass PRIMARY KEY,
    FundId           INT           NOT NULL CONSTRAINT FK_ShareClass_Fund REFERENCES dbo.Fund(FundId),
    ShareClassCode   NVARCHAR(30)  NOT NULL CONSTRAINT UQ_ShareClass_Code UNIQUE,
    ClassName        NVARCHAR(50)  NOT NULL,
    Currency         CHAR(3)       NOT NULL,
    ManagementFeeBps INT           NOT NULL,   -- opłata za zarządzanie (bps)
    PerformanceFeeBps INT          NOT NULL,   -- opłata za sukces (bps)
    HurdleRateBps    INT           NOT NULL    -- próg rentowności / hurdle (bps)
);
