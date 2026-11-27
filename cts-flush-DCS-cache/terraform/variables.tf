# prefix will be prepended to all resource names
variable "prefix" {
  type    = string
  description = "set in variables.tfvars"
}

# Resource tag:
variable "tag_app_group" {
  type    = string
  description = "set in variables.tfvars"
}

variable "DCS_HOST" {
  type    = string
  description = "set in variables.auto.tfvars"
}

variable "DCS_PORT" {
  type    = string
  description = "set in variables.auto.tfvars"
}

variable "DCS_PASSWORD" {
  type    = string
  description = "set in variables.auto.tfvars"
}

variable "TEST_USER_NAME" {
  type    = string
  description = "set in variables.auto.tfvars"
}

variable "TEST_USER_ID" {
  type    = string
  description = "set in variables.auto.tfvars"
}

variable "VPC_ID" {
  type    = string
  description = "set in variables.auto.tfvars"
}

variable "NETWORK_ID" {
  type    = string
  description = "set in variables.auto.tfvars"
}

variable "DCS_NAMESPACE" {
  type    = string
  description = "set in variables.auto.tfvars"
}

variable "PYTHON_RUNTIME" {
  type    = string
  default = "Python3.10"  
}