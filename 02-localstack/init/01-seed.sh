#!/bin/bash
awslocal s3 mb s3://app-data
awslocal s3api put-bucket-versioning --bucket app-data --versioning-configuration Status=Enabled
awslocal dynamodb create-table --table-name users \
  --attribute-definitions AttributeName=id,AttributeType=S \
  --key-schema AttributeName=id,KeyType=HASH --billing-mode PAY_PER_REQUEST
awslocal sqs create-queue --queue-name jobs