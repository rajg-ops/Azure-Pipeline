output "console_url" {
  description = "OpenShift Web Console URL"
  value       = azurerm_redhat_openshift_cluster.aro.console_url
}

output "api_server" {
  description = "OpenShift API Server URL"
  value       = azurerm_redhat_openshift_cluster.aro.api_server_profile[0].url
}

output "cluster_id" {
  value = azurerm_redhat_openshift_cluster.aro.id
}
