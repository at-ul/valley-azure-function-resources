data "azurerm_application_insights" "app_feb4cb6e_0c9f_82f4_acb3_b104ba3669f3" {
  name                = "vlyappinstestablsoft"
  resource_group_name = "rg-valley-ablsoft-dev-sys"
}

module "app_feb4cb6e_0c9f_82f4_acb3_b104ba3669f3" {
  source  = "app.terraform.io/Ahead/valley-functionapp/azurerm"
  version = "1.0.0"

  function_app_name   = "vb-saved-reject-dev-feb4cb6e0c9f"
  os_type             = "Linux"
  resource_group_name = "rg-valley-ablsoft-dev-proc"
  location            = "centralindia"
  plan_mode           = "New"
  plan_sku            = "S1"

  storage_account_name                   = "vlyablsoftdevsa8ae72343"
  storage_account_id                     = "/subscriptions/8ae72343-7bab-4f48-88d0-294356d13348/resourceGroups/rg-valley-ablsoft-dev-sys/providers/Microsoft.Storage/storageAccounts/vlyablsoftdevsa8ae72343"
  application_insights_id                = data.azurerm_application_insights.app_feb4cb6e_0c9f_82f4_acb3_b104ba3669f3.id
  application_insights_connection_string = data.azurerm_application_insights.app_feb4cb6e_0c9f_82f4_acb3_b104ba3669f3.connection_string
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
    dept               = "engineering"
    environment        = "dev"
    managed-by         = "harness-idp"
    owner              = "atul.tiwari@ahead.com"
    request-id         = "feb4cb6e-0c9f-82f4-acb3-b104ba3669f3"
    source-application = "ablsoft"
    workload-type      = "http"
  }
}
