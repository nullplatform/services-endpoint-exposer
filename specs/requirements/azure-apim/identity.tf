################################################################################
# Workload identity of the worker (optional)
#
# With var.workload_identity set, the worker gets its own user-assigned managed
# identity, federated with the Kubernetes ServiceAccount it runs as (AKS
# Workload Identity): no client secret exists to store or rotate. The roles of
# main.tf go to this identity, and the outputs carry what the agent needs
# (its worker_service_accounts entry).
#
# Without it, var.principal_id names an identity managed elsewhere.
################################################################################

locals {
  workload_identity    = var.workload_identity
  service_account_name = try(coalesce(local.workload_identity.service_account_name, "np-worker-endpoint-exposer"), null)
  principal_id         = local.workload_identity == null ? var.principal_id : azurerm_user_assigned_identity.worker[0].principal_id
}

# Checked before anything is planned: the role assignments depend on it, so a
# missing identity fails here with a clear message, not as a null principal_id.
resource "terraform_data" "identity_choice" {
  lifecycle {
    precondition {
      condition     = (var.principal_id == null) != (var.workload_identity == null)
      error_message = "Set exactly one of principal_id (an identity managed elsewhere) and workload_identity (this module creates it)."
    }
  }
}

resource "azurerm_user_assigned_identity" "worker" {
  count = local.workload_identity == null ? 0 : 1

  name                = coalesce(local.workload_identity.name, "id-${local.service_account_name}")
  resource_group_name = local.workload_identity.resource_group_name
  location            = local.workload_identity.location
  tags                = local.workload_identity.tags
}

resource "azurerm_federated_identity_credential" "worker" {
  count = local.workload_identity == null ? 0 : 1

  name                      = local.service_account_name
  user_assigned_identity_id = azurerm_user_assigned_identity.worker[0].id
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = local.workload_identity.oidc_issuer_url
  # Must match the worker pod's ServiceAccount exactly, or the sign-in fails
  # with AADSTS70021 (no matching federated identity record).
  subject = "system:serviceaccount:${local.workload_identity.kubernetes_namespace}:${local.service_account_name}"
}
