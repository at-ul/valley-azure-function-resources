# ValleyBankInfra Azure Functions

Request a private Azure Function App in the Harness IDP form. The form offers
development-only Blob Storage and Cosmos DB for NoSQL access with explicit
read or read/write selections. The pipeline resolves the selections against
the platform inventory in `azure/dev.json`.

## Execution

1. Harness clones this repository and the immutable revision in
   `module-revision.txt` through the project GitHub connector.
2. The form inputs become a versioned `request.json`. Jinja renders the
   Terraform backend, providers, and module call as `.tf.json` files. The
   Generate step prints the request, templates, rendered files and exact
   Terraform module source.
3. Validate initializes the provider and module dependencies and validates
   the generated Terraform root. Plan and Provision modes use the dedicated
   Azure runner VM managed identity and Entra-authenticated Blob state.
4. Provision publishes the generated files and safe plan summary through the
   project GitHub connector, then applies the exact saved, create-only plan
   from the same run. Files at this stage document the requested resources.
5. The workflow verifies ARM configuration, the private endpoint and the
   selected role assignments. It publishes `provision-result.json` and
   `catalog-info.yaml` under `resources/dev/<application>/`. The native
   Register Catalog step adds the resulting Resource to the project catalog.

The catalog descriptor records infrastructure ownership. The module creates
the Function App hosting resource. Function code deployment and application
runtime data-plane testing are separate from provisioning.

## Files

- `.harness/workflow.yaml` defines the native Harness IDP form and trigger.
- `.harness/pipeline.yaml` is the source for the project pipeline.
- `azure/bootstrap.sh` prepares shared dev prerequisites using the Azure CLI.
- `azure/dev.json` maps approved form options to platform-owned resources.
- `example/form-input.json` is a non-provisioning example.
- The [module repository](https://github.com/congr-atul-ations/valley-azure-function-module)
  contains the reusable Terraform resources.

## Azure runner

The Developer Portal stage uses the project-scoped Docker delegate and runner
on `vm-valley-idp-runner` in the Azure lab. The Run steps use the VM's
system-assigned identity through Azure Instance Metadata Service.

Run `azure/authorize-provisioner.sh <principal-object-id>` as the sandbox owner
to authorize the VM identity on the dev resource group, state container, and
approved storage scopes. The workflow also requires write access to this
repository for publication. The delegate's registration token stays on the VM.

## Team inputs and platform defaults

Teams choose the runtime, workload intent, approved network profile, instance
memory, on-demand scale ceiling, and optional Blob or Cosmos container access.
The dev profile is West US 3 and resolves to an inbound private endpoint,
a separate Flex-delegated outbound subnet, and the platform private DNS zone.
The request log records the resolved IDs and the Azure plan uses those values.
Workload intent is catalog metadata. Teams configure the actual triggers,
bindings, and HTTP authentication when deploying the application code.

The platform defines the approved network inventory, host and deployment
storage, telemetry target, state backend, and managed identity conventions.
The PoC uses one shared dev host storage account. A production profile needs
approved landing-zone inventory, dedicated per-app host storage, an
authenticated HTTP ingress policy, and a deployment runner that can reach
the private endpoint. Each application uses zero always-ready instances in
this profile.
