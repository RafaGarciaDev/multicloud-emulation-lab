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
        It "'uploads' e 'backups' existem de verdade no Azurite" {
            # Antes: só checava ausência de "ERROR" no `docker compose logs azurite-init"
            # — sem contexto de compose válido isso nem rodava (stderr "no
            # configuration file provided"), e mesmo rodando nunca checou as
            # strings 'uploads'/'backups' de verdade. Consulta real via az cli
            # contra o Azurite, igual ao que o próprio azurite-init faz.
            $connStr = "DefaultEndpointsProtocol=http;AccountName=devstoreaccount1;" +
                "AccountKey=Eby8vdM02xNOcqFlqUwJPLlmEtlCDXJ1OUzFT50uSRZ6IFsuFq2UVErCz4I6tq/K1SZFPTOtr/KBHBeksoGMGw==;" +
                "BlobEndpoint=http://multicloud-azurite:10000/devstoreaccount1;"
            $containers = docker run --rm --network multicloud_net `
                -e AZURE_STORAGE_CONNECTION_STRING=$connStr `
                mcr.microsoft.com/azure-cli:latest az storage container list --output tsv --query "[].name"
            $containers | Should -Contain "uploads"
            $containers | Should -Contain "backups"
        }
    }
}
