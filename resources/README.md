# Provisioned resources

Each provision run publishes its accepted request, three rendered Terraform
JSON files, module revision and safe plan summary under
`resources/dev/<app-name>/` before apply. After Azure verification, the
workflow adds the provision result and catalog Resource record. Terraform
state and binary plans stay outside Git.
