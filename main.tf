resource "scaleway_instance_security_group" "valheim" {
  name                    = "valheim-security-group"
  description             = "Security group for Valheim server"
  inbound_default_policy  = "drop"
  enable_default_security = "true"

  inbound_rule {
    action   = "accept"
    port     = 2456
    protocol = "UDP"
    ip_range = "0.0.0.0/0"
  }

  inbound_rule {
    action   = "accept"
    port     = 2457
    protocol = "UDP"
    ip_range = "0.0.0.0/0"
  }
}

resource "scaleway_instance_server" "valheim" {
  name              = "valheim-server"
  image             = "docker"
  type              = var.scaleway_server_type
  security_group_id = scaleway_instance_security_group.valheim.id
  enable_dynamic_ip = true
  user_data = {
    "cloud-init" = templatefile("${path.module}/cloud-init.yaml.tftpl", {
      game_image           = var.game_image
      server_name          = var.server_name
      world_name           = var.world_name
      server_password      = var.server_password
      adminlist_ids        = var.adminlist_ids
      server_args          = var.server_args
      backup_bucket        = var.backup_bucket
      backup_access_key    = var.backup_access_key
      backup_secret_key    = var.backup_secret_key
      backup_region        = var.backup_region
      backup_endpoint      = var.backup_endpoint
      backup_cron_schedule = var.backup_cron_schedule
      backup_keep_count    = var.backup_keep_count
    })
  }
}
