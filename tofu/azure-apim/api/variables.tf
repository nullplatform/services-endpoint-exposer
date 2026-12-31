variable "subscription_id" {
  description = "Azure subscription of the API Management instance"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group of the API Management instance"
  type        = string
}

variable "api_management_name" {
  description = "Name of the existing API Management instance the API is published in"
  type        = string
}

variable "api_name" {
  description = "Identifier of the API in the instance"
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9]([a-zA-Z0-9-]{0,78}[a-zA-Z0-9])?$", var.api_name))
    error_message = "api_name must be 1 to 80 letters, digits and dashes, starting and ending with a letter or digit."
  }
}

variable "display_name" {
  description = "Name of the API as the instance shows it"
  type        = string
}

variable "path" {
  description = "Public path of the API in the gateway (its URL suffix), without leading or trailing slash"
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9]([A-Za-z0-9._/-]*[A-Za-z0-9])?$", var.path)) && !strcontains(var.path, "//") && !strcontains("/${var.path}/", "/./") && !strcontains("/${var.path}/", "/../")
    error_message = "path must be a relative path of letters, digits, '.', '_', '-' and single '/', without leading or trailing slash, and no '.' or '..' segment."
  }
}

variable "product_id" {
  description = "Identifier of an existing product the API is added to. Empty adds it to none"
  type        = string
  default     = ""
}

variable "subscription_required" {
  description = "Whether calling the API takes a subscription key"
  type        = bool
  default     = true
}

variable "gateway_url" {
  description = "Public base URL of the gateway. Empty uses the instance's own gateway URL"
  type        = string
  default     = ""
}

variable "service_id" {
  description = "nullplatform service id, written in the description of the API"
  type        = string
}
