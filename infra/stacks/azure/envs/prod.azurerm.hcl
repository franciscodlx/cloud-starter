# Valores producidos por infra/bootstrap/azure (outputs backend_*).
resource_group_name  = "<STATE_RESOURCE_GROUP>"
storage_account_name = "<STATE_STORAGE_ACCOUNT>"
container_name       = "tfstate"
key                  = "cloud-starter/prod.tfstate"
use_oidc             = true
use_azuread_auth     = true
