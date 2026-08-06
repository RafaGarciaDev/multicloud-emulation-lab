BeforeAll {
    . "$PSScriptRoot/../../scripts/Common.ps1"
}

Describe "Etapa 06 - Sustentação" {

    Context "Health check de todos os serviços" {
        It "Supabase Auth responde" {
            Wait-ForHttp -Url "http://localhost:8000/auth/v1/health" -TimeoutSeconds 20 | Should -BeTrue
        }
        It "LocalStack responde" {
            Wait-ForHttp -Url "http://localhost:4566/_localstack/health" -TimeoutSeconds 20 | Should -BeTrue
        }
        It "Azurite responde" {
            $t = Test-NetConnection -ComputerName localhost -Port 10000 -WarningAction SilentlyContinue
            $t.TcpTestSucceeded | Should -BeTrue
        }
        It "LocalCloud responde" {
            # Porta 8090, não 8080 (remapeada na Etapa 04 — 8080 é do cyberlab-zabbix-web
            # nesta máquina). Falha esperada sob emulação QEMU (ver 04-localcloud/README.md);
            # não "corrigir" forçando passar.
            Wait-ForHttp -Url "http://localhost:8090" -TimeoutSeconds 20 | Should -BeTrue
        }
    }

    Context "Backup/restore (rode após Test-BackupRestore.ps1)" {
        It "Tabela de teste sobrevive ao ciclo backup->drop->restore" -Skip:(-not $env:CYBERLAB_ASSERT_BACKUP) {
            $exists = docker exec supabase-db psql -U postgres -tAc "SELECT to_regclass('public.teste_lab');"
            $exists.Trim() | Should -Be "teste_lab"
        }
    }

    Context "Versionamento de bucket (LocalStack)" {
        It "Bucket 'app-data' tem versionamento habilitado" {
            $versioning = aws --endpoint-url=http://localhost:4566 s3api get-bucket-versioning --bucket app-data --query "Status" --output text
            $versioning | Should -Be "Enabled"
        }
    }
}
