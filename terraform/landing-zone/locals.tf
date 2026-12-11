locals {
  # "hub" plus every workload environment; setunion dedupes if "hub" is ever added to var.envs
  all_envs = setunion(["hub"], var.envs)

  # Tags shared by every resource
  common_tags = {
    owner      = var.owner
    managed_by = "terraform"
  }

  # One tag map per environment, e.g. local.tags["dev"]
  tags = {
    for env in local.all_envs : env => merge(local.common_tags, { env = env })
  }
}
