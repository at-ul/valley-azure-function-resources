data "azurerm_application_insights" "app_d4fe4bce_3f10_861f_ac5b_1f032f5004f3" {
  name                = "vlyappinstestablsoft"
  resource_group_name = "rg-valley-ablsoft-dev-sys"
}

module "app_d4fe4bce_3f10_861f_ac5b_1f032f5004f3" {
  source = "git::ssh://git@github.com/at-ul/terraform-azurerm-functionapp.git?ref=c6776ea49fd1e246e0a1b6d0a6d100ef2b9b03f5"

  function_app_name   = "vb-uuid-approval-demo-dev-d4fe4bce3f10"
  os_type             = "Linux"
  resource_group_name = "rg-valley-ablsoft-dev-proc"
  location            = "centralindia"
  plan_mode           = "New"
  plan_sku            = "S1"

  storage_account_name                   = "vlyablsoftdevsa8ae72343"
  storage_account_id                     = "/subscriptions/8ae72343-7bab-4f48-88d0-294356d13348/resourceGroups/rg-valley-ablsoft-dev-sys/providers/Microsoft.Storage/storageAccounts/vlyablsoftdevsa8ae72343"
  application_insights_id                = data.azurerm_application_insights.app_d4fe4bce_3f10_861f_ac5b_1f032f5004f3.id
  application_insights_connection_string = data.azurerm_application_insights.app_d4fe4bce_3f10_861f_ac5b_1f032f5004f3.connection_string
  log_analytics_workspace_id             = "/subscriptions/8ae72343-7bab-4f48-88d0-294356d13348/resourceGroups/rg-valley-ablsoft-dev-sys/providers/Microsoft.OperationalInsights/workspaces/vlylawdevablsoft"

  inbound_subnet_id                 = "/subscriptions/8ae72343-7bab-4f48-88d0-294356d13348/resourceGroups/rg-valley-ablsoft-dev-sys/providers/Microsoft.Network/virtualNetworks/Platform-Team-Dev-VNet/subnets/ablsoft-eodprc-ingress-snet"
  outbound_subnet_id                = "/subscriptions/8ae72343-7bab-4f48-88d0-294356d13348/resourceGroups/rg-valley-ablsoft-dev-sys/providers/Microsoft.Network/virtualNetworks/Platform-Team-Dev-VNet/subnets/fex-shared2-egress-snet"
  function_app_private_dns_zone_ids = ["/subscriptions/8ae72343-7bab-4f48-88d0-294356d13348/resourceGroups/rg-valley-ablsoft-dev-sys/providers/Microsoft.Network/privateEndpoints/pe-ablsoft-dev-eodprc-8ae72343/privateDnsZoneGroups/default/privateDnsZoneConfigs/azurewebsites"]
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
    request-id         = "d4fe4bce-3f10-861f-ac5b-1f032f5004f3"
    source-application = "ablsoft"
    workload-type      = "http"
  }
}
