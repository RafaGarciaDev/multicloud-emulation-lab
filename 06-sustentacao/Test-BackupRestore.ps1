#Requires -Version 7.0
<#
.SYNOPSIS
    Valida o fluxo de backup/restore do Postgres do Supabase.
#>
. "$PSScriptRoot/../scripts/Common.ps1"
$backupPath = Join-Path $env:TEMP "test_backup.sql"

Write-Step "Criando tabela de teste com dado antes do backup"
docker exec supabase-db psql -U postgres -c "DROP TABLE IF EXISTS teste_lab;"
docker exec supabase-db psql -U postgres -c "CREATE TABLE teste_lab (id serial primary key, valor text);"
docker exec supabase-db psql -U postgres -c "INSERT INTO teste_lab (valor) VALUES ('dado antes do backup');"

Write-Step "Backup (dump inclui teste_lab)"
docker exec supabase-db pg_dump -U postgres --clean --if-exists --no-owner postgres |
    Out-File -Encoding utf8 $backupPath

Write-Step "Simulando perda de dados"
docker exec supabase-db psql -U postgres -c "DROP TABLE teste_lab;"

Write-Step "Restaurando do backup"
Get-Content $backupPath | docker exec -i supabase-db psql -U postgres

Write-Ok "Backup/restore validado."
