# The tunnel itself: a named endpoint at Cloudflare
resource "cloudflare_zero_trust_tunnel_cloudflared" "vps" {
  account_id = data.cloudflare_zone.main.account.id
  name       = "vps"
  config_src = "cloudflare"
}

# What cloudflared does with traffic that arrives
resource "cloudflare_zero_trust_tunnel_cloudflared_config" "vps" {
  account_id = data.cloudflare_zone.main.account.id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.vps.id

  config = {
    ingress = [
      {
        hostname = "*.maliarslan.dev"
        service  = "http://traefik.traefik.svc.cluster.local:80"
      },
      {
        service = "http_status:404"
      }
    ]
  }
}

# Sends every first-level subdomain to the tunnel
resource "cloudflare_dns_record" "wildcard" {
  zone_id = var.zone_id
  name    = "*.maliarslan.dev"
  type    = "CNAME"
  content = "${cloudflare_zero_trust_tunnel_cloudflared.vps.id}.cfargotunnel.com"
  proxied = true
  ttl     = 1
}

# Token cloudflared uses to connect
data "cloudflare_zero_trust_tunnel_cloudflared_token" "vps" {
  account_id = data.cloudflare_zone.main.account.id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.vps.id
}

output "tunnel_token" {
  value     = data.cloudflare_zero_trust_tunnel_cloudflared_token.vps.token
  sensitive = true
}