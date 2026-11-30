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
   the generated Terraform root. Plan and Provision modes use a dedicated Entra service principal
   and Entra-authenticated Blob state. Provision applies
   the exact saved, create-only plan from the same run.
4. The final step verifies ARM configuration, the private endpoint and the
   selected role assignments. It publishes the generated files and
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

## Azure credentials

Store the sandbox service principal's application ID in the project String
variable `Valley_Azure_Functions_Client_Id`, and its short-lived key in the
project secret `Valley_Azure_Functions_Client_Secret` in Harness Secret Manager.
Neither is a form input. Run `azure/authorize-provisioner.sh <application-id>`
as the sandbox owner once to authorize the principal on this lab only.
The workflow also requires write access to this repository for publication.
