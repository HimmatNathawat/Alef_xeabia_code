# Strimzi Kafka Operator AKS Plugin Module

This module provides Strimzi Kafka Operator functionality for Azure Kubernetes Service (AKS) clusters. It installs and configures the Strimzi Cluster Operator using Helm charts, which enables you to deploy and manage Apache Kafka clusters on Kubernetes.

## Features

- **Strimzi Cluster Operator Installation**: Installs Strimzi using Helm charts from the official repository
- **Namespace Management**: Configurable namespace for operator deployment
- **Watch Namespaces**: Configure which namespaces the operator should watch
- **Custom Values**: Support for custom Helm values files
- **Upgrade Safety**: Atomic upgrades with rollback support
- **Resource Management**: Configurable resource limits and deployment options

## Usage

### Basic Usage

```hcl
module "strimzi_kafka_operator" {
  source = "../../../../module/azure/aks-plugins/strimzi-kafka-operator"

  # AKS Configuration
  aks_cluster_dependency = module.aks_cluster

  # Strimzi Configuration
  strimzi_helm_release_name = "strimzi-kafka-operator"
  strimzi_namespace         = "strimzi-operator"
  create_namespace          = true
  # strimzi_chart_version defaults to "0.49.1" if not specified
}
```

### Advanced Usage

```hcl
module "strimzi_kafka_operator" {
  source = "../../../../module/azure/aks-plugins/strimzi-kafka-operator"

  # AKS Configuration
  aks_cluster_dependency = module.aks_cluster

  # Strimzi Configuration
  strimzi_helm_release_name = "strimzi-kafka-operator"
  strimzi_namespace         = "strimzi-operator"
  create_namespace          = true
  strimzi_chart_version     = "0.49.1"  # Override default version if needed

  # Watch specific namespaces (optional - if not set, watches all)
  watch_namespaces = ["kafka", "kafka-prod"]

  # Custom values file (optional)
  strimzi_helm_values_file = "${path.module}/plugins/strimzi-values.yaml"

  # Deployment Configuration
  atomic          = true
  wait            = true
  helm_timeout    = 600
  cleanup_on_fail = true
  force_update    = false
  recreate_pods   = false
  replace         = false

  depends_on = [module.aks_cluster]
}
```

## Variables

| Name | Type | Default | Description |
|------|------|---------|-------------|
| `aks_cluster_dependency` | `any` | - | Cluster dependency for module ordering |
| `strimzi_helm_release_name` | `string` | `"strimzi-kafka-operator"` | Name of the Helm release |
| `strimzi_namespace` | `string` | `"strimzi-operator"` | Kubernetes namespace for operator |
| `create_namespace` | `bool` | `true` | Create namespace if it doesn't exist |
| `strimzi_chart_version` | `string` | `"0.49.1"` | Helm chart version |
| `strimzi_chart_repository` | `string` | `"https://strimzi.io/charts/"` | Helm chart repository URL |
| `strimzi_chart_name` | `string` | `"strimzi-kafka-operator"` | Chart name |
| `strimzi_helm_values_file` | `string` | `""` | Path to custom values file |
| `watch_namespaces` | `list(string)` | `null` | Namespaces to watch (null = all) |
| `atomic` | `bool` | `true` | Atomic installation with rollback |
| `wait` | `bool` | `true` | Wait for resources to be ready |
| `helm_timeout` | `number` | `600` | Timeout in seconds |
| `cleanup_on_fail` | `bool` | `true` | Cleanup on failure |
| `force_update` | `bool` | `false` | Force update through delete/recreate |
| `recreate_pods` | `bool` | `false` | Restart pods during upgrade |
| `replace` | `bool` | `false` | Re-use name even if already used |

## Outputs

| Name | Description |
|------|-------------|
| `strimzi_helm_release_name` | Name of the Helm release |
| `strimzi_namespace` | Namespace where operator is installed |
| `strimzi_chart_version` | Version of the Helm chart |
| `strimzi_chart_repository` | Helm chart repository URL |

## After Installation

Once the Strimzi Cluster Operator is installed, you can deploy Kafka clusters using Strimzi custom resources. Example:

```yaml
apiVersion: kafka.strimzi.io/v1beta2
kind: Kafka
metadata:
  name: my-kafka-cluster
  namespace: kafka
spec:
  kafka:
    replicas: 3
    listeners:
      - name: plain
        port: 9092
        type: internal
        tls: false
      - name: tls
        port: 9093
        type: internal
        tls: true
    storage:
      type: persistent-claim
      size: 100Gi
      deleteClaim: false
  zookeeper:
    replicas: 3
    storage:
      type: persistent-claim
      size: 100Gi
      deleteClaim: false
  entityOperator:
    topicOperator: {}
    userOperator: {}
```

## References

- [Strimzi Documentation](https://strimzi.io/docs/)
- [Strimzi Helm Chart Deployment](https://strimzi.io/docs/operators/latest/deploying#deploying-cluster-operator-helm-chart-str)
- [Strimzi Helm Repository](https://strimzi.io/charts/)

