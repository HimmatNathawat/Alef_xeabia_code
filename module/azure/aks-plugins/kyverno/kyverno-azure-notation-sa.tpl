apiVersion: v1
kind: ServiceAccount
metadata:
  name: ${azure_notation_service_account_name}
  namespace: ${azure_notation_namespace}
  annotations:
    azure.workload.identity/client-id: ${azure_client_id}
  labels:
    azure.workload.identity/use: "${azure_workload_identity_use}"
    app.kubernetes.io/name: ${azure_notation_service_account_name}
    app.kubernetes.io/instance: ${azure_notation_service_account_name}
    app.kubernetes.io/managed-by: terraform
