variable "subscription_id" {
  type        = string
  description = "Azure Subscription ID"
}

variable "admin_login" {
  type        = string
  description = "SQL Server admin username"
}

variable "admin_password" {
  type        = string
  description = "SQL Server admin password"
  sensitive   = true
}

variable "location" {
  type    = string
  default = "Poland Central"
}

variable "repo_url" {
  type    = string
  default = "https://github.com/GeorgNikov/AzureWebAppDB"
}
