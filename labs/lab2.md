# Lab 2 — Odtworzenie słownika danych i reguł biznesowych

**Cel:** na podstawie **schematu** (struktura) i **procedur** (logika) odtworzyć dwie rzeczy,
których w repozytorium celowo nie ma: **słownik danych** oraz **opis reguł biznesowych**
(zwłaszcza naliczania opłat). To ćwiczenie z czytania brownfield i wyciągania wiedzy domenowej.

**Czas:** ~60 min · **Tryb pracy z agentem:** Ask (read-only)

---

## 1. Słownik danych (ze schematu)

Przejrzyj `db/schema/*.sql` (lub odpytaj `sys.*` jak w lab1). Dla **każdej** tabeli opisz:

- przeznaczenie tabeli (jedno zdanie),
- każdą kolumnę: typ, czy NULL, znaczenie biznesowe, jednostka/miara (np. `*Bps` = punkty bazowe),
- klucze: PK, FK (do czego), ograniczenia UNIQUE.

Tabele do opisania: `Fund`, `ShareClass`, `Investor`, `Instrument`, `PriceEOD`, `Holding`,
`Subscription`, `Redemption`, `Valuation`, `FeeAccrual`.

> Poproś agenta (read-only), aby wygenerował **szkic** słownika w Markdown na podstawie metadanych
> (`sys.columns`, `sys.foreign_keys`) — a potem **zweryfikuj** opisy biznesowe, bo metadane nie
> powiedzą Ci, że `Bps` to punkty bazowe ani co oznacza `NavPerUnit`.

**Rezultat:** plik `data-dictionary.md` (np. w katalogu, który sam wskażesz).

## 2. Reguły biznesowe (z procedur)

Przeczytaj działające procedury i **wyprowadź z kodu** reguły. Poproś agenta o **wyjaśnienie**
każdej procedury (Ask, read-only) — i sprawdź, czy zgadza się z tym, co widzisz w SQL.

- `dbo.usp_GetUnitsOutstanding` → reguła: **jednostki w obrocie** =
  `Σ Subscription.Units − Σ Redemption.Units` do daty.
- `dbo.usp_GetNavPerUnit` → reguła: **NavPerUnit** = `NetAssetValue / jednostki w obrocie`;
  zwróć uwagę na **`NULLIF(@units, 0)`** — to celowe zabezpieczenie przed dzieleniem przez zero.
- Z definicji `dbo.ShareClass` i kolumn `*Bps` wyprowadź regułę **dziennej opłaty za zarządzanie**:
  `NAV × ManagementFeeBps / 10000 / 365`. (Tę regułę zaimplementujesz w lab3.)

Zadania:

- [ ] Opisz słownie regułę jednostek w obrocie i NavPerUnit.
- [ ] Wypisz wzór dziennej opłaty za zarządzanie i sprawdź go na liczbach z danych
      (np. FUND-A-ACC na 2026-03-31 — patrz weryfikacja w lab3).
- [ ] Zanotuj, czego **nie da się** wyczytać z kodu: pełna reguła **opłaty za sukces**
      (hurdle + high-water mark) jest nietrywialna i procedura `usp_CalcPerformanceFee` jest
      **wadliwa** — nie traktuj jej jako źródła prawdy. To temat lab3.

**Rezultat:** plik `business-rules.md` z regułami: jednostki w obrocie, NavPerUnit, opłata za
zarządzanie, oraz **otwarte pytania** dot. opłaty za sukces.

---

## ✅ Rezultat

- `data-dictionary.md` — pełny słownik 10 tabel.
- `business-rules.md` — reguły wyprowadzone z kodu + lista rzeczy do potwierdzenia.

---

## 🔧 W Twoim narzędziu

- **Copilot w SSMS** — otwórz definicję procedury i użyj **`/explain`**, by dostać opis logiki
  krok po kroku; porównaj go z kodem T-SQL. Zaznacz wątpliwe fragmenty i dopytaj na czacie.
- **Rozszerzenie MSSQL w VS Code** — w trybie **Ask** poproś **`@mssql`** o podsumowanie każdej
  procedury i o wygenerowanie szkicu słownika danych z metadanych. Weryfikuj opisy biznesowe ręcznie.
- **Factory.ai / Augment Code (MCP do bazy)** — agent z dostępem MCP może jednocześnie czytać
  schemat i ciała procedur i zaproponować spójny słownik + reguły. Pamiętaj: to **szkic** do
  recenzji, nie prawda objawiona — szczególnie przy `usp_CalcPerformanceFee`.
