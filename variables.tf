variable "subscription_id" {
  description = "Azure Subscription-A ID"
  type        = string
  default     = "d43cfc00-05ff-466d-b805-0e7aaf4f309b"
}

variable "admin_password" {
  description = "Password for the vm-test-1 Windows VM"
  type        = string
  sensitive   = true
}