{{/*
Expand the name of the chart.
*/}}
{{- define "mosquitto.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "mosquitto.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "mosquitto.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "mosquitto.labels" -}}
helm.sh/chart: {{ include "mosquitto.chart" . }}
{{ include "mosquitto.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "mosquitto.selectorLabels" -}}
app.kubernetes.io/name: {{ include "mosquitto.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "mosquitto.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "mosquitto.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Compile all warnings into a single message, and call fail.
See e.g.: https://github.com/bitnami/charts/blob/d9f6e8974fc9c8cbc64146e1632f70476529e720/bitnami/airflow/templates/_helpers.tpl#L434
*/}}
{{- define "mosquitto.validateValues" -}}
{{- $messages := list -}}
{{- $messages := without $messages "" -}}
{{- $message := join "\n" $messages -}}
{{- if $message -}}
{{- printf "\nVALUES VALIDATION:\n%s" $message | fail -}}
{{- end }}
{{- end }}

{{/*
Create the mosquitto-Container-Image-URL
*/}}
{{- define "mosquitto.containerImage" -}}
{{- $mosquittoContainer := .Values.mosquittoContainer -}}
{{- $containerImage := .Values.mosquittoContainer.image -}}
{{- $imageTag := default .Chart.AppVersion $containerImage.tag -}}
{{- printf "%s:%s" $containerImage.repository $imageTag }}
{{- end }}

{{/*
Create boolean whether the HTTP-API is enabled or not.
*/}}
{{- define "mosquitto.httpAPIEnabled" -}}
{{- $mosquittoContainer := .Values.mosquittoContainer -}}
{{- $mosquittoContainerHttpAPIPort := $mosquittoContainer.httpAPIPort -}}
{{- if $mosquittoContainerHttpAPIPort.enabled -}}
true
{{- end }}
{{- end }}

{{/*
Create boolean whether to create a ConfigMap-resource or not.
*/}}
{{- define "mosquitto.createConfigMap" -}}
{{- $mosquittoConfig := .Values.configFile -}}
{{- if not $mosquittoConfig.useExistingConfigMap -}}
true
{{- end }}
{{- end }}

{{/*
Create ConfigMap-Name
*/}}
{{- define "mosquitto.configMapName" -}}
{{- $mosquittoConfig := .Values.configFile -}}
{{- default (include "mosquitto.fullname" .) $mosquittoConfig.configMapName -}}
{{- end }}

{{/*
Create boolean whether to create a PVC-resource or not.
*/}}
{{- define "mosquitto.createPVC" -}}
{{- $dataPersistence := .Values.dataPersistence -}}
{{- $logPersistence := .Values.logPersistence -}}
{{- if or (and $dataPersistence.enabled (not $dataPersistence.useExistingPVC)) (and $logPersistence.enabled (not $logPersistence.useExistingPVC) ) -}}
true
{{- end }}
{{- end }}

{{/*
Create boolean whether TLS for MQTT is enabled or not.

> Only allow when Helm chart's ConfigMap gets used
*/}}
{{- define "mosquitto.tlsEnabled" -}}
{{- if (include "mosquitto.createConfigMap" .) }}
{{- $configFile := .Values.configFile.dynamicValues -}}
{{- if and $configFile.tls $configFile.tls.enabled -}}
true
{{- end }}
{{- end }}
{{- end }}

{{/*
Create Data-PVC-Name
*/}}
{{- define "mosquitto.dataPVCName" -}}
{{- $dataPersistence := .Values.dataPersistence -}}
{{- default (printf "data-%s" (include "mosquitto.fullname" .)) $dataPersistence.claimName -}}
{{- end }}

{{/*
Create Log-PVC-Name
*/}}
{{- define "mosquitto.logPVCName" -}}
{{- $logPersistence := .Values.logPersistence -}}
{{- default (printf "log-%s" (include "mosquitto.fullname" .)) $logPersistence.claimName -}}
{{- end }}

{{/*
Create boolean whether to create a auth-Secret-resource or not
*/}}
{{- define "mosquitto.createAuthSecret" -}}
{{- $authentication := .Values.authentication -}}
{{- if and $authentication.enabled (not $authentication.useExistingSecret) -}}
true
{{- end }}
{{- end }}

{{/*
Create name of Secret for authentication
*/}}
{{- define "mosquitto.authSecretName" -}}
{{- $authentication := .Values.authentication -}}
{{- default (printf "%s-auth" (include "mosquitto.fullname" .)) $authentication.secretName -}}
{{- end }}

{{/*
Create boolean whether to create a tls-Secret-resource or not
*/}}
{{- define "mosquitto.createTlsSecret" -}}
{{- $tls := .Values.tls -}}
{{- if and $tls.enabled (not $tls.useExistingSecret) -}}
true
{{- end }}
{{- end }}

{{/*
Create boolean whether to create any Secret-resource or not
*/}}
{{- define "mosquitto.createSecret" -}}
{{- if or (include "mosquitto.createTlsSecret" .) (include "mosquitto.createAuthSecret" .) -}}
true
{{- end }}
{{- end }}

{{/*
Create name of Secret for tls-certificate and key-file
*/}}
{{- define "mosquitto.tlsSecretName" -}}
{{- $tls := .Values.tls -}}
{{- default (printf "%s-tls" (include "mosquitto.fullname" .)) $tls.secretName -}}
{{- end }}