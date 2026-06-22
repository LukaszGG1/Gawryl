# =============================================================
# baseFunds — uruchomienie sandboxa SQL Server (Windows / PowerShell).
# Odpowiednik setup.sh. Idempotentne: baza baseFunds jest odtwarzana
# od zera przy każdym uruchomieniu.
#
# Wymagania: Docker Desktop (z compose). sqlcmd bierzemy z kontenera.
#
# Użycie:
#   ./setup.ps1
#   $env:SA_PASSWORD = 'Twoje!Haslo1'; ./setup.ps1
# =============================================================
$ErrorActionPreference = 'Stop'

Set-Location -Path $PSScriptRoot

if (-not $env:SA_PASSWORD) { $env:SA_PASSWORD = 'baseFunds!2026' }
$DB  = 'baseFunds'
$SVC = 'sql'
$SqlcmdArgs = @('/opt/mssql-tools18/bin/sqlcmd','-S','localhost','-U','sa','-P',$env:SA_PASSWORD,'-C','-No')

function Invoke-Sqlcmd-InContainer {
    param([string[]]$ExtraArgs)
    docker compose exec -T $SVC @SqlcmdArgs @ExtraArgs
}

Write-Host '>> Startuję SQL Server (docker compose up -d)…'
docker compose up -d | Out-Null

Write-Host '>> Czekam, aż serwer przyjmie połączenia…'
$ready = $false
for ($i = 1; $i -le 60; $i++) {
    docker compose exec -T $SVC @SqlcmdArgs -Q 'SELECT 1' *> $null
    if ($LASTEXITCODE -eq 0) { $ready = $true; Write-Host '>> Serwer gotowy.'; break }
    Start-Sleep -Seconds 1
}
if (-not $ready) {
    Write-Error "Serwer nie wstał w 60 s. Sprawdź: docker compose logs $SVC"
    exit 1
}

Write-Host ">> Tworzę bazę $DB od zera…"
$createDb = "IF DB_ID(N'$DB') IS NOT NULL BEGIN ALTER DATABASE [$DB] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [$DB]; END; CREATE DATABASE [$DB];"
Invoke-Sqlcmd-InContainer -ExtraArgs @('-Q', $createDb)

foreach ($phase in @(
    @{ Label = 'schemat (db/schema)';   Glob = '/db/schema/*.sql' },
    @{ Label = 'procedury (db/procs)';  Glob = '/db/procs/*.sql'  },
    @{ Label = 'dane (db/seed)';        Glob = '/db/seed/*.sql'   }
)) {
    Write-Host ">> Tworzę / ładuję: $($phase.Label)…"
    # Lista plików (posortowana) z wnętrza kontenera, by zachować kolejność 01_, 02_, …
    $files = (docker compose exec -T $SVC sh -c "ls $($phase.Glob) | sort") -split "`n" |
             Where-Object { $_ -ne '' }
    foreach ($f in $files) {
        Write-Host "   - $([System.IO.Path]::GetFileName($f.Trim()))"
        Invoke-Sqlcmd-InContainer -ExtraArgs @('-d', $DB, '-i', $f.Trim())
    }
}

Write-Host ''
Write-Host '=============================================================='
Write-Host ' baseFunds gotowe.'
Write-Host '   Host:   localhost,1433'
Write-Host '   Login:  sa'
Write-Host "   Hasło:  $($env:SA_PASSWORD)   (zmień przez `$env:SA_PASSWORD=… )"
Write-Host "   Baza:   $DB"
Write-Host ''
Write-Host ' Szybki test z hosta:'
Write-Host "   docker compose exec sql /opt/mssql-tools18/bin/sqlcmd ``"
Write-Host "     -S localhost -U sa -P '$($env:SA_PASSWORD)' -C -No ``"
Write-Host "     -d $DB -Q `"SELECT COUNT(*) AS Funds FROM dbo.Fund;`""
Write-Host ''
Write-Host ' Zatrzymanie / sprzątanie:'
Write-Host '   docker compose down            # zatrzymaj'
Write-Host '   docker compose down -v         # zatrzymaj i usuń wolumeny'
Write-Host '=============================================================='
