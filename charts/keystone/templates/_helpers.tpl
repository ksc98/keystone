{{- define "keystone.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "keystone.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else if contains (include "keystone.name" .) .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name (include "keystone.name" .) | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}

{{- define "keystone.selectorLabels" -}}
app.kubernetes.io/name: {{ include "keystone.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{- define "keystone.labels" -}}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" }}
{{ include "keystone.selectorLabels" . }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}

{{- define "keystone.image" -}}
{{- if .Values.image.digest -}}
{{- printf "%s@%s" .Values.image.repository .Values.image.digest -}}
{{- else -}}
{{- printf "%s:%s" .Values.image.repository (default .Chart.AppVersion .Values.image.tag) -}}
{{- end -}}
{{- end -}}

{{- define "keystone.networkName" -}}
{{- default (include "keystone.fullname" .) .Values.lan.multus.networkName -}}
{{- end -}}

{{- define "keystone.advertiseIp" -}}
{{- if .Values.advertiseIp -}}
{{- .Values.advertiseIp -}}
{{- else if .Values.lan.multus.enabled -}}
{{- .Values.lan.multus.ip -}}
{{- else if .Values.lan.service.enabled -}}
{{- .Values.lan.service.loadBalancerIP -}}
{{- end -}}
{{- end -}}

{{- define "keystone.validate" -}}
{{- if not .Values.controller.host -}}
{{- fail "controller.host is required: the UniFi Protect console address" -}}
{{- end -}}
{{- if and .Values.lan.multus.enabled (not .Values.lan.multus.ip) -}}
{{- fail "lan.multus.ip is required when lan.multus.enabled is true" -}}
{{- end -}}
{{- if and .Values.lan.multus.enabled .Values.lan.service.enabled -}}
{{- fail "enable only one of lan.multus and lan.service" -}}
{{- end -}}
{{- if not (include "keystone.advertiseIp" .) -}}
{{- fail "set advertiseIp (or lan.multus.ip / lan.service.loadBalancerIP) so Protect is not given a pod IP" -}}
{{- end -}}
{{- end -}}
