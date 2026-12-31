terraform {
  required_version = ">= 1.6"
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
      # 4.81: azurerm_federated_identity_credential.user_assigned_identity_id
      # (parent_id is deprecated in 4.x and gone in 5.x). Validated on 4.81 and 5.16.
      version = ">= 4.81"
    }
  }
}
