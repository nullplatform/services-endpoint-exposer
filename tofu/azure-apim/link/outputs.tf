output "operations" {
  description = "Identifiers of the operations this link owns"
  value       = sort(keys(local.operations))
}

output "backends" {
  description = "Identifiers of the backends this link owns"
  value       = sort(keys(var.backends))
}
