mock_provider "azurerm" {}

variables {
  subscription_id     = "00000000-0000-0000-0000-000000000000"
  resource_group_name = "rg-example"
  api_management_name = "apim-example"
  api_name            = "orders-5d1e7c2a"
  service_id          = "5d1e7c2a-0000-0000-0000-000000000000"
  link_id             = "9b2c6fbb-0000-0000-0000-000000000000"
  backends = {
    "orders-5d1e7c2a-9b2c6fbb-101" = "https://orders.internal.example.com"
    "orders-5d1e7c2a-9b2c6fbb-102" = "https://orders-v2.internal.example.com"
  }
  operations = [
    { id = "9b2c6fbb-get-orders-0a1b2c3d", method = "GET", path = "/orders", backend = "orders-5d1e7c2a-9b2c6fbb-101" },
    { id = "9b2c6fbb-post-orders-1a1b2c3d", method = "post", path = "/orders", backend = "orders-5d1e7c2a-9b2c6fbb-101" },
    { id = "9b2c6fbb-get-orders-id-2a1b2c3d", method = "GET", path = "/v2/orders/{id}/items/{item_id}", backend = "orders-5d1e7c2a-9b2c6fbb-102" },
    { id = "9b2c6fbb-get-files-3a1b2c3d", method = "GET", path = "/files/*", backend = "orders-5d1e7c2a-9b2c6fbb-102" },
  ]
}

run "one_operation_per_method_and_one_backend_per_scope" {
  command = plan
  assert {
    condition     = length(azurerm_api_management_api_operation.this) == 4 && length(azurerm_api_management_backend.this) == 2
    error_message = "operations: ${join(", ", keys(azurerm_api_management_api_operation.this))}"
  }
  assert {
    condition     = azurerm_api_management_api_operation.this["9b2c6fbb-post-orders-1a1b2c3d"].method == "POST"
    error_message = "methods are sent in upper case"
  }
  assert {
    condition     = [for p in azurerm_api_management_api_operation.this["9b2c6fbb-get-orders-id-2a1b2c3d"].template_parameter : p.name] == ["id", "item_id"]
    error_message = "every {parameter} of the URL template is declared"
  }
  assert {
    condition     = length(azurerm_api_management_api_operation.this["9b2c6fbb-get-files-3a1b2c3d"].template_parameter) == 0
    error_message = "a wildcard declares no parameter"
  }
  assert {
    condition     = alltrue([for b in azurerm_api_management_backend.this : b.tls[0].validate_certificate_chain && b.tls[0].validate_certificate_name])
    error_message = "backend certificates are validated by default"
  }
}

run "each_operation_forwards_to_the_backend_of_its_scope" {
  command = plan
  assert {
    condition     = strcontains(azurerm_api_management_api_operation_policy.this["9b2c6fbb-get-orders-0a1b2c3d"].xml_content, "backend-id=\"orders-5d1e7c2a-9b2c6fbb-101\"")
    error_message = "the first scope's operations go to its backend"
  }
  assert {
    condition     = strcontains(azurerm_api_management_api_operation_policy.this["9b2c6fbb-get-files-3a1b2c3d"].xml_content, "backend-id=\"orders-5d1e7c2a-9b2c6fbb-102\"")
    error_message = "the second scope's operations go to its backend"
  }
}

run "an_operation_of_an_unknown_backend_is_rejected" {
  command = plan
  variables {
    operations = [
      { id = "9b2c6fbb-get-a-0a1b2c3d", method = "GET", path = "/a", backend = "other" },
    ]
  }
  expect_failures = [azurerm_api_management_api_operation.this]
}

run "duplicate_operation_ids_are_rejected" {
  command = plan
  variables {
    operations = [
      { id = "9b2c6fbb-get-a", method = "GET", path = "/a/b", backend = "orders-5d1e7c2a-9b2c6fbb-101" },
      { id = "9b2c6fbb-get-a", method = "GET", path = "/a-b", backend = "orders-5d1e7c2a-9b2c6fbb-101" },
    ]
  }
  expect_failures = [var.operations]
}

run "a_backend_url_with_a_path_is_rejected" {
  command = plan
  variables {
    backends = {
      "orders-5d1e7c2a-9b2c6fbb-101" = "https://orders.internal.example.com/admin"
      "orders-5d1e7c2a-9b2c6fbb-102" = "https://orders-v2.internal.example.com"
    }
  }
  expect_failures = [var.backends]
}

run "a_link_without_operations_is_rejected" {
  command = plan
  variables {
    operations = []
  }
  expect_failures = [var.operations]
}
