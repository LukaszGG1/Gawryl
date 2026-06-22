/* =============================================================
   Table: dbo.Investor
   Inwestor (uczestnik funduszu). Nabywa i umarza jednostki przez
   tabele Subscription / Redemption. Dane wyłącznie syntetyczne.
   ============================================================= */
CREATE TABLE dbo.Investor
(
    InvestorId   INT           NOT NULL CONSTRAINT PK_Investor PRIMARY KEY,
    InvestorCode NVARCHAR(20)  NOT NULL CONSTRAINT UQ_Investor_Code UNIQUE,
    InvestorName NVARCHAR(120) NOT NULL,
    Country      CHAR(2)       NOT NULL
);
