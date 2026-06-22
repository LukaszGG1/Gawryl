# Zgłoszenie #4471 — błąd przy naliczaniu opłaty za sukces

**Zgłaszający:** Zespół Fund Operations
**Priorytet:** Wysoki
**Środowisko:** baza `baseFunds` (sandbox warsztatowy), SQL Server 2022
**Dotyczy obiektu:** `dbo.usp_CalcPerformanceFee`

---

## Objaw

Podczas miesięcznego zamknięcia próbujemy policzyć opłatę za sukces (performance fee)
dla klas jednostek. Dla **większości** klas procedura zwraca wynik, ale:

1. Dla klasy **FUND-C-ACC** procedura **w ogóle się nie wykonuje** — przerywa z błędem (poniżej).
2. Dla klasy **FUND-B-ACC** procedura **zwraca wynik, ale podejrzanie wysoki** — naliczyła
   opłatę za sukces, mimo że (wg działu inwestycyjnego) NAV na jednostkę jest wciąż **poniżej**
   historycznego szczytu, więc opłaty być nie powinno.

Nie wiemy, czy to dwie różne sprawy, czy jedna. Prosimy o diagnozę i poprawkę.

---

## Komunikat błędu (przypadek 1 — FUND-C-ACC)

```
Msg 8134, Level 16, State 1, Procedure usp_CalcPerformanceFee, Line 47
Divide by zero error encountered.
```

---

## Kroki reprodukcji

> Klasy: FUND-A-ACC = `ShareClassId` 10, FUND-B-ACC = 20, FUND-C-ACC = 30.

**Przypadek 1 — błąd wykonania (dzielenie przez zero):**

```sql
EXEC dbo.usp_CalcPerformanceFee @ShareClassId = 30, @AsOfDate = '2026-03-31';
-- oczekiwane: wynik; faktyczne: Msg 8134 Divide by zero error encountered.
```

**Przypadek 2 — wynik wygląda na zawyżony:**

```sql
EXEC dbo.usp_CalcPerformanceFee @ShareClassId = 20, @AsOfDate = '2026-03-01';
-- procedura zwraca dodatnią PerformanceFee, choć NavPerUnit (105)
-- jest poniżej historycznego szczytu z poprzednich tygodni (110).
```

**Dla porównania — klasa, która działa „normalnie”:**

```sql
EXEC dbo.usp_CalcPerformanceFee @ShareClassId = 10, @AsOfDate = '2026-03-31';
```

---

## Co już sprawdziliśmy

- Dane wejściowe wyglądają poprawnie — w tabelach `Subscription`, `Redemption`, `Valuation`
  są wiersze dla wszystkich trzech klas.
- `dbo.usp_GetNavPerUnit` dla FUND-C-ACC na 2026-03-31 **nie** zgłasza błędu (zwraca pusty/NULL
  wynik NavPerUnit), więc problem wydaje się być w samej procedurze opłaty, a nie w danych.

*(Diagnoza i przyczyna źródłowa — do ustalenia w ramach zadania. To zgłoszenie ich nie zawiera.)*
