resource "tls_private_key" "trustanchor_key" {
  count       = var.install_linkerd ? 1 : 0
  algorithm   = "ECDSA"
  ecdsa_curve = "P256"
}

resource "tls_private_key" "issuer_key" {
  count       = var.install_linkerd ? 1 : 0
  algorithm   = "ECDSA"
  ecdsa_curve = "P256"
}

resource "tls_self_signed_cert" "trustanchor_cert" {
  count           = var.install_linkerd ? 1 : 0
  private_key_pem = tls_private_key.trustanchor_key[0].private_key_pem

  subject {
    common_name = var.trust_anchor_common_name
  }

  validity_period_hours = var.trust_anchor_validity_hours
  is_ca_certificate     = true

  allowed_uses = [
    "crl_signing",
    "cert_signing",
    "server_auth",
    "client_auth"
  ]
}

resource "tls_cert_request" "issuer_req" {
  count = var.install_linkerd ? 1 : 0

  subject {
    common_name = "identity.linkerd.cluster.local"
  }

  private_key_pem = tls_private_key.issuer_key[0].private_key_pem
}

resource "tls_locally_signed_cert" "issuer_cert" {
  count = var.install_linkerd ? 1 : 0

  cert_request_pem = tls_cert_request.issuer_req[0].cert_request_pem

  ca_private_key_pem    = tls_private_key.trustanchor_key[0].private_key_pem
  ca_cert_pem           = tls_self_signed_cert.trustanchor_cert[0].cert_pem
  validity_period_hours = var.issuer_validity_hours
  is_ca_certificate     = true

  allowed_uses = [
    "crl_signing",
    "cert_signing",
    "server_auth",
    "client_auth"
  ]
}

