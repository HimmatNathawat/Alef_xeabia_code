output "namespace" {
  description = "Namespace where Linkerd control plane is installed"
  value       = var.install_linkerd ? var.namespace : null
}

output "trust_anchor_certificate_pem" {
  description = "PEM-encoded trust anchor certificate"
  value       = var.install_linkerd ? tls_self_signed_cert.trustanchor_cert[0].cert_pem : null
  sensitive   = true
}

output "issuer_certificate_pem" {
  description = "PEM-encoded issuer certificate"
  value       = var.install_linkerd ? tls_locally_signed_cert.issuer_cert[0].cert_pem : null
  sensitive   = true
}

output "issuer_private_key_pem" {
  description = "PEM-encoded issuer private key"
  value       = var.install_linkerd ? tls_private_key.issuer_key[0].private_key_pem : null
  sensitive   = true
}

output "issuer_certificate_expiry" {
  description = "Expiry timestamp for the Linkerd issuer certificate"
  value       = var.install_linkerd ? tls_locally_signed_cert.issuer_cert[0].validity_end_time : null
}

