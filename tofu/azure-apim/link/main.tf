# One link: the paths of one application in the API of the service it is linked to. The
# instance and the API are prerequisites, only read here. The link owns one operation per
# method of each route, and one backend per scope those routes forward to.
data "azurerm_api_management" "this" {
  name                = var.api_management_name
  resource_group_name = var.resource_group_name
}

data "azurerm_api_management_api" "this" {
  name                = var.api_name
  api_management_name = data.azurerm_api_management.this.name
  resource_group_name = data.azurerm_api_management.this.resource_group_name
  revision            = "1"
}

locals {
  operations = { for o in var.operations : o.id => o }
}

resource "azurerm_api_management_backend" "this" {
  for_each = var.backends

  name                = each.key
  resource_group_name = data.azurerm_api_management.this.resource_group_name
  api_management_name = data.azurerm_api_management.this.name
  protocol            = "http"
  url                 = each.value
  description         = "Managed by nullplatform (service ${var.service_id}, link ${var.link_id})"

  tls {
    validate_certificate_chain = var.backend_validate_certificate
    validate_certificate_name  = var.backend_validate_certificate
  }
}

resource "azurerm_api_management_api_operation" "this" {
  for_each = local.operations

  operation_id        = each.key
  api_name            = data.azurerm_api_management_api.this.name
  resource_group_name = data.azurerm_api_management.this.resource_group_name
  api_management_name = data.azurerm_api_management.this.name
  display_name        = "${upper(each.value.method)} ${each.value.path}"
  description         = "Managed by nullplatform (link ${var.link_id})"
  method              = upper(each.value.method)
  url_template        = each.value.path

  # The gateway rejects a URL template whose {parameters} are not declared.
  dynamic "template_parameter" {
    for_each = distinct(flatten(regexall("\\{([A-Za-z0-9_-]+)\\}", each.value.path)))

    content {
      name     = template_parameter.value
      required = true
      type     = "string"
    }
  }

  lifecycle {
    precondition {
      condition     = contains(keys(var.backends), each.value.backend)
      error_message = "Operation ${each.key} forwards to backend ${each.value.backend}, which is not one of var.backends."
    }
  }
}

# Each operation goes to the backend of its route's scope. The Host header is left alone:
# the gateway sends the backend's host name, which is what routes the request inside the
# cluster. The gateway removes the API's path before forwarding.
resource "azurerm_api_management_api_operation_policy" "this" {
  for_each = local.operations

  operation_id        = azurerm_api_management_api_operation.this[each.key].operation_id
  api_name            = data.azurerm_api_management_api.this.name
  resource_group_name = data.azurerm_api_management.this.resource_group_name
  api_management_name = data.azurerm_api_management.this.name

  xml_content = <<-XML
    <policies>
      <inbound>
        <base />
        <set-backend-service backend-id="${azurerm_api_management_backend.this[each.value.backend].name}" />
      </inbound>
      <backend>
        <base />
      </backend>
      <outbound>
        <base />
      </outbound>
      <on-error>
        <base />
      </on-error>
    </policies>
  XML
}
