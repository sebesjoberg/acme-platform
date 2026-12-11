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
