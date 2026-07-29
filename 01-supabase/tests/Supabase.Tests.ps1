BeforeAll {
    . "$PSScriptRoot/../../scripts/Common.ps1"
}

Describe "Etapa 01 - Supabase (backend base)" {

    Context "Serviço" {
        It "Kong (gateway) responde em http://localhost:8000" {
            Wait-ForHttp -Url "http://localhost:8000" -TimeoutSeconds 30 -ExpectedStatusCodes @(200, 404) | Should -BeTrue
        }
        It "Auth health retorna status ok" {
            $health = Invoke-RestMethod -Uri "http://localhost:8000/auth/v1/health" -TimeoutSec 10
            $health.status | Should -Be "ok"
        }
    }

    Context "Rede" {
        It "Rede multicloud_net existe" {
            (docker network ls --filter "name=^multicloud_net$" --format "{{.Name}}") | Should -Be "multicloud_net"
        }
    }
}
