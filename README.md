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
   the generated Terraform root. Plan and Provision modes use the Azure
   workload identity and Entra-authenticated Blob state. Provision applies
   the exact saved, create-only plan from the same run.
4. The final step verifies ARM configuration, the private endpoint and the
   selected role assignments. It publishes the generated files and
   `catalog-info.yaml` under `resources/dev/<application>/`.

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

The pipeline needs Harness CI Run workload identity for Azure, Azure Blob
state access, constrained role-assignment rights at the host and selected
Blob scopes, and Git write access to this repository for publication.
