datadog:
  site: datadoghq.eu
  logs:
    enabled: true
    containerCollectAll: true
    containerCollectUsingFiles: true
  apm:
    portEnabled: true
    socketPath: /var/run/datadog/apm.socket
    hostSocketPath: /var/run/datadog/
  agents:
    tolerations:
      - key: ToBeDeletedByClusterAutoscaler
        effect: NoSchedule
        operator: Exists
  processAgent:
    enabled: true
    processCollection: false
  kubeStateMetricsEnabled: false
  dogstatsd:
    port: 8125
    useHostPort: true
    nonLocalTraffic: true
  containerInclude: image:registry-prod.* image:docker-registry.* image:alefdevopsacrprd.azurecr.io/* name:nginx-ingress-controller
  containerExclude: kube_namespace:.*
fullnameOverride: "datadog"
tolerations:
  - key: ToBeDeletedByClusterAutoscaler
    effect: NoSchedule
    operator: Exists

