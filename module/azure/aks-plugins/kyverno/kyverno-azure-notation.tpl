---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: ${azure_notation_cluster_role_name}
rules:
- apiGroups:
  - notation.nirmata.io
  resources:
  - trustpolicies
  verbs:
  - create
  - delete
  - get
  - list
  - patch
  - update
  - watch
- apiGroups:
  - notation.nirmata.io
  resources:
  - trustpolicies/finalizers
  verbs:
  - update
- apiGroups:
  - notation.nirmata.io
  resources:
  - truststores
  verbs:
  - create
  - delete
  - get
  - list
  - patch
  - update
  - watch
- apiGroups:
  - notation.nirmata.io
  resources:
  - truststores/finalizers
  verbs:
  - update
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: ${azure_notation_cluster_role_binding_name}
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: ${azure_notation_cluster_role_name}
subjects:
- kind: ServiceAccount
  name: ${azure_notation_service_account_name}
  namespace: ${azure_notation_namespace}
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: ${azure_notation_token_review_cluster_role_binding_name}
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: system:auth-delegator
subjects:
- kind: ServiceAccount
  name: ${azure_notation_service_account_name}
  namespace: ${azure_notation_namespace}
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: ${azure_notation_role_name}
  namespace: ${azure_notation_namespace}
rules:
- apiGroups:
  - ""
  resources:
  - "secrets"
  - "configmaps"
  verbs:
  - get
  - list
  - watch
  - create
  - update
  - delete
- apiGroups:
  - coordination.k8s.io
  resources:
  - leases
  verbs:
  - get
  - list
  - watch
  - create
  - update
  - delete
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: ${azure_notation_role_binding_name}
  namespace: ${azure_notation_namespace}
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: ${azure_notation_role_name}
subjects:
- kind: ServiceAccount
  name: ${azure_notation_service_account_name}
  namespace: ${azure_notation_namespace}
---
apiVersion: apps/v1
kind: Deployment
metadata:
  labels:
    app: ${azure_notation_deployment_name}
  name: ${azure_notation_deployment_name}
  namespace: ${azure_notation_namespace}
spec:
  progressDeadlineSeconds: ${azure_notation_progress_deadline_seconds}
  replicas: ${azure_notation_replicas}
  revisionHistoryLimit: ${azure_notation_revision_history_limit}
  selector:
    matchLabels:
      app: ${azure_notation_deployment_name}
  strategy:
    rollingUpdate:
      maxSurge: ${azure_notation_rolling_update_max_surge}
      maxUnavailable: ${azure_notation_rolling_update_max_unavailable}
    type: RollingUpdate
  template:
    metadata:
      labels:
        app: ${azure_notation_deployment_name}
      annotations:
        container.apparmor.security.beta.kubernetes.io/${azure_notation_deployment_name}: runtime/default
    spec:
      terminationGracePeriodSeconds: ${azure_notation_termination_grace_period_seconds}
      securityContext:
        runAsNonRoot: ${azure_notation_security_context_run_as_non_root}
      containers:
      - image: ${azure_notation_image}
        imagePullPolicy: ${azure_notation_image_pull_policy}
        name: ${azure_notation_deployment_name}
        args:
        # NOTATION DEBUGGING
        - --debug

        # CACHING
        - --cacheEnabled
        - --cacheMaxSize=${azure_notation_cache_max_size}
        - --cacheTTLDurationSeconds=${azure_notation_cache_ttl_duration_seconds}

        # USE IF IRSA IS NOT CONFIGURED
        # - --imagePullSecrets=regcred
        resources:
          limits:
            memory: ${azure_notation_memory_limit}
          requests:
            memory: ${azure_notation_memory_request}
            cpu: ${azure_notation_cpu_request}
        livenessProbe:
          httpGet:
            path: /health
            port: ${azure_notation_health_port}
            scheme: HTTPS
          initialDelaySeconds: ${azure_notation_liveness_probe_initial_delay_seconds}
          periodSeconds: ${azure_notation_liveness_probe_period_seconds}
          timeoutSeconds: ${azure_notation_liveness_probe_timeout_seconds}
          successThreshold: ${azure_notation_liveness_probe_success_threshold}
          failureThreshold: ${azure_notation_liveness_probe_failure_threshold}
        readinessProbe:
          httpGet:
            path: /health
            port: ${azure_notation_health_port}
            scheme: HTTPS
          initialDelaySeconds: ${azure_notation_readiness_probe_initial_delay_seconds}
          periodSeconds: ${azure_notation_readiness_probe_period_seconds}
          timeoutSeconds: ${azure_notation_readiness_probe_timeout_seconds}
          successThreshold: ${azure_notation_readiness_probe_success_threshold}
          failureThreshold: ${azure_notation_readiness_probe_failure_threshold}
        securityContext:
          runAsUser: ${azure_notation_security_context_run_as_user}
          runAsGroup: ${azure_notation_security_context_run_as_group}
          allowPrivilegeEscalation: ${azure_notation_security_context_allow_privilege_escalation}
          readOnlyRootFilesystem: ${azure_notation_security_context_read_only_root_filesystem}
          seccompProfile:
            type: RuntimeDefault
          capabilities:
            drop:
              - ALL
        env:
        - name: NOTATION_DIR
          value: ${azure_notation_dir}
        - name: POD_NAMESPACE
          valueFrom:
            fieldRef:
              fieldPath: metadata.namespace  
        - name: SERVICE_NAME
          value: ${azure_notation_service_name}
        - name: DEPLOYMENT_NAME
          value: ${azure_notation_deployment_name}
        - name: POD_NAME
          valueFrom:
            fieldRef:
              fieldPath: metadata.name
        - name: AWS_REGION
          value: ${azure_notation_aws_region}
        - name: DEFAULT_TRUST_POLICY
          value: ${azure_notation_default_trust_policy}
        volumeMounts:
          - name: notation
            mountPath: ${azure_notation_mount_path}
      volumes:
        - name: notation
          emptyDir: {}
      serviceAccountName: ${azure_notation_service_account_name}
---
apiVersion: v1
kind: Service
metadata:
  labels:
    app: ${azure_notation_service_name}
  name: ${azure_notation_service_name}
  namespace: ${azure_notation_namespace}
spec:
  ports:
  - port: ${azure_notation_service_port}
    name: https
    protocol: TCP
    targetPort: ${azure_notation_service_target_port}
  selector:
    app: ${azure_notation_deployment_name}
---
apiVersion: v1
kind: ConfigMap
metadata:
  name: ${azure_notation_configmap_name}
  namespace: ${azure_notation_namespace}
data:
  debug: "${azure_notation_configmap_debug}"
