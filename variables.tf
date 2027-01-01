variable "scaleway_access_key" {
  type      = string
  sensitive = true
}

variable "scaleway_secret_key" {
  type      = string
  sensitive = true
}

variable "scaleway_project_id" {
  type      = string
  sensitive = true
}

variable "scaleway_region" {
  type    = string
  default = "nl-ams"
}

variable "scaleway_zone" {
  type    = string
  default = "nl-ams-1"
}

variable "scaleway_server_type" {
  type    = string
  default = "COMPUTE3-X4C-8G"
}

variable "game_image" {
  type    = string
  default = "ghcr.io/community-valheim-tools/valheim-server:latest"
}

variable "server_name" {
  type      = string
  sensitive = true
}

variable "world_name" {
  type      = string
  sensitive = true
}

variable "server_password" {
  type      = string
  sensitive = true
  default   = null
}

variable "adminlist_ids" {
  type      = string
  sensitive = true
  default   = null
}

variable "server_args" {
  type    = string
  default = "-preset normal"
}

variable "backup_bucket" {
  type      = string
  sensitive = true
}

variable "backup_access_key" {
  type      = string
  sensitive = true
}

variable "backup_secret_key" {
  type      = string
  sensitive = true
}

variable "backup_region" {
  type    = string
  default = "nl-ams"
}

variable "backup_endpoint" {
  type    = string
  default = "https://s3.nl-ams.scw.cloud"
}

variable "backup_cron_schedule" {
  type    = string
  default = "*/15 * * * *"
}

variable "backup_keep_count" {
  type    = number
  default = 30
}
