/* =============================================================
   Table: dbo.PriceEOD
   Kurs zamknięcia instrumentu na koniec dnia (End Of Day).
   Para (InstrumentId, PriceDate) jest unikalna.
   ============================================================= */
CREATE TABLE dbo.PriceEOD
(
    PriceEodId   INT            NOT NULL CONSTRAINT PK_PriceEOD PRIMARY KEY,
    InstrumentId INT            NOT NULL CONSTRAINT FK_PriceEOD_Instrument REFERENCES dbo.Instrument(InstrumentId),
    PriceDate    DATE           NOT NULL,
    ClosePrice   DECIMAL(18,6)  NOT NULL,
    CONSTRAINT UQ_PriceEOD_Instrument_Date UNIQUE (InstrumentId, PriceDate)
);
