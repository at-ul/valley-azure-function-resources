# Azure Function configuration

`dev`, `stage`, and `prod` are the IDP branch choices. A request publishes
`resources/<environment>/<application>/resource.tf` via its feature branch.
Use the Terraform files under `terraform/` as the baseline for each app
workspace and that environment's validated `azure/<environment>.json`
for backend settings. The request, plan, and verification result are logged
in Harness. The shared Terraform templates are maintained during onboarding.
