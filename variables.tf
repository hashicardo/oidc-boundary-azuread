variable "boundary_addr" {
  description = "Public URL of the Boundary Controller."
  type        = string
}

variable "boundary_org_name" {
  description = "Name of the Boundary organization to create OIDC auth method in."
  type        = string
}

variable "boundary_username" {
  description = "Username for Boundary admin authentication."
  type        = string
}

variable "boundary_password" {
  description = "Password for Boundary admin authentication."
  type        = string
}

variable "user_mail" {
  description = "Email of the user to be assigned to login to Boundary"
  type        = string
}