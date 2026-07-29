package main

deny[msg] {
  input.resource.aws_s3_bucket_versioning[_].versioning_configuration.status != "Enabled"
  msg := "todo bucket S3 precisa ter versionamento habilitado"
}
