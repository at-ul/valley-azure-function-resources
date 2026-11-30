#!/usr/bin/env python3
"""Inspect a saved plan or verify the Azure Function App after apply."""

import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess
import time
import urllib.error
import urllib.parse
import urllib.request

from codegen import read_json, write_json

AZURE = "https://management.azure.com"
ACCOUNT_URL = "https://app.harness.io/ng/account/0Z0vv0uwRoax_oZ62jBFfg"


def terraform(root, *arguments):
    command = ["terraform", f"-chdir={root}", *arguments]
    return json.loads(subprocess.check_output(command))


def plan(root):
    saved_plan = root / "create.tfplan"
    raw = terraform(root, "show", "-json", saved_plan.name)
    changes = [
        {"address": item["address"], "actions": item["change"]["actions"]}
        for item in raw.get("resource_changes", [])
        if item["change"]["actions"] not in (["no-op"], ["read"])
    ]
    summary = {
        "applyable": raw.get("applyable", bool(changes)),
        "sha256": hashlib.sha256(saved_plan.read_bytes()).hexdigest(),
        "changes": changes,
    }
    write_json(root / "plan-summary.json", summary)
    print((root / "plan-summary.json").read_text(), end="")
    if any(item["actions"] != ["create"] for item in changes):
        raise SystemExit("Create-only policy rejected a plan containing changes to existing resources.")


def azure_token():
    token_url = f"https://login.microsoftonline.com/{os.environ['ARM_TENANT_ID']}/oauth2/v2.0/token"
    form = urllib.parse.urlencode({
        "client_id": os.environ["ARM_CLIENT_ID"],
        "client_assertion": os.environ["ARM_OIDC_TOKEN"],
        "client_assertion_type": "urn:ietf:params:oauth:client-assertion-type:jwt-bearer",
        "grant_type": "client_credentials",
        "scope": f"{AZURE}/.default",
    }).encode()
    request = urllib.request.Request(token_url, data=form)
    with urllib.request.urlopen(request, timeout=30) as response:
        return json.load(response)["access_token"]


def arm_read(token, resource_id, version):
    if not resource_id.startswith("/subscriptions/"):
        raise ValueError("Expected an Azure resource ID")
    url = f"{AZURE}{resource_id}?api-version={version}"
    request = urllib.request.Request(url, headers={"Authorization": f"Bearer {token}"})
    for attempt in range(5):
        try:
            with urllib.request.urlopen(request, timeout=30) as response:
                return json.load(response)
        except urllib.error.HTTPError as exc:
            if exc.code not in (404, 429, 500, 503) or attempt == 4:
                raise
            time.sleep(2 ** attempt)


def verify(root):
    values = read_json(root / "request.json")
    outputs = {key: item["value"] for key, item in terraform(root, "output", "-json").items()}
    arm_token = azure_token()
    app = arm_read(arm_token, outputs["function_id"], "2024-04-01")
    props = app["properties"]
    if props["publicNetworkAccess"] != "Disabled":
        raise RuntimeError("Function App public ingress is not disabled.")
    identities = app["identity"]["userAssignedIdentities"]
    if outputs["runtime_identity_id"].casefold() not in {key.casefold() for key in identities}:
        raise RuntimeError("The expected managed identity is not attached to the Function App.")
    endpoint_states = [
        item["properties"]["privateLinkServiceConnectionState"]["status"]
        for item in props.get("privateEndpointConnections", [])
    ]
    if "Approved" not in endpoint_states:
        raise RuntimeError("Azure has not approved the Function App private endpoint.")
    for service, version in (("blob", "2022-04-01"), ("cosmos", "2024-11-15")):
        grant_id = outputs["connection_grants"][service]
        if values["services"][service]["enabled"] != bool(grant_id):
            raise RuntimeError(f"Missing or unexpected {service} grant.")
        if grant_id:
            grant = arm_read(arm_token, grant_id, version)
            if grant["properties"]["principalId"].casefold() != outputs["runtime_principal_id"].casefold():
                raise RuntimeError(f"{service} grant belongs to a different principal.")

    resource = {
        "apiVersion": "harness.io/v1",
        "kind": "Resource",
        "type": "azure-function",
        "identifier": values["compute"]["name"].replace("-", "_"),
        "name": values["compute"]["name"],
        "owner": values["application"]["owner"],
        "orgIdentifier": "Valley_Bank",
        "projectIdentifier": "ValleyBankInfra",
        "metadata": {
            "description": f"Private Azure Function App for {values['application']['name']} in dev",
            "tags": ["azure", "azure-functions", "dev"],
            "links": [{"title": "Azure Function App", "url": f"https://portal.azure.com/#resource{outputs['function_id']}/overview"}],
        },
        "spec": {},
    }
    execution = os.environ.get("PIPELINE_EXECUTION_ID")
    if execution:
        resource["metadata"]["links"].append({
            "title": "Harness execution",
            "url": f"{ACCOUNT_URL}/ci/orgs/Valley_Bank/projects/ValleyBankInfra/pipelines/Provision_Azure_Function/executions/{execution}/pipeline",
        })
    result = {"functionHostname": outputs["function_hostname"], "functionId": outputs["function_id"], "identityId": outputs["runtime_identity_id"], "ingress": "private", "verifiedGrants": outputs["connection_grants"], "executionId": execution}
    write_json(root / "catalog-info.yaml", resource)  # JSON is valid YAML.
    write_json(root / "provision-result.json", result)
    print((root / "provision-result.json").read_text(), end="")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=["plan", "verify"])
    parser.add_argument("root", type=Path)
    args = parser.parse_args()
    {"plan": plan, "verify": verify}[args.action](args.root)


if __name__ == "__main__":
    main()
