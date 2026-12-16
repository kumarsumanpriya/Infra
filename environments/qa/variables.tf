variable "rgs" {
  type    = map(any)
  default = {}
}

variable "vnets" {
  type    = map(any)
  default = {}
}

variable "subnets" {
  type    = map(any)
  default = {}
}

variable "vms" {
  type    = map(any)
  default = {}
}

variable "admin_ssh_public_key" {
  type      = string
  sensitive = true
}
