#!/usr/bin/env bash
# Source this from Azure-backed Run steps only. Never print the secret.
if [[ ! ${ARM_CLIENT_ID:-} =~ ^[[:xdigit:]]{8}-[[:xdigit:]]{4}-[[:xdigit:]]{4}-[[:xdigit:]]{4}-[[:xdigit:]]{12}$ ]]; then
  echo 'Set the Valley_Azure_Functions_Client_Id project variable to the sandbox application client ID.' >&2
  exit 1
fi
if [[ -z ${ARM_CLIENT_SECRET:-} || ${ARM_CLIENT_SECRET:-} == '<+'* ]]; then
  echo 'Set the Valley_Azure_Functions_Client_Secret project secret in Harness.' >&2
  exit 1
fi
