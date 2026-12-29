#!/usr/bin/env bash
set -euo pipefail

if [[ "$ResumeId" == new ]]; then
  [[ "$ExecutionId" =~ ^[A-Za-z0-9_-]+$ ]]
  digest=$(printf '%s' "ValleyBankInfra/Provision_Azure_Function_TFC/$ExecutionId" | sha256sum)
  RequestId="${digest:0:8}-${digest:8:4}-8${digest:13:3}-a${digest:17:3}-${digest:20:12}"
else
  RequestId="$ResumeId"
fi

[[ "$RequestId" =~ ^[0-9a-f]{8}-[0-9a-f]{4}-8[0-9a-f]{3}-a[0-9a-f]{3}-[0-9a-f]{12}$ ]]
export RequestId
printf 'Provisioning request UUID: %s\n' "$RequestId"
