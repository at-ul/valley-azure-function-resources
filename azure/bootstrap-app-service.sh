#!/usr/bin/env bash
set -euo pipefail

config="$(dirname "${BASH_SOURCE[0]}")/dev.json"
value() { jq -er "$1" "$config"; }
subscription=$(value .subscription_id)
tenant=$(value .tenant_id)
rg=$(value .resource_group_name)
vnet=$(value .vnet_name)
subnet=$(value .app_service.outbound_subnet)
prefix=$(value .app_service.outbound_subnet_cidr)
delegation=Microsoft.Web/serverFarms

[[ $(az account show --subscription "$subscription" --query tenantId -o tsv) == "$tenant" ]]
existing=$(az network vnet subnet list --subscription "$subscription" -g "$rg" --vnet-name "$vnet" \
  --query "[?name=='$subnet'] | [0]" -o json)
if [[ -z $existing || $existing == null ]]; then
  existing=$(az network vnet subnet create --subscription "$subscription" -g "$rg" --vnet-name "$vnet" \
    -n "$subnet" --address-prefixes "$prefix" --delegations "$delegation" -o json)
fi
jq -e --arg prefix "$prefix" --arg delegation "$delegation" \
  '([.addressPrefix] + (.addressPrefixes // []) | map(select(. != null)) | unique) as $prefixes
   | select($prefixes == [$prefix] and ([.delegations[].serviceName] == [$delegation])).id' \
  <<< "$existing"
