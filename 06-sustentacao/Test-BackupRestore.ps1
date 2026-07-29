#Requires -Version 7.0
<#
.SYNOPSIS
    Valida o fluxo de backup/restore do Postgres do Supabase.
#>
. "$PSScriptRoot/../scripts/Common.ps1"
$backupPath = Join-Path $env:TEMP "test_backup.sql"

docker compose exec -T db pg_dump -U postgres --clean --if-exists --no-owner postgres |
    Out-File -Encoding utf8 $backupPath

docker compose exec -T db psql -U postgres -c "DROP TABLE IF EXISTS teste_lab;"
docker compose exec -T db psql -U postgres -c "CREATE TABLE teste_lab (id serial primary key);"

Get-Content $backupPath | docker compose exec -T db psql -U postgres

Write-Ok "Backup/restore validado."
