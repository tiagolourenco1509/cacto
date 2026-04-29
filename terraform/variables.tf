variable "project_id" {
  description = "GCP project ID"
  type        = string
  default     = "cacto-492617"
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "southamerica-east1"
}

variable "instance_name" {
  description = "Nome da instância Cloud SQL"
  type        = string
  default     = "airbyte-test-pg"
}

variable "app_src_password" {
  description = "Senha do usuário app_src"
  type        = string
  sensitive   = true
}

variable "app_dst_password" {
  description = "Senha do usuário app_dst"
  type        = string
  sensitive   = true
}
