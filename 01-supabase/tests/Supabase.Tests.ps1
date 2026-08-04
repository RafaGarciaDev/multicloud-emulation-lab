BeforeAll {
    . "$PSScriptRoot/../../scripts/Common.ps1"
    $envPath = "$PSScriptRoot/../supabase/docker/.env"
    $anonKey = (Get-Content $envPath | Where-Object { $_ -match '^ANON_KEY=' }) -replace '^ANON_KEY=', ''
}

Describe "Etapa 01 - Supabase (backend base)" {

    Context "Serviço" {
        It "Kong (gateway) responde em http://localhost:8000" {
            # Kong exige 'apikey' em toda rota — sem ela responde 401, o que é esperado aqui.
            Wait-ForHttp -Url "http://localhost:8000" -TimeoutSeconds 30 -ExpectedStatusCodes @(200, 401, 404) | Should -BeTrue
        }
        It "Auth health retorna status ok" {
            # GoTrue >= v2.189 não retorna mais um campo "status" no /health, só metadados do serviço.
            $health = Invoke-RestMethod -Uri "http://localhost:8000/auth/v1/health" -Headers @{ apikey = $anonKey } -TimeoutSec 10
            $health.name | Should -Be "GoTrue"
        }
    }

    Context "Rede" {
        It "Rede multicloud_net existe" {
            (docker network ls --filter "name=^multicloud_net$" --format "{{.Name}}") | Should -Be "multicloud_net"
        }
    }
}
