# Lab 3 — Spec-driven, analiza błędu i przegląd bezpieczeństwa

**Cel:** trzy zadania na istniejącej bazie: (a) zbudować nową procedurę metodą **spec → plan →
agent**, (b) zdiagnozować i naprawić **wadliwą** procedurę ze zgłoszenia, (c) usunąć podatność
**SQL injection**. Wszystko z zachowaniem zasady **read-first** i przeglądu DDL przed publikacją.

**Czas:** ~90 min · **Tryb pracy z agentem:** Plan → Agent (z akceptacją) + Ask

---

## (a) Spec-driven: `dbo.usp_CalcManagementFeeAccrual`

Tej procedury **nie ma** w repozytorium — zbudujesz ją sam(a). Najpierw doprowadź agenta do
**planu**, zaakceptuj plan, dopiero potem pozwól mu pisać kod (tryb Agent).

### Specyfikacja

> **Nazwa:** `dbo.usp_CalcManagementFeeAccrual`
> **Parametry:** `@ShareClassId INT`, `@AccrualDate DATE`
> **Reguła:** dzienna opłata za zarządzanie =
> `NetAssetValue × ManagementFeeBps / 10000 / 365`,
> gdzie `NetAssetValue` to najświeższa wycena klasy o dacie `<= @AccrualDate`,
> a `ManagementFeeBps` pochodzi z `dbo.ShareClass`.
> **Efekt:** wstaw **jeden** wiersz do `dbo.FeeAccrual`
> (`ShareClassId`, `AccrualDate = @AccrualDate`, `FeeType = N'Management'`, `Amount =` wyliczona kwota).
> **Wynik:** zwróć wstawiony wiersz (`SELECT`).
> **Zasady:** wszystko kwalifikuj `dbo.`; `SET NOCOUNT ON`; idempotencja mile widziana
> (nie dubluj naliczenia dla tej samej klasy/daty/typu).

### Weryfikacja (oczekiwana wartość)

Dane są tak dobrane, by wynik był „okrągły”. Dla **FUND-A-ACC** (`ShareClassId = 10`) na
**2026-03-31**:

```
NetAssetValue       = 18 250 000,00
ManagementFeeBps    = 200
Amount = 18 250 000 × 200 / 10000 / 365 = 1 000,00
```

Po utworzeniu procedury uruchom i sprawdź:

```sql
EXEC dbo.usp_CalcManagementFeeAccrual @ShareClassId = 10, @AccrualDate = '2026-03-31';

SELECT Amount
FROM dbo.FeeAccrual
WHERE ShareClassId = 10 AND AccrualDate = '2026-03-31' AND FeeType = N'Management';
-- oczekiwane: 1000.00
```

> Uwaga na typy: dziel przez `10000.0 / 365.0` (liczby z kropką), aby nie wpaść w dzielenie
> całkowitoliczbowe. Przejrzyj DDL/kod, zanim go wykonasz lub opublikujesz przez `.sqlproj`.

---

## (b) Analiza błędu: `dbo.usp_CalcPerformanceFee`

Wejście: zgłoszenie **[`incident/REPORT.md`](../incident/REPORT.md)** + kod procedury.
Cel: **diagnoza → poprawka → weryfikacja**.

### Reprodukcja

```sql
-- Przypadek 1: błąd wykonania
EXEC dbo.usp_CalcPerformanceFee @ShareClassId = 30, @AsOfDate = '2026-03-31';
--   Msg 8134 ... Divide by zero error encountered.

-- Przypadek 2: wynik zawyżony
EXEC dbo.usp_CalcPerformanceFee @ShareClassId = 20, @AsOfDate = '2026-03-01';
--   zwraca dodatnią PerformanceFee, choć NavPerUnit (105) < historyczny szczyt (110)
```

### Co masz ustalić

1. **Dlaczego dzielenie przez zero (FUND-C-ACC)?** Prześledź, jak procedura liczy `NavPerUnit`
   i co się dzieje, gdy **jednostek w obrocie jest 0**. Porównaj z `dbo.usp_GetNavPerUnit`
   (ta sama operacja, ale z zabezpieczeniem).
2. **Dlaczego wynik zawyżony (FUND-B-ACC)?** Sprawdź, **jak procedura wyznacza high-water mark**.
   Reguła HWM mówi o **najwyższym dotychczasowym** NavPerUnit. Czy kod faktycznie bierze maksimum
   z historii, czy coś innego? Prześledź zapytanie wyznaczające `@hwm`.

> Wskazówka domenowa (HWM + hurdle): opłata za sukces należy się tylko wtedy, gdy bieżący
> `NavPerUnit` przekracza **historyczny szczyt** powiększony o próg (hurdle). Jeśli fundusz spadł
> i tylko częściowo odbił — wciąż jest **pod** szczytem — opłaty być nie powinno.

### Diagnoza → poprawka → weryfikacja

- [ ] Napisz krótką diagnozę: **dwie** przyczyny (zabezpieczenie dzielenia + wyznaczanie HWM).
- [ ] Popraw procedurę (`CREATE OR ALTER PROCEDURE …`). Pamiętaj o `dbo.` i bezpiecznym dzieleniu.
- [ ] Zweryfikuj:

```sql
-- po poprawce:
EXEC dbo.usp_CalcPerformanceFee @ShareClassId = 30, @AsOfDate = '2026-03-31';
--   ma NIE rzucać błędu (PerformanceFee = 0 / NULL przy zerowych jednostkach)

EXEC dbo.usp_CalcPerformanceFee @ShareClassId = 20, @AsOfDate = '2026-03-01';
--   PerformanceFee = 0 (105 < HWM 110, więc brak opłaty)
```

---

## (c) Przegląd bezpieczeństwa: `dbo.usp_SearchHoldings`

Procedura **działa**, ale buduje dynamiczny SQL przez **konkatenację** parametrów. To podatność
na SQL injection.

### Pokaz podatności (na sandboxie)

```sql
-- użycie zgodne z przeznaczeniem:
EXEC dbo.usp_SearchHoldings @AssetClass = N'Equity';

-- wstrzyknięcie — parametr „domyka” łańcuch i dokłada warunek:
EXEC dbo.usp_SearchHoldings @FundCode = N''' OR 1=1 --';
--   zwraca WSZYSTKIE pozycje, ignorując filtr → dowód podatności
```

### Zadania

- [ ] Wskaż w kodzie miejsca konkatenacji (`@sql = @sql + '''' + @param + ''''`).
- [ ] Przepisz procedurę na **`sp_executesql`** z **parametrami** (`@params`), bez sklejania
      wartości użytkownika do tekstu zapytania. Filtry opcjonalne realizuj wzorcem
      `(@p IS NULL OR kolumna = @p)`.
- [ ] Po naprawie payload `''' OR 1=1 --'` ma być traktowany jako **zwykła wartość** (zero wyników),
      a nie jako kod SQL.
- [ ] **Least privilege:** zauważ, że do uruchamiania procedur nie potrzeba `sa`. Zaproponuj login
      o minimalnych uprawnieniach (np. tylko `EXECUTE` na potrzebnych procedurach / `SELECT` na
      potrzebnych tabelach) i zapisz to w `AGENTS.md`.
- [ ] **Przegląd DDL przed publikacją:** zanim opublikujesz zmiany przez projekt `.sqlproj`
      (`db/sql-project`), przejrzyj wygenerowany skrypt różnicowy — nie publikuj „w ciemno”.

---

## ✅ Rezultat

- `dbo.usp_CalcManagementFeeAccrual` — działa, weryfikacja = **1000,00**.
- `dbo.usp_CalcPerformanceFee` — naprawiona (oba defekty), weryfikacja przechodzi.
- `dbo.usp_SearchHoldings` — sparametryzowana (`sp_executesql`), odporna na wstrzyknięcie.
- Notatka o least-privilege i przeglądzie DDL w `AGENTS.md`.

---

## 🔧 W Twoim narzędziu

- **Copilot w SSMS** — przy błędzie 8134 użyj **`/fix`** na zaznaczonym fragmencie procedury, a
  **`/explain`** by zrozumieć logikę HWM. Traktuj propozycje krytycznie — zweryfikuj reguły
  domenowe (model **nie zna** pełnej reguły opłaty za sukces) i uruchom testy z tego laba.
- **Rozszerzenie MSSQL w VS Code** — zacznij od trybu **Ask** (diagnoza), przejdź do **Plan**
  (zaakceptuj plan dla `usp_CalcManagementFeeAccrual`), a dopiero potem **Agent** wprowadzi kod.
  Czat **`@mssql`** ma kontekst połączenia do `baseFunds`.
- **Factory.ai / Augment Code (MCP do bazy)** — przez MCP agent może uruchamiać zapytania
  weryfikacyjne i iterować nad poprawką. Wymuś przegląd diffu DDL przed publikacją i utrzymuj
  najmniejszy potrzebny zakres uprawnień połączenia MCP (read-only tam, gdzie wystarcza).
