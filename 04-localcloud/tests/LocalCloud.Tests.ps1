BeforeAll {
    . "$PSScriptRoot/../../scripts/Common.ps1"
}

Describe "Etapa 04 - LocalCloud (emulador GCP)" {

    Context "Containers" {
        It "multicloud-localcloud está rodando" {
            Assert-ContainerRunning -ContainerName "multicloud-localcloud" | Should -BeTrue
        }
    }

    Context "Serviço" {
        It "Console de saúde responde em http://localhost:8090" {
            Wait-ForHttp -Url "http://localhost:8090" -TimeoutSeconds 30 | Should -BeTrue
        }
    }

    Context "SDK GCP (rode após Connect-LocalCloudEnv.ps1)" {
        It "gcloud storage ls funciona apontando para o LocalCloud" -Skip:(-not $env:STORAGE_EMULATOR_HOST) {
            $result = gcloud storage ls gs:// 2>$null
            $LASTEXITCODE | Should -Be 0
        }
    }
}
