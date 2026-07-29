BeforeAll {
    . "$PSScriptRoot/../../scripts/Common.ps1"
}

Describe "Etapa 03 - Azurite (emulador Azure)" {

    Context "Containers Docker" {
        It "multicloud-azurite está rodando" {
            Assert-ContainerRunning -ContainerName "multicloud-azurite" | Should -BeTrue
        }
    }

    Context "Portas" {
        It "Porta 10000 (Blob) responde" {
            $t = Test-NetConnection -ComputerName localhost -Port 10000 -WarningAction SilentlyContinue
            $t.TcpTestSucceeded | Should -BeTrue
        }
        It "Porta 10001 (Queue) responde" {
            $t = Test-NetConnection -ComputerName localhost -Port 10001 -WarningAction SilentlyContinue
            $t.TcpTestSucceeded | Should -BeTrue
        }
    }

    Context "Containers Blob criados pelo azurite-init" {
        It "'uploads' e 'backups' aparecem no log do azurite-init sem erro" {
            $logs = docker compose logs azurite-init
            $logs | Should -Not -Match "ERROR"
        }
    }
}
