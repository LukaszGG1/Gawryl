# Warsztat: brownfield T-SQL — baza funduszy `baseFunds`

Repozytorium **startowe** do warsztatu z agentami AI w pracy z istniejącą (brownfield) bazą
SQL Server. Domena: fundusze inwestycyjne (NAV, jednostki w obrocie, opłaty). Pracujesz **głównie
z bazą danych**: eksplorujesz schemat, odtwarzasz wiedzę domenową z kodu, tworzysz procedurę
metodą spec-driven i analizujesz realny błąd ze zgłoszenia.

> **Wszystkie dane są syntetyczne.** Nazwy inwestorów, instrumentów i kwoty są zmyślone.

---

## Jak wystartować z szablonu

To repozytorium jest **szablonem** (template). Załóż z niego własną kopię — będziesz w niej
pracować przez cały warsztat:

1. Na stronie repo kliknij zielony przycisk **„Use this template” → „Create a new repository”**
   (lub w CLI: `gh repo create moj-warsztat-funds --template <ten-repo> --private --clone`).
2. **Sklonuj** swoją nową kopię na dysk:
   `git clone <adres-twojego-repo>` i wejdź do katalogu.
3. Postaw sandbox: `cd container && ./setup.sh` (Windows: `./setup.ps1`) — patrz **Szybki start** niżej.

> Kopia z szablonu startuje bez cudzej historii commitów — to Twój czysty punkt wyjścia.
> Materiały prowadzącego (`/facilitator/`) celowo nie są częścią szablonu.

---

## Co jest w repozytorium

```
brownfield-tsql/
├─ db/
│  ├─ schema/        # definicje tabel (T-SQL, dbo., klucze obce)
│  ├─ procs/         # procedury składowane (4 sztuki — patrz niżej)
│  ├─ seed/          # dane syntetyczne (INSERT)
│  └─ sql-project/   # projekt bazy w formacie SDK-style .sqlproj + profil publish
├─ container/        # docker-compose.yml + setup.sh / setup.ps1 (sandbox w kilka minut)
├─ incident/         # REPORT.md — zgłoszenie błędu od użytkownika
├─ labs/             # lab1, lab2, lab3 (instrukcje ćwiczeń)
└─ README.md         # ten plik
```

Czego **celowo nie ma** w repozytorium (to **produkty** Twoich ćwiczeń):

- **`AGENTS.md`** — napiszesz go w **lab1**.
- **Słownik danych** i opis reguł biznesowych — odtworzysz je w **lab2**.
- **`dbo.usp_CalcManagementFeeAccrual`** — zbudujesz ją w **lab3** (jest tylko specyfikacja).

---

## Procedury w `db/procs`

| Procedura | Status | Rola w warsztacie |
|---|---|---|
| `dbo.usp_GetUnitsOutstanding` | działa | wzorzec: jednostki w obrocie |
| `dbo.usp_GetNavPerUnit` | działa | wzorzec: NAV/jednostkę z bezpiecznym dzieleniem (`NULLIF`) |
| `dbo.usp_SearchHoldings` | działa, ale **niebezpieczna** | podatność na SQL injection (naprawa w lab3) |
| `dbo.usp_CalcPerformanceFee` | **wadliwa** | analiza błędu ze zgłoszenia `incident/REPORT.md` (lab3) |

---

## Wymagania

- **Docker** (z wtyczką `compose`). To wszystko — `sqlcmd` bierzemy z wnętrza kontenera.
- Do wygodnej pracy — klient SQL z oknem zapytań:
  - **VS Code** z rozszerzeniem **MSSQL** — rekomendowany, wieloplatformowy (Windows/macOS/Linux).
  - **SSMS** (SQL Server Management Studio) — alternatywa na Windows.

---

## Szybki start (sandbox w kilka minut)

**macOS / Linux:**

```bash
cd brownfield-tsql/container
./setup.sh
```

**Windows (PowerShell):**

```powershell
cd brownfield-tsql/container
./setup.ps1
```

Skrypt uruchamia SQL Server w kontenerze, tworzy bazę **`baseFunds`** od zera i ładuje
schemat + procedury + dane.

**Dane połączenia:**

| Pole | Wartość |
|---|---|
| Host | `localhost,1433` |
| Login | `sa` |
| Hasło | `baseFunds!2026` (zmień zmienną `SA_PASSWORD` przed uruchomieniem) |
| Baza | `baseFunds` |

Test poprawności:

```bash
docker compose exec sql /opt/mssql-tools18/bin/sqlcmd \
  -S localhost -U sa -P 'baseFunds!2026' -C -No \
  -d baseFunds -Q "SELECT COUNT(*) AS Funds FROM dbo.Fund;"   -- powinno zwrócić 3
```

Zatrzymanie: `docker compose down` (dodaj `-v`, by usunąć dane).

---

## Zasada przewodnia: **read-first**

Pracujesz z istniejącą bazą. Zanim cokolwiek zmienisz:

1. **Czytaj najpierw** — schemat i procedury są źródłem prawdy o regułach domenowych.
2. **Pytaj agenta w trybie read-only** (Ask), zanim przejdziesz do zmian (Agent).
3. **Każdy obiekt kwalifikuj schematem** `dbo.`.
4. **Przeglądaj DDL i dynamiczny SQL** zanim je wykonasz lub opublikujesz.

---

## Mapa ćwiczeń

1. **[lab1](labs/lab1.md)** — uruchom sandbox, połącz się, eksploruj schemat (read-only)
   i napisz **`AGENTS.md`**.
2. **[lab2](labs/lab2.md)** — odtwórz **słownik danych** ze schematu i **reguły biznesowe**
   z procedur (naliczanie opłat).
3. **[lab3](labs/lab3.md)** — (a) zbuduj `usp_CalcManagementFeeAccrual` (spec → plan → agent),
   (b) zdiagnozuj i napraw `usp_CalcPerformanceFee` ze zgłoszenia, (c) zabezpiecz
   `usp_SearchHoldings` przed SQL injection.

Każdy lab ma tę samą strukturę: **Cel** (czas, tryb pracy) → ponumerowane kroki →
**zadania do odhaczenia** (`- [ ]`) → **✅ Rezultat** (co masz oddać) → **🔧 W Twoim narzędziu**
(konkrety dla Copilota w SSMS, rozszerzenia MSSQL w VS Code oraz Factory.ai / Augment Code — MCP do bazy).

---

## 👉 Zacznij tutaj

1. Postaw sandbox (**Szybki start** powyżej) i potwierdź, że test zwraca **3**.
2. Otwórz **[labs/lab1.md](labs/lab1.md)** i wykonuj zadania po kolei (lab1 → lab2 → lab3).
3. Odhaczaj zadania (`- [ ]`) i porównuj wynik z sekcją **✅ Rezultat** w każdym labie.
