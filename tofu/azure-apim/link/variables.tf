variable "subscription_id" {
  description = "Azure subscription of the API Management instance"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group of the API Management instance"
  type        = string
}

variable "api_management_name" {
  description = "Name of the existing API Management instance"
  type        = string
}

variable "api_name" {
  description = "Identifier of the service's API, which the operations are added to"
  type        = string
}

variable "service_id" {
  description = "nullplatform service id, written in the descriptions"
  type        = string
}

variable "link_id" {
  description = "nullplatform link id, written in the descriptions"
  type        = string
}

variable "backends" {
  description = "The backends of this link, one per scope its routes forward to: identifier => URL without trailing slash (https://<domain of the scope>). The scripts derive each identifier from the API, the link and the scope"
  type        = map(string)

  validation {
    condition     = alltrue([for name, url in var.backends : can(regex("^[a-z0-9]([a-z0-9-]{0,78}[a-z0-9])?$", name))])
    error_message = "Each backend identifier must be 1 to 80 lowercase letters, digits and dashes."
  }

  validation {
    condition     = alltrue([for name, url in var.backends : can(regex("^https?://[^/\\s]+$", url))])
    error_message = "Each backend URL must be http or https and a host, without path or trailing slash."
  }
}

variable "backend_validate_certificate" {
  description = "Whether the gateway validates the certificate chain and name of the backends"
  type        = bool
  default     = true
}

variable "operations" {
  description = "The operations of this link, one per method of each route. The scripts derive each id from the link, the method and the path"
  type = list(object({
    id      = string
    method  = string
    path    = string
    backend = string
  }))

  validation {
    condition     = alltrue([for o in var.operations : can(regex("^[a-z0-9]([a-z0-9-]{0,78}[a-z0-9])?$", o.id))])
    error_message = "Each operation id must be 1 to 80 lowercase letters, digits and dashes."
  }

  validation {
    condition     = length(distinct([for o in var.operations : o.id])) == length(var.operations)
    error_message = "Operation ids must be unique."
  }

  validation {
    condition     = alltrue([for o in var.operations : startswith(o.path, "/")])
    error_message = "Each operation path must start with /."
  }

  validation {
    condition     = length(var.operations) > 0
    error_message = "A link needs at least one operation."
  }
}
