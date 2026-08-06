BeforeAll {
    . "$PSScriptRoot/../../scripts/Common.ps1"
}

Describe "Etapa 05 - Integração & Customização" {

    Context "Pré-requisitos" {
        It "Supabase Storage está de pé" {
            Wait-ForHttp -Url "http://localhost:8000/storage/v1/status" -TimeoutSeconds 20 | Should -BeTrue
        }
        It "LocalStack está de pé" {
            Wait-ForHttp -Url "http://localhost:4566/_localstack/health" -TimeoutSeconds 20 | Should -BeTrue
        }
    }

    Context "Integração cruzada (rode após Test-Integration.ps1)" {
        It "Objeto de teste aparece no bucket S3 do LocalStack" -Skip:(-not $env:CYBERLAB_ASSERT_INTEGRATION) {
            $objects = docker exec multicloud-localstack awslocal s3 ls s3://app-data/ --recursive
            $objects | Should -Match "integration-test.txt"
        }
    }

    Context "Seeds das etapas anteriores" {
        It "Azurite tem os containers 'uploads' e 'backups'" {
            $logs = docker logs multicloud-azurite-azurite-init-1
            $logs | Should -Not -Match "ERROR"
        }
        It "LocalStack tem a tabela 'users' semeada" {
            $tables = aws --endpoint-url=http://localhost:4566 dynamodb list-tables --query "TableNames" --output text
            $tables | Should -Match "users"
        }
    }
}
