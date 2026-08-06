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
            # Porta 8090, não 8080 (remapeada na Etapa 04 — 8080 é do cyberlab-zabbix-web
            # nesta máquina). Falha esperada sob emulação QEMU (ver 04-localcloud/README.md).
            $localcloud = Wait-ForHttp -Url "http://localhost:8090" -TimeoutSeconds 15

            $supabase   | Should -BeTrue
            $localstack | Should -BeTrue
            $azurite    | Should -BeTrue
            $localcloud | Should -BeTrue
        }
    }

    Context "Ciclo integração (rode manualmente antes: Test-Integration.ps1 da Etapa 5)" {
        It "Objeto de integração Supabase->LocalStack existe" -Skip:(-not $env:CYBERLAB_FULL_CYCLE) {
            $objects = docker exec multicloud-localstack awslocal s3 ls s3://app-data/ --recursive
            $objects | Should -Match "integration-test.txt"
        }
    }
}
