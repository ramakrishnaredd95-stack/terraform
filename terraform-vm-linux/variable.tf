variable "subscription_id" {
  description = "Azure subscription ID. Use an authenticated az login session or OIDC for credentials."
  type        = string
  sensitive   = true
}

variable "location" {
  description = "Azure region. This project is intended for Canada Central."
  type        = string
  default     = "canadacentral"

  validation {
    condition     = lower(var.location) == "canadacentral"
    error_message = "This Linux VM project must use the canadacentral region."
  }
}

variable "project_name" {
  description = "Short project name used in resource names."
  type        = string
  default     = "linuxvm"

  validation {
    condition     = can(regex("^[a-z0-9-]{3,20}$", var.project_name))
    error_message = "project_name must contain only lowercase letters, numbers, and hyphens (3-20 characters)."
  }
}

variable "resource_group_name" {
  description = "Resource group name."
  type        = string
  default     = null
}

variable "vm_name" {
  description = "Linux VM name."
  type        = string
  default     = "linux01"

  validation {
    condition     = can(regex("^[a-zA-Z0-9-]{1,64}$", var.vm_name))
    error_message = "vm_name must be 1-64 characters using letters, numbers, or hyphens."
  }
}

variable "vm_size" {
  description = "Azure VM size."
  type        = string
  default     = "Standard_B2s"
}

variable "admin_username" {
  description = "Linux administrator username. Password authentication is disabled."
  type        = string
  default     = "azureadmin"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}$", var.admin_username)) && !contains(["root", "admin", "administrator"], lower(var.admin_username))
    error_message = "admin_username must be 2-23 characters, start with a letter, and not be reserved."
  }
}

variable "ssh_public_key" {
  description = "Optional OpenSSH public key for the Linux administrator. Never commit the private key."
  type        = string
  default     = null
  sensitive   = true

  validation {
    condition     = var.ssh_public_key == null || can(regex("^(ssh-ed25519|ssh-rsa|ecdsa-sha2-nistp256) ", var.ssh_public_key))
    error_message = "ssh_public_key must be a valid OpenSSH public key."
  }
}

variable "admin_password" {
  description = "Sensitive Linux administrator password. Supply through an untracked tfvars file or TF_VAR_admin_password."
  type        = string
  default     = null
  sensitive   = true

  validation {
    condition = var.admin_password == null || (
      length(var.admin_password) >= 12 &&
      can(regex("[A-Z]", var.admin_password)) &&
      can(regex("[a-z]", var.admin_password)) &&
      can(regex("[0-9]", var.admin_password)) &&
      can(regex("[^A-Za-z0-9]", var.admin_password))
    )
    error_message = "admin_password must be at least 12 characters and contain upper, lower, numeric, and special characters."
  }
}

variable "vnet_address_space" {
  description = "Virtual network address space."
  type        = list(string)
  default     = ["10.30.0.0/16"]
}

variable "subnet_address_prefix" {
  description = "Subnet address range for the private Linux VM."
  type        = string
  default     = "10.30.1.0/24"
}

variable "allowed_ssh_source_prefixes" {
  description = "Approved source CIDRs for SSH. Empty means SSH is denied at the NSG."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for cidr in var.allowed_ssh_source_prefixes : can(cidrhost(cidr, 0))])
    error_message = "Every allowed_ssh_source_prefixes value must be a valid CIDR block."
  }
}

variable "enable_public_ip" {
  description = "Create and attach a public IP to the Linux VM."
  type        = bool
  default     = true
}

variable "os_disk_size_gb" {
  description = "Linux OS disk size."
  type        = number
  default     = 64

  validation {
    condition     = var.os_disk_size_gb >= 30
    error_message = "os_disk_size_gb must be at least 30 GB."
  }
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default = {
    environment = "dev"
    managed_by  = "terraform"
  }
}
