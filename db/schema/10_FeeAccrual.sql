/* =============================================================
   Table: dbo.FeeAccrual
   Naliczenie opłaty dla klasy jednostek na dany dzień.
     FeeType – rodzaj opłaty: 'Management' lub 'Performance'.
     Amount  – naliczona kwota.
   Tabela docelowa dla procedur naliczających opłaty (m.in.
   usp_CalcManagementFeeAccrual budowanej w lab3).
   ============================================================= */
CREATE TABLE dbo.FeeAccrual
(
    FeeAccrualId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_FeeAccrual PRIMARY KEY,
    ShareClassId INT            NOT NULL CONSTRAINT FK_FeeAccrual_ShareClass REFERENCES dbo.ShareClass(ShareClassId),
    AccrualDate  DATE           NOT NULL,
    FeeType      NVARCHAR(20)   NOT NULL,
    Amount       DECIMAL(18,2)  NOT NULL
);
