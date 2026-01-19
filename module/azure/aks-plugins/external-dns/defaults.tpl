%{ if has_workload_identity }
serviceAccount:
  create: true
  name: ${service_account_name}
  annotations:
    azure.workload.identity/client-id: ${workload_identity_client_id}
%{ for k, v in service_account_annotations ~}
    ${k}: ${v}
%{ endfor ~}
%{ endif ~}

%{ if has_workload_identity }
podLabels:
  azure.workload.identity/use: "true"
%{ for k, v in pod_labels ~}
  ${k}: ${v}
%{ endfor ~}
%{ endif ~}

%{ if has_azure_config }
extraVolumes:
%{ for volume in azure_config_volumes ~}
  - name: ${volume.name}
    configMap:
      name: ${volume.configMap.name}
%{ endfor ~}

extraVolumeMounts:
%{ for mount in azure_config_volume_mounts ~}
  - name: ${mount.name}
    mountPath: ${mount.mountPath}
    readOnly: ${mount.readOnly}
%{ endfor ~}

extraEnv:
%{ for env in azure_config_env ~}
  - name: ${env.name}
    value: ${env.value}
%{ endfor ~}
%{ endif ~}

