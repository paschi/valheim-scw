output "valheim_server_ip_address" {
  value = scaleway_instance_server.valheim.public_ips[0].address
}
