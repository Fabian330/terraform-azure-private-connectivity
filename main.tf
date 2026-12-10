module "rg-test-1" {
  source = "./modules/rg-test-1"
}

module "rg-test-2" {
  source = "./modules/rg-test-2"

  admin_password = var.admin_password
}