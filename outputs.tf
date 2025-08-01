output "web_app_url" {
  value       = azurerm_linux_web_app.alwa.default_hostname
  description = "The URL of the deployed web app"
}
