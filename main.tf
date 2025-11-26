#########################
#        ENTRA ID       #
#########################
data "azuread_client_config" "current" {}

data "azuread_user" "r2ibm" {
  mail = var.user_mail
}

resource "azuread_group" "boundary_org_admins" {
  display_name     = "boundary-org-admins"
  owners           = [data.azuread_client_config.current.object_id]
  security_enabled = true
  members          = [data.azuread_user.r2ibm.object_id]
}

resource "azuread_group" "boundary_project_admins" {
  display_name     = "boundary-project-admins"
  owners           = [ data.azuread_client_config.current.object_id ]
  security_enabled = true
  members          = [ data.azuread_client_config.current.object_id ]
  # This is an example. The owner is also part of the lz-admins group. 
  # Note however, that this user is not part of boundary-admins
}

resource "azuread_application" "boundary" {
  display_name    = "Boundary-OIDC"
  identifier_uris = ["api://${data.azuread_client_config.current.tenant_id}/boundary-oidc"]
  logo_image      = filebase64("${path.module}/hcp_boundary_logo.png")
  owners          = [data.azuread_client_config.current.object_id]

  web {
    homepage_url  = var.boundary_addr
    logout_url    = "${var.boundary_addr}:3000"
    redirect_uris = ["${var.boundary_addr}/v1/auth-methods/oidc:authenticate:callback"]
  }

  group_membership_claims = ["SecurityGroup"]
}

resource "azuread_application_password" "client_secret" {
  application_id = azuread_application.boundary.id
}

locals {
  issuer = "https://login.microsoftonline.com/${data.azuread_client_config.current.tenant_id}/v2.0"
}

#########################
#        BOUNDARY       #
#########################
# Required: issuer, client_id, client_secret
# Create: auth method (active-public)

# Organization (pre existing)
data "boundary_scope" "org" {
  name     = var.boundary_org_name
  scope_id = "global"
}

resource "boundary_auth_method_oidc" "azuread_oidc" {
  name                 = "am-azuread-oidc"
  description          = "OIDC Auth Method with Azure Entra ID"
  api_url_prefix       = var.boundary_addr
  client_id            = azuread_application.boundary.client_id
  client_secret        = azuread_application_password.client_secret.value
  issuer               = local.issuer               # created above
  scope_id             = data.boundary_scope.org.id # use the org above if needed: data.boundary_scope.org.id
  signing_algorithms   = ["RS256"]
  type                 = "oidc"
  state                = "active-public"
  is_primary_for_scope = true
}

resource "boundary_managed_group" "entra_org_admins" {
  name           = "entra-org-admins"
  description    = "Admins from Entra security group boundary-org-admins"
  auth_method_id = boundary_auth_method_oidc.azuread_oidc.id

  filter = "\"${azuread_group.boundary_org_admins.object_id}\" in \"/token/groups\""
}

resource "boundary_role" "org_admin" {
  name            = "Org Admin"
  description     = "Provides admin grants within all scopes. Same as Administration in Global."
  scope_id        = data.boundary_scope.org.id
  grant_scope_ids = ["this", "children"]
  grant_strings   = ["ids=*;type=*;actions=*"]
  principal_ids   = [boundary_managed_group.entra_org_admins.id]
}

# No need for "per user" settings. Everything will be set up with managed groups