#!/usr/bin/env bash
set -euo pipefail

config="$(dirname "${BASH_SOURCE[0]}")/dev.json"
value() { jq -er "$1" "$config"; }
subscription=$(value .subscription_id)
tenant=$(value .tenant_id)
rg=$(value .resource_group_name)
region=$(value .location)
vnet=$(value .vnet_name)
egress=$(value .integration_subnet)
endpoints=$(value .endpoint_subnet)
state=$(value .state_storage)
host=$(value .host_storage)
blob=$(value .blob.account)
cosmos=$(value .cosmos.account)
insights=$(value .insights_name)
workspace=law-valley-idp-dev
rg_id="/subscriptions/$subscription/resourceGroups/$rg"

[ "$(az account show --subscription "$subscription" --query tenantId -o tsv)" = "$tenant" ]
az account set --subscription "$subscription"
az group show -n "$rg" --query name -o tsv
az functionapp list-flexconsumption-locations --query "[?name=='$region'].name" -o tsv | grep -Fx "$region"
for namespace in Microsoft.App Microsoft.Web Microsoft.Network Microsoft.Storage Microsoft.DocumentDB Microsoft.Insights Microsoft.OperationalInsights Microsoft.ManagedIdentity; do
  if [ "$(az provider show -n "$namespace" --query registrationState -o tsv)" != Registered ]; then
    az provider register -n "$namespace" --wait -o none
  fi
done

az network vnet create -g "$rg" -n "$vnet" -l "$region" --address-prefixes 10.83.0.0/23 -o none
az network vnet subnet create -g "$rg" --vnet-name "$vnet" -n "$egress" --address-prefixes 10.83.0.0/26 --delegations Microsoft.App/environments -o none
az network vnet subnet create -g "$rg" --vnet-name "$vnet" -n "$endpoints" --address-prefixes 10.83.0.64/26 --private-endpoint-network-policies Disabled -o none

storage() {
  az storage account create -g "$rg" -n "$1" -l "$region" --sku Standard_LRS --kind StorageV2 --min-tls-version TLS1_2 --https-only true --allow-blob-public-access false --allow-shared-key-access false --public-network-access "$2" -o none
}

storage "$state" Enabled
storage "$host" Disabled
storage "$blob" Disabled
az storage container-rm create -g "$rg" --storage-account "$state" -n "$(value .state_container)" --public-access off -o none
az storage container-rm create -g "$rg" --storage-account "$blob" -n "$(value .blob.container)" --public-access off -o none
az cosmosdb create -g "$rg" -n "$cosmos" --locations "regionName=$region" failoverPriority=0 isZoneRedundant=False --capabilities EnableServerless --disable-local-auth true --public-network-access Disabled -o none
az cosmosdb sql database create -g "$rg" -a "$cosmos" -n "$(value .cosmos.database)" -o none
az cosmosdb sql container create -g "$rg" -a "$cosmos" -d "$(value .cosmos.database)" -n "$(value .cosmos.container)" -p /id -o none

az monitor log-analytics workspace create -g "$rg" -n "$workspace" -l "$region" -o none
az monitor app-insights component create -g "$rg" --app "$insights" -l "$region" --application-type web --workspace "$rg_id/providers/Microsoft.OperationalInsights/workspaces/$workspace" -o none

zone() {
  az network private-dns zone create -g "$rg" -n "$1" -o none
  az network private-dns link vnet create -g "$rg" -z "$1" -n valley-idp-dev --virtual-network "$rg_id/providers/Microsoft.Network/virtualNetworks/$vnet" --registration-enabled false -o none
}

endpoint() {
  local name=$1 resource=$2 group=$3 zone_name=$4
  az network private-endpoint create -g "$rg" -n "$name" -l "$region" --vnet-name "$vnet" --subnet "$endpoints" --private-connection-resource-id "$resource" --group-id "$group" --connection-name "$name" -o none
  az network private-endpoint dns-zone-group create -g "$rg" --endpoint-name "$name" -n default --zone-name "$group" --private-dns-zone "$rg_id/providers/Microsoft.Network/privateDnsZones/$zone_name" -o none
}

zone privatelink.azurewebsites.net
for service in blob queue table; do
  zone "privatelink.$service.core.windows.net"
  endpoint "pe-host-$service" "$rg_id/providers/Microsoft.Storage/storageAccounts/$host" "$service" "privatelink.$service.core.windows.net"
done
zone privatelink.documents.azure.com
endpoint pe-team-blob "$rg_id/providers/Microsoft.Storage/storageAccounts/$blob" blob privatelink.blob.core.windows.net
endpoint pe-team-cosmos "$rg_id/providers/Microsoft.DocumentDB/databaseAccounts/$cosmos" Sql privatelink.documents.azure.com

az resource list -g "$rg" --query '[].{name:name,type:type}' -o table
