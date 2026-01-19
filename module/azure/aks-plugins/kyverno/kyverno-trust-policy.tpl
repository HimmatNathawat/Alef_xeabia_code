apiVersion: notation.nirmata.io/v1alpha1
kind: TrustPolicy
metadata:
  name: ${trust_policy_name}
spec:
  trustPolicies:
    - name: ${azure_signer_trust_policy_name}
    registryScopes: ${trust_policy_registry_scopes}
      signatureVerification:
        level: ${trust_policy_signature_verification_level}
      trustStores:
        - signingAuthority: ${azure_signer_trust_store_name}
    trustedIdentities: ${trusted_identities}
  trustPolicyName: ${trust_policy_name}
  version: "${trust_policy_version}"
