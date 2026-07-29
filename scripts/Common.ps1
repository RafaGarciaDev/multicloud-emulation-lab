# Common.ps1 — funções compartilhadas por todos os scripts do MultiCloud Emulation Lab
# Dot-source este arquivo no início de cada script: . "$PSScriptRoot/../scripts/Common.ps1"

function Write-Step {
    param([Parameter(Mandatory)][string]$Message)
    Write-Host "`n==> $Message" -ForegroundColor Cyan
}

function Write-Ok {
    param([Parameter(Mandatory)][string]$Message)
    Write-Host "[OK] $Message" -ForegroundColor Green
}

function Write-Fail {
    param([Parameter(Mandatory)][string]$Message)
    Write-Host "[FALHOU] $Message" -ForegroundColor Red
}

function Test-DockerRunning {
    try {
        docker info *> $null
        if ($LASTEXITCODE -ne 0) { throw "docker info retornou erro" }
        return $true
    } catch {
        Write-Fail "Docker não está rodando. Abra o Docker Desktop e tente novamente."
        return $false
    }
}

function Wait-ForHttp {
    param(
        [Parameter(Mandatory)][string]$Url,
        [int]$TimeoutSeconds = 120,
        [int]$IntervalSeconds = 3,
        [int[]]$ExpectedStatusCodes = @(200, 401, 302, 404)
    )
    $elapsed = 0
    while ($elapsed -lt $TimeoutSeconds) {
        try {
            $resp = Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 5 -SkipCertificateCheck -ErrorAction Stop
            if ($ExpectedStatusCodes -contains $resp.StatusCode) { return $true }
        } catch {
            if ($_.Exception.Response -and $ExpectedStatusCodes -contains [int]$_.Exception.Response.StatusCode) {
                return $true
            }
        }
        Start-Sleep -Seconds $IntervalSeconds
        $elapsed += $IntervalSeconds
    }
    return $false
}

function Get-ContainerHealth {
    param([Parameter(Mandatory)][string]$ContainerName)
    $inspect = docker inspect --format='{{if .State.Health}}{{.State.Health.Status}}{{else}}{{.State.Status}}{{end}}' $ContainerName 2>$null
    if ($LASTEXITCODE -ne 0) { return "not-found" }
    return $inspect.Trim()
}

function Assert-ContainerRunning {
    param([Parameter(Mandatory)][string]$ContainerName)
    $status = Get-ContainerHealth -ContainerName $ContainerName
    return ($status -eq "running" -or $status -eq "healthy" -or $status -eq "no-healthcheck")
}

function New-ExternalNetworkIfMissing {
    param(
        [Parameter(Mandatory)][string]$Name,
        [string]$Subnet,
        [switch]$Internal
    )
    $exists = docker network ls --filter "name=^$Name$" --format "{{.Name}}"
    if ($exists -eq $Name) {
        Write-Ok "Rede '$Name' já existe."
        return
    }
    $args = @("network", "create", "--driver", "bridge")
    if ($Subnet) { $args += @("--subnet", $Subnet) }
    if ($Internal) { $args += "--internal" }
    $args += $Name
    docker @args | Out-Null
    Write-Ok "Rede '$Name' criada."
}
