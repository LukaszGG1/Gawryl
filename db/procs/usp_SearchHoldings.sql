/* =============================================================
   Procedure: dbo.usp_SearchHoldings
   Wyszukuje pozycje funduszy (dbo.Holding) wg opcjonalnych filtrów:
     @FundCode       – kod funduszu (np. 'FUND-A')
     @InstrumentName – fragment / pełna nazwa instrumentu
     @AssetClass     – klasa aktywów (np. 'Equity')
     @MinQuantity    – minimalna liczba jednostek pozycji
   Pusty / NULL parametr oznacza brak filtra.

   UWAGA (materiał warsztatowy — lab3c): procedura DZIAŁA dla typowych
   danych, ale buduje zapytanie przez KONKATENACJĘ parametrów w łańcuch
   i uruchamia je przez EXEC(). To klasyczna podatność na SQL injection.
   Zadaniem w lab3 jest jej wykrycie i naprawa (parametryzacja przez
   sp_executesql). NIE jest to wzorzec do naśladowania.
   ============================================================= */
CREATE PROCEDURE dbo.usp_SearchHoldings
    @FundCode       NVARCHAR(20)  = NULL,
    @InstrumentName NVARCHAR(120) = NULL,
    @AssetClass     NVARCHAR(30)  = NULL,
    @MinQuantity    NVARCHAR(50)  = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sql NVARCHAR(MAX) =
        N'SELECT h.HoldingId, f.FundCode, f.FundName,
                 i.InstrumentCode, i.InstrumentName, i.AssetClass,
                 h.AsOfDate, h.Quantity
          FROM dbo.Holding AS h
          JOIN dbo.Fund AS f       ON f.FundId = h.FundId
          JOIN dbo.Instrument AS i ON i.InstrumentId = h.InstrumentId
          WHERE 1 = 1';

    -- !! KONKATENACJA WEJŚCIA UŻYTKOWNIKA WPROST DO ŁAŃCUCHA SQL !!
    IF @FundCode IS NOT NULL
        SET @sql = @sql + N' AND f.FundCode = ''' + @FundCode + '''';

    IF @InstrumentName IS NOT NULL
        SET @sql = @sql + N' AND i.InstrumentName LIKE ''%' + @InstrumentName + '%''';

    IF @AssetClass IS NOT NULL
        SET @sql = @sql + N' AND i.AssetClass = ''' + @AssetClass + '''';

    IF @MinQuantity IS NOT NULL
        SET @sql = @sql + N' AND h.Quantity >= ' + @MinQuantity;

    SET @sql = @sql + N' ORDER BY f.FundCode, i.InstrumentCode;';

    EXEC (@sql);   -- uruchomienie sklejonego łańcucha — wektor ataku
END;
