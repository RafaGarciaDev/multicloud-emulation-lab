BeforeAll {
    . "$PSScriptRoot/../../scripts/Common.ps1"
}

Describe "Etapa 02 - LocalStack (emulador AWS)" {

    Context "Containers" {
        It "multicloud-localstack está rodando" {
            Assert-ContainerRunning -ContainerName "multicloud-localstack" | Should -BeTrue
        }
    }

    Context "Serviço" {
        It "Health endpoint responde" {
            Wait-ForHttp -Url "http://localhost:4566/_localstack/health" -TimeoutSeconds 30 | Should -BeTrue
        }
    }

    Context "Seed (rode após Setup-Seed.ps1)" {
        It "Bucket 'app-data' existe" {
            $buckets = aws --endpoint-url=http://localhost:4566 s3api list-buckets --query "Buckets[].Name" --output text
            $buckets | Should -Match "app-data"
        }
        It "Tabela DynamoDB 'users' existe" {
            $tables = aws --endpoint-url=http://localhost:4566 dynamodb list-tables --query "TableNames" --output text
            $tables | Should -Match "users"
        }
    }
}
