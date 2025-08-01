terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "4.38.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

resource "random_integer" "random" {
  min = 10000
  max = 99999
}

resource "azurerm_resource_group" "arg" {
  name     = "TaskBoardRg-${random_integer.random.result}"
  location = var.location
}

resource "azurerm_service_plan" "asp" {
  name                = "task-board-plan-${random_integer.random.result}"
  resource_group_name = azurerm_resource_group.arg.name
  location            = var.location
  os_type             = "Linux"
  sku_name            = "S1"
}


resource "azurerm_mssql_server" "sqlserver" {
  name                         = "task-board-sql-${random_integer.random.result}"
  resource_group_name          = azurerm_resource_group.arg.name
  location                     = var.location
  version                      = "12.0"
  administrator_login          = var.admin_login
  administrator_login_password = var.admin_password
}

resource "azurerm_mssql_database" "database" {
  name                 = "TaskBoardDB-${random_integer.random.result}"
  server_id            = azurerm_mssql_server.sqlserver.id
  collation            = "SQL_Latin1_General_CP1_CI_AS"
  license_type         = "LicenseIncluded"
  max_size_gb          = 2
  sku_name             = "S1"
  zone_redundant       = false
  storage_account_type = "Zone"
  geo_backup_enabled   = false
}

resource "azurerm_linux_web_app" "alwa" {
  name                = "TaskBoardApp-${random_integer.random.result}"
  resource_group_name = azurerm_resource_group.arg.name
  location            = var.location
  service_plan_id     = azurerm_service_plan.asp.id

  site_config {
    application_stack {
      dotnet_version = "6.0"
    }
    always_on = false
  }

  connection_string {
    name  = "DefaultConnection"
    type  = "SQLAzure"
    value = "Data Source=tcp:${azurerm_mssql_server.sqlserver.fully_qualified_domain_name},1433;Initial Catalog=${azurerm_mssql_database.database.name};User ID=${var.admin_login};Password=${var.admin_password};MultipleActiveResultSets=True"
  }

  depends_on = [
    azurerm_mssql_database.database
  ]

  timeouts {
    create = "20m"
    update = "20m"
  }
}

resource "azurerm_mssql_firewall_rule" "amfr" {
  name             = "TaskBoardFirewallRule1"
  server_id        = azurerm_mssql_server.sqlserver.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "0.0.0.0"
}

resource "azurerm_app_service_source_control" "assc" {
  app_id   = azurerm_linux_web_app.alwa.id
  repo_url = var.repo_url
  branch   = "main"
}
