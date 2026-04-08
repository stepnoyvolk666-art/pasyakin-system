{{/*
Expand the name of the chart.
*/}}
{{- define "pasyakin-system.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "pasyakin-system.fullname" -}}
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
Selector labels
*/}}
{{- define "pasyakin-system.selectorLabels" -}}
app.kubernetes.io/name: {{ include "pasyakin-system.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "pasyakin-system.labels" -}}
helm.sh/chart: {{ include "pasyakin-system.chart" . }}
{{ include "pasyakin-system.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "pasyakin-system.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Environment variables helper
*/}}
{{- define "pasyakin-system.envVars" -}}
- name: DATABASE_URL
  value: "postgresql://pasyakin:{{ .Values.secrets.databasePassword }}@postgres:5432/pasyakin_system_production"
- name: REDIS_URL
  value: "redis://:{{ .Values.redis.auth.password }}@redis:6379/0"
- name: SECRET_KEY_BASE
  valueFrom:
    secretKeyRef:
      name: {{ include "pasyakin-system.fullname" . }}-secrets
      key: SECRET_KEY_BASE
- name: RAILS_MASTER_KEY
  valueFrom:
    secretKeyRef:
      name: {{ include "pasyakin-system.fullname" . }}-secrets
      key: RAILS_MASTER_KEY
{{- if .Values.env }}
{{- range $key, $value := .Values.env }}
- name: {{ $key }}
  value: {{ $value | quote }}
{{- end }}
{{- end }}
{{- if or .Values.secrets.minioAccessKeyId .Values.minio.enabled }}
- name: MINIO_ACCESS_KEY_ID
  valueFrom:
    secretKeyRef:
      name: {{ include "pasyakin-system.fullname" . }}-secrets
      key: MINIO_ACCESS_KEY_ID
{{- end }}
{{- if or .Values.secrets.minioSecretAccessKey .Values.minio.enabled }}
- name: MINIO_SECRET_ACCESS_KEY
  valueFrom:
    secretKeyRef:
      name: {{ include "pasyakin-system.fullname" . }}-secrets
      key: MINIO_SECRET_ACCESS_KEY
{{- end }}
{{- if or .Values.secrets.minioEndpoint .Values.minio.enabled }}
- name: MINIO_ENDPOINT
  valueFrom:
    secretKeyRef:
      name: {{ include "pasyakin-system.fullname" . }}-secrets
      key: MINIO_ENDPOINT
{{- end }}
{{- end }}
