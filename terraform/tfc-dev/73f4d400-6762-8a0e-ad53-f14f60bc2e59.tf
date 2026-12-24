data "azurerm_application_insights" "app_73f4d400_6762_8a0e_ad53_f14f60bc2e59" {
  name                = "vlyappinstestablsoft"
  resource_group_name = "rg-valley-ablsoft-dev-sys"
}

module "app_73f4d400_6762_8a0e_ad53_f14f60bc2e59" {
  source  = "app.terraform.io/Ahead/valley-functionapp/azurerm"
  version = "1.0.0"

  function_app_name   = "vb-payments-demo-dev-73f4d4006762"
  os_type             = "Linux"
  resource_group_name = "rg-valley-ablsoft-dev-proc"
  location            = "centralindia"
  plan_mode           = "New"
  plan_sku            = "B1"

  storage_account_name                   = "vlyablsoftdevsa8ae72343"
  storage_account_id                     = "/subscriptions/8ae72343-7bab-4f48-88d0-294356d13348/resourceGroups/rg-valley-ablsoft-dev-sys/providers/Microsoft.Storage/storageAccounts/vlyablsoftdevsa8ae72343"
  application_insights_id                = data.azurerm_application_insights.app_73f4d400_6762_8a0e_ad53_f14f60bc2e59.id
  application_insights_connection_string = data.azurerm_application_insights.app_73f4d400_6762_8a0e_ad53_f14f60bc2e59.connection_string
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
    request-id         = "73f4d400-6762-8a0e-ad53-f14f60bc2e59"
    source-application = "ablsoft"
    workload-type      = "http"
  }
}
