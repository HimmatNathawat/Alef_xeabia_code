apiVersion: notation.nirmata.io/v1alpha1
kind: TrustStore
metadata:
  name: ${trust_store_name}
spec:
  caBundle: |-
    ${trust_store_ca_bundle}
  trustStoreName: ${trust_store_name}
  type: ${trust_store_type}
