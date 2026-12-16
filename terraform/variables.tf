variable "project" {
  type    = string
  default = "production-3-tier-devsecops"
}

variable "environment" {
  type = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be dev, staging, or prod"
  }
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "availability_zones" {
  type    = list(string)
  default = ["us-east-1a", "us-east-1b"]
}

variable "public_subnet_cidrs" {
  type    = list(string)
  default = ["10.0.0.0/24", "10.0.1.0/24"]
}

variable "private_subnet_cidrs" {
  type    = list(string)
  default = ["10.0.10.0/24", "10.0.11.0/24"]
}

variable "kubernetes_version" {
  type    = string
  default = "1.31"
}

variable "instance_types" {
  type    = list(string)
  default = ["t3.medium"]
}

variable "node_min_size" {
  type    = number
  default = 2
}

variable "node_desired_size" {
  type    = number
  default = 2
}

variable "node_max_size" {
  type    = number
  default = 4
}

variable "github_org" {
  type    = string
  default = ""
}

variable "github_repository" {
  type    = string
  default = "production-3-tier-devsecops"
}

variable "github_environment" {
  type    = string
  default = "production"
}

variable "budget_email" {
  type      = string
  default   = ""
  sensitive = true
}

variable "monthly_budget_usd" {
  type    = number
  default = 150
}
