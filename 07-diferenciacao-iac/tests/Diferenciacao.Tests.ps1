BeforeAll {
    . "$PSScriptRoot/../../scripts/Common.ps1"
}

Describe "Etapa 07 - Diferenciação / IaC" {

    Context "Recursos provisionados via Terraform" {
        It "Bucket 'app-terraform-bucket' existe no LocalStack" {
            $buckets = aws --endpoint-url=http://localhost:4566 s3api list-buckets --query "Buckets[].Name" --output text
            $buckets | Should -Match "app-terraform-bucket"
        }
        It "Bucket tem versionamento habilitado (policy shift-left)" {
            $versioning = aws --endpoint-url=http://localhost:4566 s3api get-bucket-versioning --bucket app-terraform-bucket --query "Status" --output text
            $versioning | Should -Be "Enabled"
        }
    }
}
