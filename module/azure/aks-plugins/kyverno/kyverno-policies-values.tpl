# Kyverno Policies Values for Azure AKS
# This template provides custom policies for Azure AKS environment

podSecurityStandard: ${pod_security_standard}

customPolicies:
  # Policy 1: Allowed Base Images
  - apiVersion: kyverno.io/v1
    kind: ClusterPolicy
    metadata:
      annotations:
        kyverno.io/kubernetes-version: "${kubernetes_version}"
        kyverno.io/kyverno-version: ${kyverno_version}
        pod-policies.kyverno.io/autogen-controllers: none
        policies.kyverno.io/category: Supply Chain Security
        policies.kyverno.io/description: 'Building images which specify a base as their
          origin is a good start to improving supply chain security. This policy ensures
          that a container''s base image, found in an OCI annotation, is in a cluster-wide
          allow list maintained in a ConfigMap.'
        policies.kyverno.io/minversion: 3.0.0
        policies.kyverno.io/severity: ${base_images_policy_severity}
        policies.kyverno.io/subject: Pod
        policies.kyverno.io/title: Allowed Base Images
      name: allowed-base-images
    spec:
      admission: ${base_images_policy_admission}
      background: ${base_images_policy_background}
      rules:
      - context:
        - configMap:
            name: ${base_images_configmap_name}
            namespace: ${base_images_configmap_namespace}
          name: baseimages
        match:
          any:
          - resources:
              kinds:
              - Pod
              namespaceSelector:
                matchExpressions:
                - key: kubernetes.io/metadata.name
                  operator: NotIn
                  values: ${excluded_namespaces}
        name: allowed-base-images
        preconditions:
          all:
          - key: '{{ "{{" }} request.operation || ''BACKGROUND'' {{ "}}" }}'
            operator: NotEquals
            value: DELETE
        skipBackgroundRequests: ${base_images_skip_background_requests}
        validate:
          foreach:
          - context:
            - imageRegistry:
                reference: '{{ "{{" }} element.image {{ "}}" }}'
              name: imageData
            - name: basename
              variable:
                default: ""
                jmesPath: imageData.configData.config.Labels."org.opencontainers.image.base.name"
            deny:
              conditions:
                all:
                - key: '{{ "{{" }} basename {{ "}}" }}'
                  operator: AnyNotIn
                  value: '{{ "{{" }} baseimages.data.allowedbaseimages | parse_json(@) {{ "}}" }}'
            list: request.object.spec.[ephemeralContainers, initContainers, containers][]
          message: '${base_images_policy_message}'
      validationFailureAction: "${validationFailureAction}"
      webhookTimeoutSeconds: ${base_images_webhook_timeout_seconds}

  # Policy 2: Check Images with Azure Notation (Optional - only if enable_notation_azure is true)
  - apiVersion: kyverno.io/v1
    kind: ClusterPolicy
    metadata:
      name: check-images-azure-notation
      annotations:
        policies.kyverno.io/title: Verify Images with Azure Notation
        policies.kyverno.io/category: Supply Chain Security
        policies.kyverno.io/severity: ${azure_notation_policy_severity}
        policies.kyverno.io/subject: Pod
        policies.kyverno.io/description: >-
          This policy verifies container images using Azure Notation service
          to ensure images are signed and trusted.
    spec:
      admission: ${azure_notation_policy_admission}
      background: ${azure_notation_policy_background}
      rules:
      - context:
        - apiCall:
            jmesPath: base64_decode(data."tls.crt")
            method: GET
            urlPath: /api/v1/namespaces/${azure_notation_namespace}/secrets/svc.${azure_notation_namespace}.svc.tls-pair
          name: tlscerts
        - apiCall:
            data:
            - key: images
              value: '{{ "{{" }} images {{ "}}" }}'
            - key: imageReferences
              value:
              - "${acr_endpoint}"
            - key: trustPolicy
              value: ${azure_notation_trust_policy}
            method: POST
            service:
              caBundle: '{{ "{{" }} tlscerts {{ "}}" }}'
              url: https://svc.${azure_notation_namespace}/checkimages
          name: result
        exclude:
          any:
          - resources:
              namespaces: ${azure_notation_excluded_namespaces}
        match:
          any:
          - resources:
              kinds:
              - Pod
              operations:
              - CREATE
              - UPDATE
        name: verify-azure-signed-images
        skipBackgroundRequests: ${azure_notation_skip_background_requests}
        validate:
          deny:
            conditions:
              all:
              - key: '{{ "{{" }} result.verified {{ "}}" }}'
                operator: Equals
                value: false
          message: '${azure_notation_policy_message}'
      validationFailureAction: "${validationFailureAction}"
      webhookTimeoutSeconds: ${azure_notation_webhook_timeout_seconds}

  # Policy 3: Resource Limits
  - apiVersion: kyverno.io/v1
    kind: ClusterPolicy
    metadata:
      name: require-resource-limits
      annotations:
        policies.kyverno.io/title: Require Resource Limits
        policies.kyverno.io/category: Best Practices
        policies.kyverno.io/severity: ${resource_limits_policy_severity}
        policies.kyverno.io/subject: Pod
        policies.kyverno.io/description: >-
          This policy ensures that all containers have resource limits defined.
    spec:
      admission: ${resource_limits_policy_admission}
      background: ${resource_limits_policy_background}
      rules:
      - name: require-resource-limits
        match:
          any:
          - resources:
              kinds:
              - Pod
              namespaceSelector:
                matchExpressions:
                - key: kubernetes.io/metadata.name
                  operator: NotIn
                  values: ${excluded_namespaces}
        validate:
          foreach:
          - list: request.object.spec.[ephemeralContainers, initContainers, containers][]
            deny:
              conditions:
                any:
                - key: '{{ "{{" }} element.resources.limits.cpu {{ "}}" }}'
                  operator: AnyNotIn
                  value: [null, ""]
                - key: '{{ "{{" }} element.resources.limits.memory {{ "}}" }}'
                  operator: AnyNotIn
                  value: [null, ""]
        validationFailureAction: "${validationFailureAction}"
        webhookTimeoutSeconds: ${resource_limits_webhook_timeout_seconds}

  # Policy 4: Security Context
  - apiVersion: kyverno.io/v1
    kind: ClusterPolicy
    metadata:
      name: require-security-context
      annotations:
        policies.kyverno.io/title: Require Security Context
        policies.kyverno.io/category: Security
        policies.kyverno.io/severity: ${security_context_policy_severity}
        policies.kyverno.io/subject: Pod
        policies.kyverno.io/description: >-
          This policy ensures that all containers have proper security context defined.
    spec:
      admission: ${security_context_policy_admission}
      background: ${security_context_policy_background}
      rules:
      - name: require-security-context
        match:
          any:
          - resources:
              kinds:
              - Pod
              namespaceSelector:
                matchExpressions:
                - key: kubernetes.io/metadata.name
                  operator: NotIn
                  values: ${excluded_namespaces}
        validate:
          foreach:
          - list: request.object.spec.[ephemeralContainers, initContainers, containers][]
            deny:
              conditions:
                any:
                - key: '{{ "{{" }} element.securityContext.runAsNonRoot {{ "}}" }}'
                  operator: AnyNotIn
                  value: [true]
                - key: '{{ "{{" }} element.securityContext.allowPrivilegeEscalation {{ "}}" }}'
                  operator: AnyNotIn
                  value: [false]
        validationFailureAction: "${validationFailureAction}"
        webhookTimeoutSeconds: ${security_context_webhook_timeout_seconds}

  # Policy 5: Image Pull Policy
  - apiVersion: kyverno.io/v1
    kind: ClusterPolicy
    metadata:
      name: require-image-pull-policy
      annotations:
        policies.kyverno.io/title: Require Image Pull Policy
        policies.kyverno.io/category: Best Practices
        policies.kyverno.io/severity: ${image_pull_policy_severity}
        policies.kyverno.io/subject: Pod
        policies.kyverno.io/description: >-
          This policy ensures that all containers have image pull policy defined.
    spec:
      admission: ${image_pull_policy_admission}
      background: ${image_pull_policy_background}
      rules:
      - name: require-image-pull-policy
        match:
          any:
          - resources:
              kinds:
              - Pod
              namespaceSelector:
                matchExpressions:
                - key: kubernetes.io/metadata.name
                  operator: NotIn
                  values: ${excluded_namespaces}
        validate:
          foreach:
          - list: request.object.spec.[ephemeralContainers, initContainers, containers][]
            deny:
              conditions:
                any:
                - key: '{{ "{{" }} element.imagePullPolicy {{ "}}" }}'
                  operator: AnyNotIn
                  value: [null, ""]
        validationFailureAction: "${validationFailureAction}"
        webhookTimeoutSeconds: ${image_pull_webhook_timeout_seconds}
