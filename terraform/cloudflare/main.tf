data "cloudflare_zone" "main" {
  zone_id = var.zone_id
}

output "zone_status" {
  value = data.cloudflare_zone.main.status
}
