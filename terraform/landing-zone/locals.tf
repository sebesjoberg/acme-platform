locals {
  # "hub" plus every workload environment; setunion dedupes if "hub" is ever added to var.envs
  all_envs = setunion(["hub"], keys(var.envs))

  # Tags shared by every resource
  common_tags = {
    owner      = var.owner
    managed_by = "terraform"
  }

  # One tag map per environment, e.g. local.tags["dev"]
  tags = {
    for env in local.all_envs : env => merge(local.common_tags, { env = env })
  }

  # One entry per env x spoke subnet, e.g. "dev-app" => { env = "dev", name = "app", prefix = "10.1.1.0/24" }
  spoke_subnets = {
    for pair in setproduct(keys(var.envs), keys(var.spoke_subnets)) :
    "${pair[0]}-${pair[1]}" => {
      env        = pair[0]
      name       = pair[1]
      delegation = var.spoke_subnets[pair[1]].delegation
      prefix = cidrsubnet(
        var.envs[pair[0]].address_space,
        var.spoke_subnets[pair[1]].newbits,
        var.spoke_subnets[pair[1]].netnum,
      )
    }
  }
}
