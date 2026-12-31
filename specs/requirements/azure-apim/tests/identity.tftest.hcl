mock_provider "azurerm" {
  mock_resource "azurerm_user_assigned_identity" {
    defaults = {
      id           = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-id/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-np-worker"
      client_id    = "11111111-1111-1111-1111-111111111111"
      principal_id = "22222222-2222-2222-2222-222222222222"
      tenant_id    = "33333333-3333-3333-3333-333333333333"
    }
  }
}

variables {
  api_management_id    = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-apim/providers/Microsoft.ApiManagement/service/apim-example"
  tfstate_container_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.Storage/storageAccounts/st/blobServices/default/containers/tfstate"
}

run "workload_identity_creates_and_federates" {
  command = apply
  variables {
    workload_identity = {
      resource_group_name  = "rg-id"
      location             = "eastus2"
      oidc_issuer_url      = "https://eastus2.oic.prod-aks.azure.com/tenant/issuer/"
      kubernetes_namespace = "nullplatform-workers"
    }
  }
  assert {
    condition     = azurerm_federated_identity_credential.worker[0].subject == "system:serviceaccount:nullplatform-workers:np-worker-endpoint-exposer"
    error_message = "subject: ${azurerm_federated_identity_credential.worker[0].subject}"
  }
  assert {
    condition     = azurerm_user_assigned_identity.worker[0].name == "id-np-worker-endpoint-exposer"
    error_message = "identity name: ${azurerm_user_assigned_identity.worker[0].name}"
  }
  assert {
    condition     = output.principal_id == "22222222-2222-2222-2222-222222222222" && azurerm_role_assignment.tfstate[0].principal_id == output.principal_id && azurerm_role_assignment.api_management.principal_id == output.principal_id
    error_message = "roles must go to the created identity"
  }
  assert {
    condition     = output.worker_service_account.scope == "namespace" && output.worker_service_account.azure_client_id == "11111111-1111-1111-1111-111111111111" && output.worker_service_account.packages == [var.package_slug]
    error_message = "worker_service_account output"
  }
}

run "custom_service_account_name" {
  command = plan
  variables {
    workload_identity = {
      resource_group_name  = "rg-id"
      location             = "eastus2"
      oidc_issuer_url      = "https://issuer/"
      kubernetes_namespace = "ns"
      service_account_name = "mi-sa"
    }
  }
  assert {
    condition     = azurerm_federated_identity_credential.worker[0].subject == "system:serviceaccount:ns:mi-sa" && azurerm_user_assigned_identity.worker[0].name == "id-mi-sa"
    error_message = "custom names not applied"
  }
}

run "principal_id_only" {
  command = apply
  variables {
    principal_id = "44444444-4444-4444-4444-444444444444"
  }
  assert {
    condition     = length(azurerm_user_assigned_identity.worker) == 0 && output.workload_identity == null && output.principal_id == "44444444-4444-4444-4444-444444444444"
    error_message = "principal_id mode must not create an identity"
  }
}

run "both_is_rejected" {
  command = plan
  variables {
    principal_id = "44444444-4444-4444-4444-444444444444"
    workload_identity = {
      resource_group_name  = "rg-id"
      location             = "eastus2"
      oidc_issuer_url      = "https://issuer/"
      kubernetes_namespace = "ns"
    }
  }
  expect_failures = [terraform_data.identity_choice]
}

run "none_is_rejected" {
  command         = plan
  expect_failures = [terraform_data.identity_choice]
}

run "custom_role_publishes_apis_on_the_instance_only" {
  command = plan
  variables {
    principal_id = "44444444-4444-4444-4444-444444444444"
  }
  assert {
    condition = (
      azurerm_role_definition.api_management.scope == "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-apim" &&
      azurerm_role_definition.api_management.name == "nullplatform-endpoint-exposer-apim-example" &&
      azurerm_role_assignment.api_management.scope == var.api_management_id
    )
    error_message = "the role is defined on the instance's resource group and assigned on the instance alone"
  }
  assert {
    condition = alltrue([
      for a in one(azurerm_role_definition.api_management.permissions).actions :
      a == "Microsoft.ApiManagement/service/read" || startswith(a, "Microsoft.ApiManagement/service/apis/") || startswith(a, "Microsoft.ApiManagement/service/backends/") || startswith(a, "Microsoft.ApiManagement/service/products/")
    ])
    error_message = "the custom role covers APIs, backends and products of the instance, nothing else"
  }
  assert {
    condition = alltrue([
      for a in one(azurerm_role_definition.api_management.permissions).actions :
      !contains(["Microsoft.ApiManagement/service/write", "Microsoft.ApiManagement/service/delete", "Microsoft.ApiManagement/service/products/write", "Microsoft.ApiManagement/service/products/delete", "Microsoft.ApiManagement/service/*", "Microsoft.ApiManagement/service/products/*"], a)
    ])
    error_message = "the custom role cannot change the instance nor its products"
  }
}

run "no_tfstate_role_without_a_container" {
  command = plan
  variables {
    principal_id         = "44444444-4444-4444-4444-444444444444"
    tfstate_container_id = null
  }
  assert {
    condition     = length(azurerm_role_assignment.tfstate) == 0
    error_message = "no tfstate assignment without tfstate_container_id"
  }
}
