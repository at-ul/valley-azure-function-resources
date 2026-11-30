#!/usr/bin/env bash
set -euo pipefail

repo=$1
generated=$2
phase=$3
app=$(jq -er '.application.name | select(test("^[a-z][a-z0-9-]{1,18}[a-z0-9]$"))' "$generated/request.json")
destination="$repo/resources/dev/$app"

case "$phase" in
  plan)
    files=(idp-input.json request.json manifest.json backend.tf.json providers.tf.json resource.tf.json plan-summary.json .terraform.lock.hcl)
    ;;
  verified)
    files=(provision-result.json catalog-info.yaml)
    ;;
  *)
    printf 'Unknown publication phase: %s\n' "$phase" >&2
    exit 1
    ;;
esac

mkdir -p "$destination"
for file in "${files[@]}"; do
  cp -- "$generated/$file" "$destination/$file"
done
