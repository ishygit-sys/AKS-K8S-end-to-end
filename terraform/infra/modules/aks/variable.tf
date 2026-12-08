variable "resource_group_infra_location" {
  type = string
}



variable "resource_group_infra_name" {
  type = string

}

variable "private_subnet_id" {
  type = string
}


variable "nat_gateway_id" {
  type = string

}


variable "acr_id" {
  type        = string
  description = "The resource ID of the Azure Container Registry"
}


variable "key_vault_id" {
  type        = string
  description = "The resource ID of the Azure Key Vault storing Cloudflare secrets"
}
