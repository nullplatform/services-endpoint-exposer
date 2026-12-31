mock_provider "azurerm" {
  mock_data "azurerm_api_management" {
    defaults = {
      gateway_url = "https://apim-example.azure-api.net"
    }
  }
}

variables {
  subscription_id     = "00000000-0000-0000-0000-000000000000"
  resource_group_name = "rg-example"
  api_management_name = "apim-example"
  api_name            = "orders-5d1e7c2a"
  display_name        = "orders"
  path                = "orders/v1"
  service_id          = "5d1e7c2a-0000-0000-0000-000000000000"
}

run "the_service_is_an_api_with_a_subscription_and_no_product" {
  command = plan
  assert {
    condition     = azurerm_api_management_api.this.path == "orders/v1" && azurerm_api_management_api.this.subscription_required
    error_message = "the API takes the path and requires a subscription by default"
  }
  assert {
    condition     = length(azurerm_api_management_product_api.this) == 0
    error_message = "no product unless one is given"
  }
  assert {
    condition     = output.api_url == "https://apim-example.azure-api.net/orders/v1"
    error_message = "api_url: ${output.api_url}"
  }
}

run "a_product_and_a_gateway_url_are_taken" {
  command = plan
  variables {
    product_id            = "partners"
    gateway_url           = "https://api.example.com/"
    subscription_required = false
  }
  assert {
    condition     = one(azurerm_api_management_product_api.this[*].product_id) == "partners"
    error_message = "the API joins the product"
  }
  assert {
    condition     = output.api_url == "https://api.example.com/orders/v1" && !azurerm_api_management_api.this.subscription_required
    error_message = "api_url: ${output.api_url}"
  }
}

run "a_path_with_a_dot_segment_is_rejected" {
  command = plan
  variables {
    path = "orders/../admin"
  }
  expect_failures = [var.path]
}

run "an_invalid_api_name_is_rejected" {
  command = plan
  variables {
    api_name = "-orders"
  }
  expect_failures = [var.api_name]
}
