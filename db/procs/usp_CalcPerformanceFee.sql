/* =============================================================
   Procedure: dbo.usp_CalcPerformanceFee
   Oblicza opłatę za sukces (performance fee) dla klasy jednostek
   na dany dzień, z uwzględnieniem progu (hurdle) i high-water mark.

   Reguła domenowa (uproszczona):
     HWM       = najwyższy dotychczasowy NavPerUnit
     próg      = HWM × (1 + HurdleRateBps/10000)
     jeśli bieżący NavPerUnit > próg:
        fee = (bieżący NavPerUnit − HWM) × jednostki × PerformanceFeeBps/10000
     w przeciwnym razie fee = 0

   Wejście:  @ShareClassId, @AsOfDate
   Wyjście:  jeden wiersz z wyliczoną opłatą i składnikami.
   ============================================================= */
CREATE PROCEDURE dbo.usp_CalcPerformanceFee
    @ShareClassId INT,
    @AsOfDate     DATE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @perfBps   INT,
            @hurdleBps INT;

    SELECT @perfBps   = sc.PerformanceFeeBps,
           @hurdleBps = sc.HurdleRateBps
    FROM dbo.ShareClass AS sc
    WHERE sc.ShareClassId = @ShareClassId;

    -- Bieżące NAV (najświeższa wycena o dacie <= @AsOfDate)
    DECLARE @nav DECIMAL(18,2) =
        (SELECT TOP (1) v.NetAssetValue
         FROM dbo.Valuation AS v
         WHERE v.ShareClassId  = @ShareClassId
           AND v.ValuationDate <= @AsOfDate
         ORDER BY v.ValuationDate DESC);

    -- Jednostki w obrocie
    DECLARE @units DECIMAL(18,4) =
        ISNULL((SELECT SUM(s.Units) FROM dbo.Subscription AS s
                WHERE s.ShareClassId = @ShareClassId AND s.TradeDate <= @AsOfDate), 0)
      - ISNULL((SELECT SUM(r.Units) FROM dbo.Redemption AS r
                WHERE r.ShareClassId = @ShareClassId AND r.TradeDate <= @AsOfDate), 0);

    -- Bieżący NavPerUnit (przeliczany na potrzeby opłaty)
    DECLARE @navPerUnit DECIMAL(18,6) = @nav / @units;

    -- High-water mark
    DECLARE @hwm DECIMAL(18,6) =
        (SELECT TOP (1) v.NavPerUnit
         FROM dbo.Valuation AS v
         WHERE v.ShareClassId  = @ShareClassId
           AND v.ValuationDate < @AsOfDate
         ORDER BY v.ValuationDate DESC);

    -- Próg z hurdle
    DECLARE @threshold DECIMAL(18,6) = @hwm * (1 + @hurdleBps / 10000.0);

    DECLARE @fee DECIMAL(18,2) =
        CASE
            WHEN @navPerUnit > @threshold
                THEN (@navPerUnit - @hwm) * @units * @perfBps / 10000.0
            ELSE 0
        END;

    SELECT
        @ShareClassId AS ShareClassId,
        @AsOfDate     AS AsOfDate,
        @nav          AS NetAssetValue,
        @units        AS UnitsOutstanding,
        @navPerUnit   AS NavPerUnit,
        @hwm          AS HighWaterMark,
        @threshold    AS HurdleThreshold,
        @fee          AS PerformanceFee;
END;
