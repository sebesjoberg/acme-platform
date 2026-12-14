variable "prefix" {
  description = "Short name put in front of every resource name, eg rg-<prefix>-hub"
  type        = string
  default     = "acme"
  validation {
    condition     = can(regex("^[a-z]{2,6}$", var.prefix))
    error_message = "prefix must be 2 to 6 lowercase letters (a-z)."
  }
}

variable "location" {
  description = "Location specifier eg 'swedencentral'"
  type        = string
  default     = "swedencentral"
  validation {
    condition     = var.location == "swedencentral"
    error_message = "location must be 'swedencentral'."
  }
}

variable "owner" {
  description = "The owner of the resource"
  type        = string
  default     = "sebastian"
  validation {
    condition     = length(var.owner) > 0
    error_message = "owner needs to be set"
  }
}

variable "envs" {
  description = "Workload environments: name => settings, eg dev = { address_space = \"10.1.0.0/16\" }"
  type = map(object({
    address_space = string
  }))
  default = {
    dev  = { address_space = "10.1.0.0/16" }
    prod = { address_space = "10.2.0.0/16" }
  }
  validation {
    condition     = alltrue([for e in keys(var.envs) : contains(["dev", "prod"], e)])
    error_message = "only valid envs are dev and prod"
  }
  validation {
    condition     = length(var.envs) > 0
    error_message = "envs must contain at least one environment."
  }
  validation {
    condition     = alltrue([for e in values(var.envs) : can(cidrhost(e.address_space, 0))])
    error_message = "every env address_space must be a valid CIDR, eg 10.1.0.0/16."
  }
}

variable "hub_subnets" {
  description = "Hub subnets: short name => settings. Names are built in main.tf, eg snet-<key> and nsg-<prefix>-hub-<key>"
  type = map(object({
    prefix = string
  }))
  default = {
    shared = { prefix = "10.0.1.0/24" }
    runner = { prefix = "10.0.2.0/24" }
    pe     = { prefix = "10.0.3.0/24" }
  }
  validation {
    condition     = alltrue([for s in values(var.hub_subnets) : can(cidrhost(s.prefix, 0))])
    error_message = "every hub subnet prefix must be a valid CIDR, eg 10.0.1.0/24."
  }
}

variable "spoke_subnets" {
  description = "Subnets created in every spoke VNet: short name => position in the env's address_space. Prefix = cidrsubnet(address_space, newbits, netnum)"
  type = map(object({
    newbits    = number
    netnum     = number
    delegation = optional(string)
  }))
  default = {
    app = { newbits = 8, netnum = 1 }                                            # 10.x.1.0/24
    pe  = { newbits = 8, netnum = 2 }                                            # 10.x.2.0/24
    aca = { newbits = 7, netnum = 2, delegation = "Microsoft.App/environments" } # 10.x.4.0/23
  }
  validation {
    condition     = alltrue([for s in values(var.spoke_subnets) : s.newbits > 0 && s.netnum >= 0])
    error_message = "newbits must be > 0 and netnum must be >= 0."
  }
  validation {
    condition     = alltrue([for s in values(var.spoke_subnets) : s.netnum < pow(2, s.newbits)])
    error_message = "netnum must fit in newbits (netnum < 2^newbits)."
  }
}
