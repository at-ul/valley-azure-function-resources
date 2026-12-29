data "azurerm_application_insights" "app_6232531b_5c14_8c78_a6c8_249153cba6de" {
  name                = "vlyappinstestablsoft"
  resource_group_name = "rg-valley-ablsoft-dev-sys"
}

module "app_6232531b_5c14_8c78_a6c8_249153cba6de" {
  source  = "app.terraform.io/Ahead/valley-functionapp/azurerm"
  version = "1.0.0"

  function_app_name   = "vb-v1-oauth-dev-dev-6232531b5c14"
  os_type             = "Linux"
  resource_group_name = "rg-valley-ablsoft-dev-proc"
  location            = "centralindia"
  plan_mode           = "New"
  plan_sku            = "B1"

  storage_account_name                   = "vlyablsoftdevsa8ae72343"
  storage_account_id                     = "/subscriptions/8ae72343-7bab-4f48-88d0-294356d13348/resourceGroups/rg-valley-ablsoft-dev-sys/providers/Microsoft.Storage/storageAccounts/vlyablsoftdevsa8ae72343"
  application_insights_id                = data.azurerm_application_insights.app_6232531b_5c14_8c78_a6c8_249153cba6de.id
  application_insights_connection_string = data.azurerm_application_insights.app_6232531b_5c14_8c78_a6c8_249153cba6de.connection_string
  log_analytics_workspace_id             = "/subscriptions/8ae72343-7bab-4f48-88d0-294356d13348/resourceGroups/rg-valley-ablsoft-dev-sys/providers/Microsoft.OperationalInsights/workspaces/vlylawdevablsoft"

  inbound_subnet_id                 = "/subscriptions/8ae72343-7bab-4f48-88d0-294356d13348/resourceGroups/rg-valley-ablsoft-dev-sys/providers/Microsoft.Network/virtualNetworks/Platform-Team-Dev-VNet/subnets/ablsoft-eodprc-ingress-snet"
  outbound_subnet_id                = "/subscriptions/8ae72343-7bab-4f48-88d0-294356d13348/resourceGroups/rg-valley-ablsoft-dev-sys/providers/Microsoft.Network/virtualNetworks/Platform-Team-Dev-VNet/subnets/fex-shared2-egress-snet"
  function_app_private_dns_zone_ids = ["/subscriptions/8ae72343-7bab-4f48-88d0-294356d13348/resourceGroups/rg-valley-ablsoft-dev-sys/providers/Microsoft.Network/privateDnsZones/privatelink.azurewebsites.net"]
  public_network_access_enabled     = false
  https_only                        = true
  minimum_tls_version               = "1.2"
  vnet_route_all_enabled            = true

  tags = {
    app                = "ablsoft"
    dept               = "platform"
    environment        = "dev"
    managed-by         = "harness-idp"
    owner              = "Valley_Bank"
    request-id         = "6232531b-5c14-8c78-a6c8-249153cba6de"
    source-application = "ablsoft"
    workload-type      = "http"
  }
}

