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
  description = "The environment in which the resource runs"
  type        = set(string)
  default     = ["dev", "prod"]
  validation {
    condition     = alltrue([for e in var.envs : contains(["dev", "prod"], e)])
    error_message = "only valid envs are dev and prod"
  }
  validation {
    condition     = length(var.envs) > 0
    error_message = "envs must contain at least one environment."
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
