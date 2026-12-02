output "function_id" {
  value = module.function_app.function_id
}

output "function_hostname" {
  value = module.function_app.function_hostname
}

output "runtime_identity_id" {
  value = module.function_app.runtime_identity_id
}

output "runtime_principal_id" {
  value = module.function_app.runtime_principal_id
}

output "connection_grants" {
  value = module.function_app.connection_grants
}
