#!/usr/bin/env bash
set -euo pipefail
app_id=${1:?Pass the existing sandbox Entra application client ID}
config="$(dirname "${BASH_SOURCE[0]}")/dev.json"
value() { jq -er "$1" "$config"; }
subscription=$(value .subscription_id)
tenant=$(value .tenant_id)
rg=$(value .resource_group_name)
[[ $(az account show --subscription "$subscription" --query tenantId -o tsv) == "$tenant" ]]
principal=$(az ad sp show --id "$app_id" --query id -o tsv)
[[ $principal =~ ^[[:xdigit:]-]{36}$ ]]

rg_scope="/subscriptions/$subscription/resourceGroups/$rg"
storage="$rg_scope/providers/Microsoft.Storage/storageAccounts"
state_scope="$storage/$(value .state_storage)/blobServices/default/containers/$(value .state_container)"
host_scope="$storage/$(value .host_storage)"
blob_scope="$storage/$(value .blob.account)/blobServices/default/containers/$(value .blob.container)"

assign() {
  local role=$1 scope=$2
  shift 2
  az role assignment create --assignee-object-id "$principal" --assignee-principal-type ServicePrincipal --role "$role" --scope "$scope" "$@" --query '{scope:scope,role:roleDefinitionId}' -o json
}

delegate_blob_roles() {
  local roles=$1 scope=$2
  local condition
  condition="(!(ActionMatches{'Microsoft.Authorization/roleAssignments/delete'})) AND ((!(ActionMatches{'Microsoft.Authorization/roleAssignments/write'})) OR (@Request[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {$roles} AND @Request[Microsoft.Authorization/roleAssignments:PrincipalType] StringEqualsIgnoreCase 'ServicePrincipal' AND @Request[Microsoft.Authorization/roleAssignments:PrincipalId] GuidNotEquals $principal))"
  assign "Role Based Access Control Administrator" "$scope" --condition "$condition" --condition-version 2.0
}

assign Contributor "$rg_scope"
assign "Storage Blob Data Contributor" "$state_scope"
delegate_blob_roles "b7e6dc6d-f1e8-4753-8033-0f276bb0955b" "$host_scope"
delegate_blob_roles "2a2b9908-6ea1-4ae2-8e65-a410df84e7d1, ba92f5b4-2d11-453d-a403-e96b0029c9fe" "$blob_scope"
