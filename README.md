# HCP Boundary OIDC Authentication with Azure Entra ID

This Terraform configuration sets up OIDC authentication for HashiCorp Boundary using Azure Entra ID (formerly Azure AD), enabling Single Sign-On (SSO) for your Boundary organization.

## Overview

This project automates the configuration of:
- **Azure Entra ID**: Creates an application registration with OIDC configuration
- **Security Groups**: Sets up Entra ID groups for Boundary role management
- **Boundary Auth Method**: Configures OIDC authentication in your Boundary organization
- **Managed Groups & Roles**: Links Entra ID groups to Boundary roles with appropriate permissions

## Prerequisites

- Terraform >= 1.0
- Azure CLI installed and authenticated (`az login --allow-no-subscriptions`)
- HCP Boundary cluster with admin credentials
- Azure Entra ID tenant with appropriate permissions to create applications and groups

## Quick Start

1. **Clone the repository**
   ```bash
   git clone https://github.com/hashicardo/oidc-boundary-azuread.git
   cd oidc-boundary-azuread
   ```

2. **Configure variables**
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars with your values
   ```

3. **Authenticate with Azure**
   ```bash
   az login --allow-no-subscriptions
   ```

4. **Deploy**
   ```bash
   terraform init
   terraform plan
   terraform apply
   ```

## Configuration Variables

| Variable | Description |
|----------|-------------|
| `boundary_addr` | Public URL of your HCP Boundary cluster |
| `boundary_org_name` | Name of the Boundary organization |
| `boundary_username` | Boundary admin username |
| `boundary_password` | Boundary admin password |
| `user_mail` | Email of the user to add to the org-admins group |

## What Gets Created

### Azure Resources
- **Boundary-OIDC Application**: OIDC app registration with web redirect configuration
- **boundary-org-admins**: Security group for organization administrators
- **boundary-project-admins**: Security group for project administrators

### Boundary Resources
- **OIDC Auth Method**: Active authentication method configured with Azure Entra ID
- **Managed Groups**: Groups synced from Entra ID security groups
- **Org Admin Role**: Role with full administrative permissions assigned to the org-admins group

## Architecture

The solution creates a bi-directional integration where:
1. Azure Entra ID acts as the identity provider (IdP)
2. Boundary validates user authentication via OIDC
3. Group membership in Entra ID determines Boundary role assignments
4. Users authenticate through Azure AD and are automatically granted appropriate Boundary permissions
