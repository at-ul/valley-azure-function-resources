module "function_app" {
  source  = "git::https://github.com/congr-atul-ations/valley-azure-function-module.git?ref=79a863becd9ad3807b7bbb24bdecd7a221440e8d"
  name    = "vb-payments-demo4-dev-a715e96e2"
  runtime = "python"

  scale = {
    memory_mb     = 2048
    max_instances = 40
  }

  tags = {
    dept        = "platform"
    apmnum      = "APM12345"
    app         = "payments-demo4"
    environment = "dev"
    managed-by  = "harness-idp"
  }

  platform = {
    resource_group_id     = "/subscriptions/8ae72343-7bab-4f48-88d0-294356d13348/resourceGroups/rg-valley-idp-dev"
    resource_group_name   = "rg-valley-idp-dev"
    location              = "westus3"
    host_storage_id       = "/subscriptions/8ae72343-7bab-4f48-88d0-294356d13348/resourceGroups/rg-valley-idp-dev/providers/Microsoft.Storage/storageAccounts/vbidphost8ae72343"
    insights_name         = "appi-valley-idp-dev"
    integration_subnet_id = "/subscriptions/8ae72343-7bab-4f48-88d0-294356d13348/resourceGroups/rg-valley-idp-dev/providers/Microsoft.Network/virtualNetworks/vnet-valley-idp-dev/subnets/functions-egress"
    endpoint_subnet_id    = "/subscriptions/8ae72343-7bab-4f48-88d0-294356d13348/resourceGroups/rg-valley-idp-dev/providers/Microsoft.Network/virtualNetworks/vnet-valley-idp-dev/subnets/private-endpoints"
    app_dns_zone_id       = "/subscriptions/8ae72343-7bab-4f48-88d0-294356d13348/resourceGroups/rg-valley-idp-dev/providers/Microsoft.Network/privateDnsZones/privatelink.azurewebsites.net"
  }

  connections = {}
}

output "function_id" {
  value = module.function_app.function_id
}

output "function_hostname" {
  value = module.function_app.function_hostname
}

output "runtime_identity_id" {
  value = module.function_app.runtime_identity_id
}

output "runtime_principal_id" {
  value = module.function_app.runtime_principal_id
}

output "connection_grants" {
  value = module.function_app.connection_grants
}
