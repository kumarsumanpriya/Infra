module "resource_group" {
  source = "../../modules/azurerm_resource_group"
  rgs    = var.rgs
}

module "virtual_network" {
  depends_on = [module.resource_group]
  source     = "../../modules/azurerm_virtual_network"
  vnets      = var.vnets
}

module "subnets" {
  depends_on = [module.virtual_network]
  source     = "../../modules/azurerm_subnet"
  subnets    = var.subnets
}

module "virtual_machines" {
  depends_on           = [module.subnets]
  source               = "../../modules/azurerm_virtual_machine"
  vms                  = var.vms
  admin_ssh_public_key = var.admin_ssh_public_key
}
