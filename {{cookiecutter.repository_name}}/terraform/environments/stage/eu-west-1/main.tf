terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {}
}

provider "aws" {
  region = "eu-west-1"

  default_tags {
    tags = {
      Environment                     = "stage"
      BusinessUnit                    = "pme"
      TeamFunction                    = "{{cookiecutter.team_function}}"
      TeamName                        = "{{cookiecutter.team_name}}"
      Maintainer                      = "{{cookiecutter.maintainer}}"
      Product                         = "{{cookiecutter.product}}"
      ProductShortName                = "{{cookiecutter.service_name}}"
      Source                          = "{{cookiecutter.repository_name}}/blob/main/terraform"
      DataClassification              = "company_confidential"
      DataClassificationPolicyVersion = "ZEN-IS-POL-001"
      Project                         = "{{cookiecutter.project}}"
      ManagedBy                       = "terraform"
    }
  }
}

module "dbt" {
  source = "../../../modules/dbt"

  project_name   = "{{cookiecutter.service_name}}"
  environment    = "stage"
  aws_region     = "{{cookiecutter.aws_region}}"
  vpc_id         = var.vpc_id
  subnet_ids     = var.subnet_ids
  glue_database  = var.glue_database
  s3_data_bucket = var.s3_data_bucket
}

variable "vpc_id" {
  description = "VPC ID for ECS tasks"
  type        = string
}

variable "subnet_ids" {
  description = "Subnet IDs for ECS tasks"
  type        = list(string)
}

variable "glue_database" {
  description = "Glue catalog database name"
  type        = string
}

variable "s3_data_bucket" {
  description = "S3 bucket for data lake storage"
  type        = string
}

output "ecr_repository_url" {
  value = module.dbt.ecr_repository_url
}

output "ecs_cluster_name" {
  value = module.dbt.ecs_cluster_name
}

output "ecs_task_definition_arn" {
  value = module.dbt.ecs_task_definition_arn
}

output "task_security_group_id" {
  value = module.dbt.task_security_group_id
}
