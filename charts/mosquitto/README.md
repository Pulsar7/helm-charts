# mosquitto

Custom Helm chart to deploy mosquitto-eclipse

![Version: 0.2.0](https://img.shields.io/badge/Version-0.2.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: 2.1.4-alpine](https://img.shields.io/badge/AppVersion-2.1.4--alpine-informational?style=flat-square)

## mosquitto.conf

By default a `mosquitto.conf` gets generated based on the specifications at `config` and `mosquittoContainer.mqttPort` and `mosquittoContainer.httpAPIPort`.

## Persistence

Disabled by default. You have the option to let the Helm chart create a PersistentVolumeClaim, reference an existing PVC or use no persistence at all and configure an [emptyDir](https://kubernetes.io/docs/reference/storage/volume-types/#emptydir).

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
| replicaCount | int | `1` | Number of Pods @schema type: integer; nullable |
| strategy | object | `{"type":"Recreate"}` | The strategy used to replace old Pods by new ones https://kubernetes.io/docs/concepts/workloads/controllers/deployment/#strategy |
| tolerations | list | `[]` | Tolerations allow the scheduler to schedule pods with matching taints |

### 'mosquitto.conf' specifications

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| config.configMapKey | string | `"mosquitto.conf"` | Key to the ConfigMap-item |
| config.configMapName | string | `""` | Override the ConfigMap-name |
| config.dynamicValues.allowAnonymous | bool | `true` | Whether to allow anonymous access or not. |
| config.dynamicValues.httpAPIProtocol | string | `"http_api"` | protocol |
| config.useExistingConfigMap | bool | `false` | Whether to use an existing ConfigMap instead. Disables `dynamicValues`-specs. |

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
| httpAPIService | object | `{"additionalSpecs":{},"serviceName":"mosquitto-http-api","servicePortName":"http-api-service-port","servicePortNumber":80,"servicePortProtocol":"TCP","type":"ClusterIP"}` | Specifications for the exposed HTTP-API-Service. Requires `mosquittoContainer.httpAPIPort.enabled: true` |
| httpAPIService.additionalSpecs | object | `{}` | Additional specifications for the Service |
| httpAPIService.serviceName | string | `"mosquitto-http-api"` | Name of the HTTP-API-Service |
| httpAPIService.servicePortName | string | `"http-api-service-port"` | Name of the HTTP-API-Service HTTP-API-port |
| httpAPIService.servicePortNumber | int | `80` | Port-number of the HTTP-API-Service HTTP-API-port @schema type: integer |
| httpAPIService.servicePortProtocol | string | `"TCP"` | HTTP-API-Service HTTP-API-port protocol |
| httpAPIService.type | string | `"ClusterIP"` | Type of the MQTT-Service resource |

### mosquitto-Container specifications

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| mosquittoContainer.extraEnvs | list | `[]` | Additional environment variables for the Container |
| mosquittoContainer.extraPorts | object | `{}` | Expose additional Container-ports |
| mosquittoContainer.extraVolumeMounts | list | `[]` | Additional Volume-Mounts for Container |
| mosquittoContainer.image.pullPolicy | string | `"IfNotPresent"` | Container-Image pull-policy |
| mosquittoContainer.image.repository | string | `"eclipse-mosquitto"` | Container-Image-Repository |
| mosquittoContainer.image.tag | string | `""` | Container-Image-Tag (overrides `.Chart.AppVersion`) |
| mosquittoContainer.livenessProbe | object | `{}` | Liveness-Probe |
| mosquittoContainer.readinessProbe | object | `{}` | Readiness-Probe |
| mosquittoContainer.resources | object | `{}` | Container Resources |
| mosquittoContainer.securityContext | object | `{"allowPrivilegeEscalation":false,"capabilities":{"drop":["ALL"]},"readOnlyRootFilesystem":true}` | Container Security Context |
| mosquittoContainer.startupProbe | object | `{}` | Startup-Probe |

### mosquitto-Container/ports/httpAPIPort specifications

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| mosquittoContainer.httpAPIPort | object | `{"containerPort":80,"enabled":true,"name":"http-api"}` | HTTP-API-Port specifications |
| mosquittoContainer.httpAPIPort.containerPort | int | `80` | Exposed port-number of the HTTP-API-Container port @schema type: integer |
| mosquittoContainer.httpAPIPort.enabled | bool | `true` | Whether to expose the HTTP-API-Container port or not |
| mosquittoContainer.httpAPIPort.name | string | `"http-api"` | Name of the HTTP-API-Container port |

### mosquitto-Container/ports/mqttPort specifications

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| mosquittoContainer.mqttPort | object | `{"containerPort":1883,"name":"mqtt"}` | MQTT-Port specifications |
| mosquittoContainer.mqttPort.containerPort | int | `1883` | Exposed port-number of the MQTT-Container port @schema type: integer |
| mosquittoContainer.mqttPort.name | string | `"mqtt"` | Name of the MQTT-Container port |

### MQTT-Service specifications

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| mqttService | object | `{"additionalSpecs":{},"serviceName":"mosquitto-mqtt","servicePortName":"mqtt-service-port","servicePortNumber":1883,"servicePortProtocol":"TCP","type":"ClusterIP"}` | Specification for the exposed MQTT-Service |
| mqttService.additionalSpecs | object | `{}` | Additional specifications for the Service |
| mqttService.serviceName | string | `"mosquitto-mqtt"` | Name of the MQTT-Service |
| mqttService.servicePortName | string | `"mqtt-service-port"` | Name of the MQTT-Service MQTT-port |
| mqttService.servicePortNumber | int | `1883` | Port-number of the MQTT-Service MQTT-port @schema type: integer |
| mqttService.servicePortProtocol | string | `"TCP"` | MQTT-Service MQTT-port protocol |
| mqttService.type | string | `"ClusterIP"` | Type of the MQTT-Service resource |

### Persistence specifications

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| persistence.claimName | string | `""` | Override the default name for the PVC. Ignored when persistence is disabled. |
| persistence.emptyDirMedium | string | `"Memory"` | Medium of the emptyDir. Ignored when persistence is enabled. |
| persistence.emptyDirSizeLimit | string | `"100Mi"` | Size-limit of the emptyDir. Ignored when persistence is enabled. |
| persistence.enabled | bool | `false` | Whether to enable persistence at all. EmptyDir gets used when disabled. |
| persistence.useExistingPVC | bool | `false` | Whether to use an existing PVC instead. Ignored when persistence is disabled. |

### ServiceAccount specifications

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| serviceAccount | object | `{}` | ServiceAccount specs |

### Other Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| config.dynamicValues.httpDir | string | `"/usr/share/mosquitto/dashboard"` |  |

----------------------------------------------
Autogenerated from chart metadata using [helm-docs v1.14.2](https://github.com/norwoodj/helm-docs/releases/v1.14.2)