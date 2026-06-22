/* =============================================================
   Procedure: dbo.usp_GetUnitsOutstanding
   Zwraca liczbę jednostek w obrocie dla klasy na dany dzień.

   Reguła domenowa:
     jednostki w obrocie = Σ Subscription.Units − Σ Redemption.Units
                           dla TradeDate <= @AsOfDate

   ISNULL(...,0) zabezpiecza przypadek braku transakcji (SUM zwraca NULL).
   ============================================================= */
CREATE PROCEDURE dbo.usp_GetUnitsOutstanding
    @ShareClassId INT,
    @AsOfDate     DATE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @subscribed DECIMAL(18,4) =
        ISNULL((SELECT SUM(s.Units)
                FROM dbo.Subscription AS s
                WHERE s.ShareClassId = @ShareClassId
                  AND s.TradeDate   <= @AsOfDate), 0);

    DECLARE @redeemed DECIMAL(18,4) =
        ISNULL((SELECT SUM(r.Units)
                FROM dbo.Redemption AS r
                WHERE r.ShareClassId = @ShareClassId
                  AND r.TradeDate   <= @AsOfDate), 0);

    SELECT
        @ShareClassId               AS ShareClassId,
        @AsOfDate                   AS AsOfDate,
        @subscribed - @redeemed     AS UnitsOutstanding;
END;
