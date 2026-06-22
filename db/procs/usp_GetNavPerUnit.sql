/* =============================================================
   Procedure: dbo.usp_GetNavPerUnit
   Zwraca NAV na jednostkę dla klasy na dany dzień.

   Reguła domenowa:
     NavPerUnit = NetAssetValue / jednostki w obrocie

   Bierze najświeższą wycenę (NetAssetValue) o dacie <= @AsOfDate
   oraz jednostki w obrocie wg tej samej reguły co
   dbo.usp_GetUnitsOutstanding.

   WZORZEC BEZPIECZNEGO DZIELENIA: NULLIF(@units, 0) sprawia, że gdy
   jednostek w obrocie jest 0, wynik to NULL (a nie błąd dzielenia
   przez zero). Porównaj z dbo.usp_CalcPerformanceFee.
   ============================================================= */
CREATE PROCEDURE dbo.usp_GetNavPerUnit
    @ShareClassId INT,
    @AsOfDate     DATE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @nav DECIMAL(18,2) =
        (SELECT TOP (1) v.NetAssetValue
         FROM dbo.Valuation AS v
         WHERE v.ShareClassId  = @ShareClassId
           AND v.ValuationDate <= @AsOfDate
         ORDER BY v.ValuationDate DESC);

    DECLARE @subscribed DECIMAL(18,4) =
        ISNULL((SELECT SUM(s.Units) FROM dbo.Subscription AS s
                WHERE s.ShareClassId = @ShareClassId AND s.TradeDate <= @AsOfDate), 0);
    DECLARE @redeemed DECIMAL(18,4) =
        ISNULL((SELECT SUM(r.Units) FROM dbo.Redemption AS r
                WHERE r.ShareClassId = @ShareClassId AND r.TradeDate <= @AsOfDate), 0);

    DECLARE @units DECIMAL(18,4) = @subscribed - @redeemed;

    SELECT
        @ShareClassId                               AS ShareClassId,
        @AsOfDate                                   AS AsOfDate,
        @nav                                        AS NetAssetValue,
        @units                                      AS UnitsOutstanding,
        CAST(@nav / NULLIF(@units, 0) AS DECIMAL(18,6)) AS NavPerUnit;
END;
