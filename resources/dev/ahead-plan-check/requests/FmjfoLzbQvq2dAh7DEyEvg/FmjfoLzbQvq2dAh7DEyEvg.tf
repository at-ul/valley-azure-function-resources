data "azurerm_application_insights" "function_app" {
  name                = "appi-valley-idp-dev"
  resource_group_name = "rg-valley-idp-dev"
}

module "function_app" {
  source = "git::https://github.com/at-ul/terraform-azurerm-functionapp.git?ref=c6776ea49fd1e246e0a1b6d0a6d100ef2b9b03f5"

  function_app_name   = "vb-ahead-plan-check-dev-96ce4bf84"
  os_type             = "Linux"
  resource_group_name = "rg-valley-idp-dev"
  location            = "westus3"
  plan_mode           = "New"
  plan_sku            = "B1"

  storage_account_name                   = "vbidphost8ae72343"
  storage_account_id                     = "/subscriptions/8ae72343-7bab-4f48-88d0-294356d13348/resourceGroups/rg-valley-idp-dev/providers/Microsoft.Storage/storageAccounts/vbidphost8ae72343"
  application_insights_id                = data.azurerm_application_insights.function_app.id
  application_insights_connection_string = data.azurerm_application_insights.function_app.connection_string
  log_analytics_workspace_id             = "/subscriptions/8ae72343-7bab-4f48-88d0-294356d13348/resourceGroups/rg-valley-idp-dev/providers/Microsoft.OperationalInsights/workspaces/law-valley-idp-dev"

  inbound_subnet_id                 = "/subscriptions/8ae72343-7bab-4f48-88d0-294356d13348/resourceGroups/rg-valley-idp-dev/providers/Microsoft.Network/virtualNetworks/vnet-valley-idp-dev/subnets/private-endpoints"
  outbound_subnet_id                = "/subscriptions/8ae72343-7bab-4f48-88d0-294356d13348/resourceGroups/rg-valley-idp-dev/providers/Microsoft.Network/virtualNetworks/vnet-valley-idp-dev/subnets/app-service-egress"
  function_app_private_dns_zone_ids = ["/subscriptions/8ae72343-7bab-4f48-88d0-294356d13348/resourceGroups/rg-valley-idp-dev/providers/Microsoft.Network/privateDnsZones/privatelink.azurewebsites.net"]
  public_network_access_enabled     = false
  https_only                        = true
  minimum_tls_version               = "1.2"
  vnet_route_all_enabled            = true

  service_role_assignments = {
    blob = {
      scope                = "/subscriptions/8ae72343-7bab-4f48-88d0-294356d13348/resourceGroups/rg-valley-idp-dev/providers/Microsoft.Storage/storageAccounts/vbidpblob8ae72343/blobServices/default/containers/team-data"
      role_definition_name = "Storage Blob Data Reader"
    }
  }

  tags = {
    dept        = "platform"
    apmnum      = "APM12345"
    app         = "ahead-plan-check"
    environment = "dev"
    managed-by  = "harness-idp"
  }
}

resource "azurerm_cosmosdb_sql_role_assignment" "function_app" {
  for_each = {
    selected = {
      account_name       = "vbidp-cosmos-8ae72343"
      resource_group     = "rg-valley-idp-dev"
      scope              = "/subscriptions/8ae72343-7bab-4f48-88d0-294356d13348/resourceGroups/rg-valley-idp-dev/providers/Microsoft.DocumentDB/databaseAccounts/vbidp-cosmos-8ae72343/dbs/appdata/colls/items"
      role_definition_id = "/subscriptions/8ae72343-7bab-4f48-88d0-294356d13348/resourceGroups/rg-valley-idp-dev/providers/Microsoft.DocumentDB/databaseAccounts/vbidp-cosmos-8ae72343/sqlRoleDefinitions/00000000-0000-0000-0000-000000000001"
    }
  }

  resource_group_name = each.value.resource_group
  account_name        = each.value.account_name
  scope               = each.value.scope
  role_definition_id  = each.value.role_definition_id
  principal_id        = module.function_app.managed_identity_principal_id
}
