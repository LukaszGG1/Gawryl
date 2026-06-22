/* =============================================================
   baseFunds — dane syntetyczne na potrzeby warsztatu.
   ID fikcyjne. Wszystkie obiekty w schemacie dbo.

   Liczby dobrane tak, by weryfikacja wychodziła „okrągło” oraz by
   uruchomić celowo wstrzyknięte błędy w dbo.usp_CalcPerformanceFee:

   1) FUND-A / FUND-A-ACC (ShareClassId 10), na 2026-03-31:
        jednostki w obrocie = 150000 + 50000 − 17500           = 182 500
        NetAssetValue                                          = 18 250 000,00
        NavPerUnit          = 18 250 000 / 182 500             = 100,00
        dzienna opłata za zarządzanie (lab3a, oczekiwana)
                            = 18 250 000 × 200 / 10000 / 365   = 1 000,00

   2) FUND-B / FUND-B-ACC (ShareClassId 20) — przebieg NavPerUnit:
        styczeń  = 110 (szczyt / HWM),
        luty     =  95 (spadek),
        marzec   = 105 (częściowe odbicie).
      Poprawna opłata za sukces na 2026-03-01 = 0 (105 < HWM 110).
      Wadliwa procedura naliczy ją od 105−95 → wynik zawyżony.

   3) FUND-C / FUND-C-ACC (ShareClassId 30) — subskrypcja 1000 jednostek,
      pełne umorzenie 1000 dnia 2026-02-15. Od tego dnia jednostek = 0,
      a wiersze Valuation istnieją dalej (NAV = 0). Wywołanie
      usp_CalcPerformanceFee na 2026-03-31 → dzielenie przez zero.
   ============================================================= */

USE baseFunds;
GO

/* ---------- Słowniki bazowe ---------- */

INSERT INTO dbo.Fund (FundId, FundCode, FundName, BaseCurrency, InceptionDate) VALUES
    (1, N'FUND-A', N'Nordic Equity Fund',   'SEK', '2025-09-01'),
    (2, N'FUND-B', N'Global Bond Fund',      'EUR', '2025-10-15'),
    (3, N'FUND-C', N'Emerging Markets Fund', 'USD', '2025-11-01');

INSERT INTO dbo.ShareClass
    (ShareClassId, FundId, ShareClassCode, ClassName, Currency, ManagementFeeBps, PerformanceFeeBps, HurdleRateBps) VALUES
    (10, 1, N'FUND-A-ACC', N'Class A (Acc)', 'SEK', 200, 2000, 500),
    (11, 1, N'FUND-A-INC', N'Class A (Inc)', 'SEK', 150,    0,   0),
    (20, 2, N'FUND-B-ACC', N'Class B (Acc)', 'EUR', 100, 2000, 500),
    (21, 2, N'FUND-B-INC', N'Class B (Inc)', 'EUR', 120,    0,   0),
    (30, 3, N'FUND-C-ACC', N'Class C (Acc)', 'USD', 175, 1500, 400),
    (31, 3, N'FUND-C-INC', N'Class C (Inc)', 'USD', 150,    0,   0);

INSERT INTO dbo.Investor (InvestorId, InvestorCode, InvestorName, Country) VALUES
    ( 1, N'INV-001', N'Acme Pension Fund',        'SE'),
    ( 2, N'INV-002', N'Bergström Family Office',   'SE'),
    ( 3, N'INV-003', N'Crédit Lyon SA',            'FR'),
    ( 4, N'INV-004', N'Delta Insurance Ltd',       'GB'),
    ( 5, N'INV-005', N'Eken Sparbank',             'SE'),
    ( 6, N'INV-006', N'Frankfurt Vermögen GmbH',   'DE'),
    ( 7, N'INV-007', N'Global Macro Partners',     'US'),
    ( 8, N'INV-008', N'Helsinki Mutual',           'FI'),
    ( 9, N'INV-009', N'Iberia Capital',            'ES'),
    (10, N'INV-010', N'Jutland Pension',           'DK'),
    (11, N'INV-011', N'Kungsleden AB',             'SE'),
    (12, N'INV-012', N'Lombard Privé',             'CH'),
    (13, N'INV-013', N'Milano Assicurazioni',      'IT'),
    (14, N'INV-014', N'Nordlys Forvaltning',       'NO'),
    (15, N'INV-015', N'Oslo Sjøfart',              'NO'),
    (16, N'INV-016', N'Praha Investiční',          'CZ'),
    (17, N'INV-017', N'Quebec Caisse',             'CA'),
    (18, N'INV-018', N'Rotterdam Beheer',          'NL'),
    (19, N'INV-019', N'Stockholm Stiftelse',       'SE'),
    (20, N'INV-020', N'Tallinn Varahaldus',        'EE');

INSERT INTO dbo.Instrument (InstrumentId, InstrumentCode, InstrumentName, AssetClass, Currency) VALUES
    (1, N'INSTR-001', N'Volvo AB',      N'Equity',      'SEK'),
    (2, N'INSTR-002', N'Ericsson B',    N'Equity',      'SEK'),
    (3, N'INSTR-003', N'Bund 10Y',      N'Bond',        'EUR'),
    (4, N'INSTR-004', N'OAT 5Y',        N'Bond',        'EUR'),
    (5, N'INSTR-005', N'US T-Bill 3M',  N'MoneyMarket', 'USD');

/* ---------- Transakcje na jednostkach ---------- */

INSERT INTO dbo.Subscription (SubscriptionId, ShareClassId, InvestorId, TradeDate, Units, Amount) VALUES
    -- FUND-A-ACC (10): zaplanowane pod weryfikację opłaty za zarządzanie
    ( 1, 10,  1, '2026-01-01', 150000, 15000000.00),
    ( 2, 10,  2, '2026-02-01',  50000,  5000000.00),
    -- FUND-B-ACC (20): pojedyncza subskrypcja, jednostki stałe = 100 000
    ( 3, 20,  3, '2026-01-01', 100000, 11000000.00),
    -- FUND-C-ACC (30): zostanie w całości umorzona (przypadek dzielenia przez zero)
    ( 4, 30,  4, '2026-01-05',   1000,   100000.00),
    -- Klasy dochodowe — rozłożenie pozostałych inwestorów (nie wpływa na przypadki testowe)
    ( 5, 11,  5, '2026-01-10',  20000,  2000000.00),
    ( 6, 21,  6, '2026-01-10',  30000,  3000000.00),
    ( 7, 31,  7, '2026-01-10',  25000,  2500000.00),
    ( 8, 11,  8, '2026-01-12',   5000,   500000.00),
    ( 9, 11,  9, '2026-01-15',   5000,   500000.00),
    (10, 21, 10, '2026-01-12',   6000,   600000.00),
    (11, 21, 11, '2026-01-15',   6000,   600000.00),
    (12, 31, 12, '2026-01-12',   4000,   400000.00),
    (13, 31, 13, '2026-01-15',   4000,   400000.00),
    (14, 11, 14, '2026-02-02',   3000,   300000.00),
    (15, 21, 15, '2026-02-02',   3000,   300000.00),
    (16, 31, 16, '2026-02-02',   3000,   300000.00),
    (17, 11, 17, '2026-02-10',   2000,   200000.00),
    (18, 21, 18, '2026-02-10',   2000,   200000.00),
    (19, 31, 19, '2026-02-10',   2000,   200000.00),
    (20, 11, 20, '2026-03-05',   1000,   100000.00);

INSERT INTO dbo.Redemption (RedemptionId, ShareClassId, InvestorId, TradeDate, Units, Amount) VALUES
    -- FUND-A-ACC (10): częściowe umorzenie 17 500 jednostek
    (1, 10,  1, '2026-03-01', 17500, 1750000.00),
    -- FUND-C-ACC (30): pełne umorzenie 1 000 jednostek → jednostki w obrocie = 0
    (2, 30,  4, '2026-02-15',  1000,  100000.00),
    -- Klasa dochodowa — drobne umorzenie (bez wpływu na przypadki testowe)
    (3, 11,  8, '2026-03-10',  1000,  100000.00);

/* ---------- Pozycje funduszy ---------- */

INSERT INTO dbo.Holding (HoldingId, FundId, InstrumentId, AsOfDate, Quantity) VALUES
    (1, 1, 1, '2026-03-31', 50000.0000),
    (2, 1, 2, '2026-03-31', 40000.0000),
    (3, 2, 3, '2026-03-31', 100000.0000),
    (4, 2, 4, '2026-03-31', 80000.0000),
    (5, 3, 5, '2026-03-31', 5000.0000);

/* ---------- Kalendarz dzienny: 2026-01-01 .. 2026-03-31 (90 dni) ---------- */

;WITH d AS (
    SELECT CAST('2026-01-01' AS DATE) AS ValDate
    UNION ALL
    SELECT DATEADD(DAY, 1, ValDate) FROM d WHERE ValDate < '2026-03-31'
)
SELECT ValDate INTO #dates FROM d
OPTION (MAXRECURSION 0);

/* ---------- Ceny EOD instrumentów (deterministyczny dryf) ---------- */

INSERT INTO dbo.PriceEOD (PriceEodId, InstrumentId, PriceDate, ClosePrice)
SELECT
    ROW_NUMBER() OVER (ORDER BY i.InstrumentId, d.ValDate)            AS PriceEodId,
    i.InstrumentId,
    d.ValDate,
    CAST(
        CASE i.InstrumentId
            WHEN 1 THEN 250.00 + 0.50 * DATEDIFF(DAY, '2026-01-01', d.ValDate)
            WHEN 2 THEN  95.00 + 0.20 * DATEDIFF(DAY, '2026-01-01', d.ValDate)
            WHEN 3 THEN 101.50 + 0.01 * DATEDIFF(DAY, '2026-01-01', d.ValDate)
            WHEN 4 THEN  99.80 + 0.02 * DATEDIFF(DAY, '2026-01-01', d.ValDate)
            ELSE       100.00 + 0.00 * DATEDIFF(DAY, '2026-01-01', d.ValDate)
        END AS DECIMAL(18,6)) AS ClosePrice
FROM #dates AS d
CROSS JOIN dbo.Instrument AS i;

/* ---------- Dzienne wyceny klas ----------
   NavPerUnit wg wzorca (FUND-B-ACC ma przebieg szczyt/spadek/odbicie,
   pozostałe klasy stałe = 100). NAV = NavPerUnit × jednostki w obrocie.
   Gdy jednostek w obrocie = 0, NavPerUnit zapisujemy jako NULL (NAV = 0).
*/
INSERT INTO dbo.Valuation (ValuationId, ShareClassId, ValuationDate, NetAssetValue, NavPerUnit)
SELECT
    ROW_NUMBER() OVER (ORDER BY sc.ShareClassId, d.ValDate)          AS ValuationId,
    sc.ShareClassId,
    d.ValDate,
    CAST(ROUND(p.Pattern * u.UnitsOutstanding, 2) AS DECIMAL(18,2))  AS NetAssetValue,
    CASE WHEN u.UnitsOutstanding = 0 THEN NULL
         ELSE CAST(p.Pattern AS DECIMAL(18,6)) END                  AS NavPerUnit
FROM #dates AS d
CROSS JOIN dbo.ShareClass AS sc
CROSS APPLY (
    SELECT Pattern =
        CASE
            WHEN sc.ShareClassId = 20 AND d.ValDate <= '2026-01-31' THEN 110.0
            WHEN sc.ShareClassId = 20 AND d.ValDate <= '2026-02-28' THEN  95.0
            WHEN sc.ShareClassId = 20                               THEN 105.0
            ELSE 100.0
        END
) AS p
CROSS APPLY (
    SELECT UnitsOutstanding =
        ISNULL((SELECT SUM(s.Units) FROM dbo.Subscription AS s
                WHERE s.ShareClassId = sc.ShareClassId AND s.TradeDate <= d.ValDate), 0)
      - ISNULL((SELECT SUM(r.Units) FROM dbo.Redemption AS r
                WHERE r.ShareClassId = sc.ShareClassId AND r.TradeDate <= d.ValDate), 0)
) AS u;

DROP TABLE #dates;
GO

PRINT 'baseFunds — dane syntetyczne załadowane.';
GO
