output "cluster_name" {
  value = module.eks.cluster_name
}

output "ecr_repository_urls" {
  value = module.ecr.repository_urls
}

output "github_role_arn" {
  value = try(module.iam[0].github_role_arn, null)
}

output "private_subnet_ids" {
  value = module.vpc.private_subnet_ids
}
