BeforeAll {
    . "$PSScriptRoot/../../scripts/Common.ps1"
}

Describe "Etapa 08 - Integração Ponta a Ponta" {

    Context "Rede" {
        It "Rede multicloud_net existe" {
            (docker network ls --filter "name=^multicloud_net$" --format "{{.Name}}") | Should -Be "multicloud_net"
        }
    }

    Context "Todos os serviços de pé simultaneamente (perfil 'all')" {
        It "Supabase, LocalStack, Azurite e LocalCloud respondem ao mesmo tempo" {
            $supabase   = Wait-ForHttp -Url "http://localhost:8000/auth/v1/health" -TimeoutSeconds 15
            $localstack = Wait-ForHttp -Url "http://localhost:4566/_localstack/health" -TimeoutSeconds 15
            $azurite    = (Test-NetConnection -ComputerName localhost -Port 10000 -WarningAction SilentlyContinue).TcpTestSucceeded
            $localcloud = Wait-ForHttp -Url "http://localhost:8080" -TimeoutSeconds 15

            $supabase   | Should -BeTrue
            $localstack | Should -BeTrue
            $azurite    | Should -BeTrue
            $localcloud | Should -BeTrue
        }
    }

    Context "Ciclo integração (rode manualmente antes: Test-Integration.ps1 da Etapa 5)" {
        It "Objeto de integração Supabase->LocalStack existe" -Skip:(-not $env:CYBERLAB_FULL_CYCLE) {
            $objects = docker compose exec -T localstack awslocal s3 ls s3://app-data/
            $objects | Should -Match "integration-test.txt"
        }
    }
}
