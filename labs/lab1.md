# Lab 1 — Uruchomienie, eksploracja schematu i `AGENTS.md`

**Cel:** uruchomić sandbox, połączyć się z bazą, poznać schemat w trybie **read-only**, a na koniec
napisać plik **`AGENTS.md`**, który ustawi agenta do bezpiecznej pracy z tą bazą.

**Czas:** ~45 min · **Tryb pracy z agentem:** Ask (read-only)

---

## 1. Uruchom sandbox

```bash
cd brownfield-tsql/container
./setup.sh        # Windows: ./setup.ps1
```

Sprawdź połączenie (host `localhost,1433`, login `sa`, baza `baseFunds`). Szybki test:

```sql
SELECT COUNT(*) AS Funds FROM dbo.Fund;     -- 3
```

## 2. Eksploruj schemat (read-only)

Nie zaglądaj jeszcze do `db/schema/*.sql` „na skróty”. Najpierw **odpytaj bazę** i **poproś agenta
o pomoc w zrozumieniu** struktury. Przykładowe zapytania:

```sql
-- Lista tabel i kolumn
SELECT s.name AS SchemaName, t.name AS TableName, c.name AS ColumnName,
       ty.name AS DataType, c.max_length, c.is_nullable
FROM sys.tables t
JOIN sys.schemas s   ON s.schema_id = t.schema_id
JOIN sys.columns c   ON c.object_id = t.object_id
JOIN sys.types  ty   ON ty.user_type_id = c.user_type_id
ORDER BY t.name, c.column_id;

-- Klucze obce (zależności między tabelami)
SELECT fk.name AS ForeignKey,
       OBJECT_NAME(fk.parent_object_id)     AS FromTable,
       OBJECT_NAME(fk.referenced_object_id) AS ToTable
FROM sys.foreign_keys fk
ORDER BY FromTable;

-- Lista procedur
SELECT name FROM sys.procedures ORDER BY name;
```

Zadania:

- [ ] Naszkicuj (w głowie lub na kartce) graf zależności tabel: `Fund → ShareClass → …`.
- [ ] Zidentyfikuj, gdzie żyją parametry opłat (`ManagementFeeBps`, `PerformanceFeeBps`, `HurdleRateBps`).
- [ ] Ustal, które tabele opisują **transakcje** inwestora (`Subscription`, `Redemption`),
      a które **wyceny** (`Valuation`) i **ceny** (`PriceEOD`).
- [ ] **Nie uruchamiaj** żadnych `INSERT/UPDATE/DELETE/ALTER` — to lab read-only.

## 3. Napisz `AGENTS.md`

Utwórz w katalogu głównym repozytorium plik **`AGENTS.md`**. Ma to być instrukcja dla agenta AI
pracującego z tą bazą. Wymagane sekcje:

1. **Projekt** — czym jest `baseFunds` (brownfield, domena funduszy, dane syntetyczne).
2. **Stack** — SQL Server 2022 w kontenerze; T-SQL; projekt `.sqlproj` (obiekty jako kod).
3. **Setup** — jak postawić sandbox (`container/setup.sh` / `setup.ps1`), dane połączenia.
4. **Konwencje** — w tym:
   - zasada **read-first** (najpierw czytaj schemat/procedury, dopiero potem zmieniaj),
   - **każdy obiekt kwalifikuj** `dbo.`,
   - styl nazewnictwa (`usp_*`, PascalCase kolumn, klucze `PK_/FK_/UQ_`).
5. **Bezpieczeństwo** — w tym:
   - **parametryzuj dynamiczny SQL** (`sp_executesql`), nigdy nie sklejaj wejścia użytkownika,
   - **zero sekretów** w repo (hasła przez zmienne środowiskowe / magazyn),
   - **least-privilege** — do odpytywania używaj loginu o minimalnych uprawnieniach, nie `sa`.
6. **Zapytaj najpierw** — kiedy agent ma zatrzymać się i dopytać (zmiany DDL, dane produkcyjne,
   reguły domenowe, których nie ma w kodzie).
7. **Wiedza domenowa** — krótkie definicje pojęć (NAV, NavPerUnit, jednostki w obrocie, bps,
   opłaty), które ustaliłeś podczas eksploracji.

> Wskazówka: poproś agenta (read-only), żeby **zaproponował szkic** `AGENTS.md` na podstawie tego,
> co „widzi” w schemacie — a potem zredaguj go krytycznie. To Ty jesteś autorem.

---

## ✅ Rezultat

- Działający sandbox `baseFunds`.
- Zrozumienie grafu tabel i miejsca reguł opłat.
- Plik **`AGENTS.md`** z 7 sekcjami (Projekt, Stack, Setup, Konwencje, Bezpieczeństwo,
  Zapytaj najpierw, Wiedza domenowa).

---

## 🔧 W Twoim narzędziu

- **Copilot w SSMS** — zaznacz tabelę/procedurę i użyj **`/explain`**, by dostać opis obiektu;
  Copilot Chat odpowie na pytania o schemat. Pracuj na zapytaniach `SELECT` (read-only).
- **Rozszerzenie MSSQL w VS Code** — podłącz połączenie do `localhost,1433` / `baseFunds`. Użyj
  czatu **`@mssql`** w trybie **Ask**, by odpytać schemat i wygenerować zapytania eksploracyjne.
  Tryb **Plan/Agent** zostaw na lab3.
- **Factory.ai / Augment Code (MCP do bazy)** — skonfiguruj serwer MCP wskazujący na `baseFunds`
  i poproś agenta o inwentaryzację tabel/relacji. Trzymaj agenta w trybie tylko-do-odczytu na tym etapie.
