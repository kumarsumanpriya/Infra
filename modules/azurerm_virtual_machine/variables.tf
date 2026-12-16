variable "vms" {
  description = "Map of Linux virtual machine configurations to deploy."
  type        = map(any)
}

variable "admin_ssh_public_key" {
  description = "SSH public key used for Linux VM administrator authentication."
  type        = string
  sensitive   = true
}
