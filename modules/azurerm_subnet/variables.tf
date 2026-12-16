variable "subnets" {
  description = "Map of Azure subnets and associated NSGs to create."
  type        = map(any)
}
