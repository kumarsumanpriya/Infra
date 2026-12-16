variable "rgs" {
  description = "Map of Azure resource groups to create."
  type        = map(any)
  default     = {}
}

variable "vnets" {
  description = "Map of Azure virtual networks to create."
  type        = map(any)
  default     = {}
}

variable "subnets" {
  description = "Map of Azure subnets and associated NSGs to create."
  type        = map(any)
  default     = {}
}

variable "vms" {
  description = "Map of Linux virtual machine configurations to deploy."
  type        = map(any)
  default     = {}
}

variable "admin_ssh_public_key" {
  description = "SSH public key used for Linux VM administrator authentication."
  type        = string
  sensitive   = true
}
