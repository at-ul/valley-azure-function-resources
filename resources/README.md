# Provisioned resources

Each successful apply publishes one directory under `resources/dev/<app-name>/`.
It contains the accepted request, the three rendered Terraform JSON files, the
module revision, the safe plan summary, and the catalog Resource record.
Terraform state and binary plans stay outside Git.
