/* =============================================================
   Table: dbo.Instrument
   Instrument finansowy, w który inwestuje fundusz (akcja, obligacja,
   instrument pieniężny). InstrumentCode np. 'INSTR-001'.
   ============================================================= */
CREATE TABLE dbo.Instrument
(
    InstrumentId   INT           NOT NULL CONSTRAINT PK_Instrument PRIMARY KEY,
    InstrumentCode NVARCHAR(20)  NOT NULL CONSTRAINT UQ_Instrument_Code UNIQUE,
    InstrumentName NVARCHAR(120) NOT NULL,
    AssetClass     NVARCHAR(30)  NOT NULL,   -- np. 'Equity', 'Bond', 'MoneyMarket'
    Currency       CHAR(3)       NOT NULL
);
