# mosquitto

Custom Helm chart to deploy mosquitto-eclipse

![Version: 0.3.0](https://img.shields.io/badge/Version-0.3.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: 2.1.4-alpine](https://img.shields.io/badge/AppVersion-2.1.4--alpine-informational?style=flat-square)

## mosquitto.conf

By default a `mosquitto.conf` gets generated based on the specifications at `configFile` and `mosquittoContainer.mqttPort` and `mosquittoContainer.httpAPIPort`.

## Persistence

Disabled by default. You have the option to let the Helm chart create a PersistentVolumeClaim, reference an existing PVC or use no persistence at all and configFileure an [emptyDir](https://kubernetes.io/docs/reference/storage/volume-types/#emptydir).

---

You can generate your own custom CA, server-crt and server-key:

```BASH
printf "[req]\ndistinguished_name=dn\nx509_extensions=v3_ca\nprompt=no\n[dn]\nCN=Root-CA\n[v3_ca]\nsubjectKeyIdentifier=hash\nauthorityKeyIdentifier=keyid:always,issuer\nbasicConstraints=critical,CA:TRUE\nkeyUsage=critical,digitalSignature,cRLSign,keyCertSign\n" > /tmp/ca.cnf && \
  openssl genrsa -out /certs/ca.key 4096 && \
  openssl req -x509 -new -nodes -key /certs/ca.key -sha256 -days 3650 \
    -out /certs/ca.crt -config /tmp/ca.cnf && \
  openssl genrsa -out /certs/tls.key 4096 && \
  openssl req -new -key /certs/tls.key -out /tmp/server.csr \
    -subj "//CN=192.168.178.33" && \
  printf "basicConstraints=CA:FALSE\nkeyUsage=critical,digitalSignature,keyEncipherment\nextendedKeyUsage=serverAuth\nsubjectAltName=IP:192.168.178.33,DNS:mosquitto.fritz.box,DNS:mosquitto.local,DNS:mosquitto-mqtt,DNS:mosquitto-mqtt.mosquitto.svc.cluster.local\n" > /tmp/server.ext && \
  openssl x509 -req -in /tmp/server.csr -CA /certs/ca.crt -CAkey /certs/ca.key \
    -CAcreateserial -out /certs/tls.crt -days 825 -sha256 \
    -extfile /tmp/server.ext && \
  rm -f /certs/ca.srl
```

---

## Values

### Pod specifications

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| affinity | object | `{}` | Affinity expand the types of constraints you can define |
| extraVolumes | list | `[]` | Additional Volumes |
| nodeSelector | object | `{}` | Kubernetes only schedules the Pod onto nodes that have each of the labels you specify |
| podAnnotations | object | `{}` | Additional Pod-annotations |
| podLabels | object | `{}` | Additional Pod-Labels |
| podSecurityContext | object | `{"fsGroup":1883,"runAsGroup":1883,"runAsNonRoot":true,"runAsUser":1883,"seccompProfile":{"type":"RuntimeDefault"}}` | Pod Security Context |
| replicaCount | int | `1` | Number of Pods |
| strategy | object | `{"type":"Recreate"}` | The strategy used to replace old Pods by new ones https://kubernetes.io/docs/concepts/workloads/controllers/deployment/#strategy |
| tolerations | list | `[]` | Tolerations allow the scheduler to schedule pods with matching taints |

### Authentication specifications

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| authentication.enabled | bool | `true` | Enable password-based authentication |
| authentication.secretKey | string | `"password-file"` | Item-Key to password-file at the Secret |
| authentication.secretName | string | `""` | Override the default Secret-Name |
| authentication.useExistingSecret | bool | `false` | Use an existing Secret that contains the password-file |

### 'mosquitto.conf' specifications

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| configFile.configMapKey | string | `"mosquitto.conf"` | Key to the ConfigMap-item |
| configFile.configMapName | string | `""` | Override the ConfigMap-name |
| configFile.dynamicValues.allowAnonymous | bool | `false` | Whether to allow anonymous access or not |
| configFile.dynamicValues.httpAPIProtocol | string | `"http_api"` | protocol |
| configFile.dynamicValues.httpDir | string | `"/usr/share/mosquitto/dashboard"` | http_dir |
| configFile.dynamicValues.logTimestamp | bool | `true` | log_timestamp |
| configFile.dynamicValues.logTimestampFormat | string | `"%Y-%m-%dT%H:%M:%S"` | log_timestamp_format |
| configFile.dynamicValues.logTypes | list | `["error","warning"]` | log_types |
| configFile.useExistingConfigMap | bool | `false` | Whether to use an existing ConfigMap instead. Disables `dynamicValues`-specs. |

### Data-Persistence specifications

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| dataPersistence.accessModes | list | `["ReadWriteOnce"]` | AccessModes of PVC. Ignored when persistence is disabled or when an existing PVC gets used. |
| dataPersistence.claimName | string | `""` | Override the default name for the PVC. Ignored when persistence is disabled. |
| dataPersistence.emptyDirMedium | string | `"Memory"` | Medium of the emptyDir. Ignored when persistence is enabled. |
| dataPersistence.emptyDirSizeLimit | string | `"100Mi"` | Size-limit of the emptyDir. Ignored when persistence is enabled. |
| dataPersistence.enabled | bool | `false` | Whether to enable persistence at all. EmptyDir gets used when disabled. |
| dataPersistence.extraSpecs | object | `{}` | Extra specifications for the PVC. Ignored when persistence is disabled or when an existing PVC gets used. |
| dataPersistence.storageClassName | object | `{}` | StorageClassName of PVC. Ignored when persistence is disabled or when an existing PVC gets used. |
| dataPersistence.storageRequest | string | `"1Gi"` | resources.requests.storage of PVC. Ignored when persistence is disabled or when an existing PVC gets used. |
| dataPersistence.useExistingPVC | bool | `false` | Whether to use an existing PVC instead. Ignored when persistence is disabled. |

### Extra-Containers specifications

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| extraContainers | list | `[]` | List of sidecar-Containers |

### Additional-Service specifications

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| extraServices | object | `{}` | Additional Services |

### HTTP-API-Service specifications

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| httpAPIService | object | `{"additionalSpecs":{},"serviceName":"mosquitto-http-api","servicePortName":"http-api-service-port","servicePortNumber":9883,"servicePortProtocol":"TCP","type":"ClusterIP"}` | Specifications for the exposed HTTP-API-Service. Requires `mosquittoContainer.httpAPIPort.enabled: true` |
| httpAPIService.additionalSpecs | object | `{}` | Additional specifications for the Service |
| httpAPIService.serviceName | string | `"mosquitto-http-api"` | Name of the HTTP-API-Service |
| httpAPIService.servicePortName | string | `"http-api-service-port"` | Name of the HTTP-API-Service HTTP-API-port |
| httpAPIService.servicePortNumber | int | `9883` | Port-number of the HTTP-API-Service HTTP-API-port |
| httpAPIService.servicePortProtocol | string | `"TCP"` | HTTP-API-Service HTTP-API-port protocol |
| httpAPIService.type | string | `"ClusterIP"` | Type of the MQTT-Service resource |

### Log-Persistence specifications

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| logPersistence.accessModes | list | `["ReadWriteOnce"]` | AccessModes of PVC. Ignored when persistence is disabled or when an existing PVC gets used. |
| logPersistence.claimName | string | `""` | Override the default name for the PVC. Ignored when persistence is disabled. |
| logPersistence.emptyDirMedium | string | `"Memory"` | Medium of the emptyDir. Ignored when persistence is enabled. |
| logPersistence.emptyDirSizeLimit | string | `"100Mi"` | Size-limit of the emptyDir. Ignored when persistence is enabled. |
| logPersistence.enabled | bool | `false` | Whether to enable persistence at all. EmptyDir gets used when disabled. |
| logPersistence.extraSpecs | object | `{}` | Extra specifications for the PVC. Ignored when persistence is disabled or when an existing PVC gets used. |
| logPersistence.storageClassName | object | `{}` | StorageClassName of PVC. Ignored when persistence is disabled or when an existing PVC gets used. |
| logPersistence.storageRequest | string | `"1Gi"` | resources.requests.storage of PVC. Ignored when persistence is disabled or when an existing PVC gets used. |
| logPersistence.useExistingPVC | bool | `false` | Whether to use an existing PVC instead. Ignored when persistence is disabled. |

### mosquitto-Container specifications

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| mosquittoContainer.extraArgs | list | `[]` | Additional arguments for the Container |
| mosquittoContainer.extraEnvs | list | `[]` | Additional environment variables for the Container |
| mosquittoContainer.extraPorts | object | `{}` | Expose additional Container-ports |
| mosquittoContainer.extraVolumeMounts | list | `[]` | Additional Volume-Mounts for Container |
| mosquittoContainer.image.pullPolicy | string | `"IfNotPresent"` | Container-Image pull-policy |
| mosquittoContainer.image.repository | string | `"eclipse-mosquitto"` | Container-Image-Repository |
| mosquittoContainer.image.tag | string | `""` | Container-Image-Tag (overrides `.Chart.AppVersion`) |
| mosquittoContainer.livenessProbe | object | `{}` | Liveness-Probe |
| mosquittoContainer.readinessProbe | object | `{}` | Readiness-Probe |
| mosquittoContainer.resources | object | `{}` | Container Resources |
| mosquittoContainer.securityContext | object | `{"allowPrivilegeEscalation":false,"capabilities":{"drop":["ALL"]},"readOnlyRootFilesystem":true,"runAsGroup":1883,"runAsUser":1883}` | Container Security Context |
| mosquittoContainer.startupProbe | object | `{}` | Startup-Probe |

### mosquitto-Container/ports/httpAPIPort specifications

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| mosquittoContainer.httpAPIPort | object | `{"containerPort":9883,"enabled":false,"name":"http-api"}` | HTTP-API-Port specifications |
| mosquittoContainer.httpAPIPort.containerPort | int | `9883` | Exposed port-number of the HTTP-API-Container port |
| mosquittoContainer.httpAPIPort.enabled | bool | `false` | Whether to expose the HTTP-API-Container port or not |
| mosquittoContainer.httpAPIPort.name | string | `"http-api"` | Name of the HTTP-API-Container port |

### mosquitto-Container/ports/mqttPort specifications

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| mosquittoContainer.mqttPort | object | `{"containerPort":1883,"name":"mqtt"}` | MQTT-Port specifications |
| mosquittoContainer.mqttPort.containerPort | int | `1883` | Exposed port-number of the MQTT-Container port |
| mosquittoContainer.mqttPort.name | string | `"mqtt"` | Name of the MQTT-Container port |

### MQTT-Service specifications

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| mqttService | object | `{"additionalSpecs":{},"serviceName":"mosquitto-mqtt","servicePortName":"mqtt-service-port","servicePortNumber":1883,"servicePortProtocol":"TCP","type":"ClusterIP"}` | Specification for the exposed MQTT-Service |
| mqttService.additionalSpecs | object | `{}` | Additional specifications for the Service |
| mqttService.serviceName | string | `"mosquitto-mqtt"` | Name of the MQTT-Service |
| mqttService.servicePortName | string | `"mqtt-service-port"` | Name of the MQTT-Service MQTT-port |
| mqttService.servicePortNumber | int | `1883` | Port-number of the MQTT-Service MQTT-port |
| mqttService.servicePortProtocol | string | `"TCP"` | MQTT-Service MQTT-port protocol |
| mqttService.type | string | `"ClusterIP"` | Type of the MQTT-Service resource |

### ServiceAccount specifications

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| serviceAccount | object | `{}` | ServiceAccount specs |

### TLS-specifications

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| tls.caFileSecretKey | string | `"ca.crt"` | cacrt |
| tls.certFileSecretKey | string | `"tls.crt"` | certfile |
| tls.enabled | bool | `false` | Enable TLS-termination at listeners |
| tls.keyFileSecretKey | string | `"tls.key"` | keyfile |
| tls.secretName | string | `""` | Override default name of Secret |
| tls.useExistingSecret | bool | `false` | Use an existing Secret |

----------------------------------------------
Autogenerated from chart metadata using [helm-docs v1.14.2](https://github.com/norwoodj/helm-docs/releases/v1.14.2)