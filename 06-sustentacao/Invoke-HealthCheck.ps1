#Requires -Version 7.0
<#
.SYNOPSIS
    Verifica a saude de todos os serviços do MultiCloud Emulation Lab.
#>
. "$PSScriptRoot/../scripts/Common.ps1"

Write-Step "Rodando health-check de todos os serviços"

$envPath = "$PSScriptRoot/../01-supabase/supabase/docker/.env"
$anonKey = (Get-Content $envPath | Where-Object { $_ -match '^ANON_KEY=' }) -replace '^ANON_KEY=', ''

$checks = @(
    # Kong exige header 'apikey' em toda rota, inclusive /auth/v1/health — sem ela responde 401.
    @{ Name = "Supabase Auth"; Url = "http://localhost:8000/auth/v1/health"; Headers = @{ apikey = $anonKey } },
    @{ Name = "LocalStack";    Url = "http://localhost:4566/_localstack/health"; Headers = @{} },
    @{ Name = "LocalCloud";    Url = "http://localhost:8090"; Headers = @{} }
)

$failed = $false
foreach ($c in $checks) {
    try {
        Invoke-RestMethod -Uri $c.Url -Headers $c.Headers -TimeoutSec 5 | Out-Null
        Write-Ok "$($c.Name) respondendo"
    } catch {
        Write-Fail "$($c.Name) falhou: $($_.Exception.Message)"
        $failed = $true
    }
}

$azurite = Test-NetConnection -ComputerName localhost -Port 10000 -WarningAction SilentlyContinue
if ($azurite.TcpTestSucceeded) { Write-Ok "Azurite respondendo" } else { Write-Fail "Azurite falhou"; $failed = $true }

if ($failed) { exit 1 }
Write-Ok "Todos os serviços saudáveis."
