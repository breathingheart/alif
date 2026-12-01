variable "aws_region" {
  type = string
}

variable "account_id" {
  type = string
}

variable "project" {
  type = string
}

variable "environment" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "availability_zones" {
  type = list(string)
}

variable "public_subnet_cidrs" {
  type = list(string)
}

variable "private_subnet_cidrs" {
  type = list(string)
}

variable "instance_type" {
  type = string
}

variable "app_port" {
  type = number
}

variable "health_check_path" {
  type = string
}

variable "app_repo_url" {
  type = string
}

variable "app_repo_branch" {
  type = string
}

variable "db_name" {
  type = string
}

variable "db_username" {
  type = string
}

variable "db_instance_class" {
  type = string
}

variable "db_allocated_storage" {
  type = number
}

variable "db_engine_version" {
  type = string
}

variable "db_backup_retention_days" {
  type = number

  validation {
    condition     = var.db_backup_retention_days >= 0 && var.db_backup_retention_days <= 1
    error_message = "db_backup_retention_days must be between 0 and 1 for the AWS free tier."
  }
}

variable "price_class" {
  type = string
}

variable "github_repo" {
  type = string
}

variable "pipeline_policy_arn" {
  type = string
}