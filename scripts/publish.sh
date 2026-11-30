#!/usr/bin/env bash
set -euo pipefail

repo=$1
generated=$2
app=$(jq -er '.application.name' "$generated/request.json")
destination="resources/dev/$app"
export GIT_TERMINAL_PROMPT=0
expected_origin=https://github.com/congr-atul-ations/valley-azure-function-resources.git
case "$(git -C "$repo" remote get-url origin)" in
  "$expected_origin"|"${expected_origin%.git}") ;;
  *) echo "Unexpected resources-repository origin" >&2; exit 1 ;;
esac

for attempt in 1 2 3; do
  git -C "$repo" fetch origin main
  git -C "$repo" switch --force-create publish-artifacts FETCH_HEAD
  mkdir -p "$repo/$destination"
  for file in idp-input.json request.json manifest.json backend.tf.json providers.tf.json resource.tf.json plan-summary.json provision-result.json catalog-info.yaml; do
    cp "$generated/$file" "$repo/$destination/"
  done
  if [ -f "$generated/.terraform.lock.hcl" ]; then
    cp "$generated/.terraform.lock.hcl" "$repo/$destination/"
  fi
  git -C "$repo" add -- "$destination"
  if git -C "$repo" diff --cached --quiet; then
    break
  fi
  git -C "$repo" -c user.name='ValleyBankInfra Harness' -c user.email='valleybankinfra-harness@users.noreply.github.com' commit -m "Record Azure Function App $app"
  if git -C "$repo" push origin HEAD:refs/heads/main; then
    break
  fi
  [ "$attempt" -lt 3 ] || exit 1
done

printf 'https://github.com/congr-atul-ations/valley-azure-function-resources/tree/main/%s\n' "$destination"
