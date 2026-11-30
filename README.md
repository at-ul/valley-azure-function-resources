# ValleyBankInfra Azure Function resources

This repository holds the approved development inventory, Azure bootstrap
scripts, and provisioned Function App records.

- `azure/dev.json` maps approved workflow selections to Azure resources.
- `azure/bootstrap.sh` prepares the shared development prerequisites.
- `azure/authorize-provisioner.sh` grants the development runner access
  to the resource group, Terraform state container, and approved storage scopes.
- `resources/dev/<application>/` contains the generated Terraform configuration,
  accepted request, plan summary, and verified provision record.

The [Harness repository](https://github.com/congr-atul-ations/valley-azure-function-harness)
contains the IDP form, pipeline, and generation scripts. The
[module repository](https://github.com/congr-atul-ations/valley-azure-function-module)
contains the reusable Terraform module.

The development inventory uses a private ingress endpoint, a separate delegated
egress subnet, approved data scopes, and Entra-authenticated Blob state. Run
`azure/authorize-provisioner.sh <principal-object-id>` as a sandbox owner to
authorize the system-assigned identity of `vm-valley-idp-runner`.
