{{/* vim: set filetype=mustache: */}}
{{/*
Expand the name of the chart.
*/}}
{{- define "forgejo-runner.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "forgejo-runner.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- if contains $name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "forgejo-runner.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Get version from .Values.image.tag or Chart.AppVersion.
*/}}
{{- define "forgejo-runner.version" -}}
{{- regexReplaceAll "@.+" (.Values.image.tag | default .Chart.AppVersion | toString) "" -}}
{{- end -}}

{{/*
Create runner image name and tag.
*/}}
{{- define "forgejo-runner.image" -}}
{{- $fullOverride := .Values.image.fullOverride | default "" -}}
{{- $registry := .Values.global.imageRegistry | default .Values.image.registry -}}
{{- $repository := .Values.image.repository -}}
{{- $separator := ":" -}}
{{- $tag := .Values.image.tag | default .Chart.AppVersion | toString -}}
{{- $digest := "" -}}
{{- if .Values.image.digest }}
    {{- $digest = (printf "@%s" (.Values.image.digest | toString)) -}}
{{- end -}}
{{- if $fullOverride }}
    {{- printf "%s" $fullOverride -}}
{{- else if $registry }}
    {{- printf "%s/%s%s%s%s" $registry $repository $separator $tag $digest -}}
{{- else -}}
    {{- printf "%s%s%s%s" $repository $separator $tag $digest -}}
{{- end -}}
{{- end -}}

{{/*
Create dind image name and tag.
*/}}
{{- define "forgejo-runner.dind.image" -}}
{{- $fullOverride := .Values.dind.fullOverride | default "" -}}
{{- $registry := .Values.global.imageRegistry | default .Values.dind.registry -}}
{{- $repository := .Values.dind.repository -}}
{{- $separator := ":" -}}
{{- $tag := .Values.dind.tag | toString -}}
{{- $digest := "" -}}
{{- if .Values.dind.digest }}
    {{- $digest = (printf "@%s" (.Values.dind.digest | toString)) -}}
{{- end -}}
{{- if $fullOverride }}
    {{- printf "%s" $fullOverride -}}
{{- else if $registry }}
    {{- printf "%s/%s%s%s%s" $registry $repository $separator $tag $digest -}}
{{- else -}}
    {{- printf "%s%s%s%s" $repository $separator $tag $digest -}}
{{- end -}}
{{- end -}}

{{/*
Common labels.
*/}}
{{- define "forgejo-runner.labels" -}}
helm.sh/chart: {{ include "forgejo-runner.chart" . }}
application.giteaapp: forgejo-runner
{{ include "forgejo-runner.selectorLabels" . }}
app.kubernetes.io/version: {{ include "forgejo-runner.version" . | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}

{{/*
Selector labels.
*/}}
{{- define "forgejo-runner.selectorLabels" -}}
app.kubernetes.io/name: {{ include "forgejo-runner.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{/*
Create the name of the service account to use.
*/}}
{{- define "forgejo-runner.serviceAccountName" -}}
{{- if .Values.serviceAccount.create -}}
    {{ default (include "forgejo-runner.fullname" .) .Values.serviceAccount.name }}
{{- else -}}
    {{ default "default" .Values.serviceAccount.name }}
{{- end -}}
{{- end -}}

{{/*
Determine the secret name containing the runner token.
*/}}
{{- define "forgejo-runner.secretName" -}}
{{- if .Values.forgejo.existingSecret -}}
    {{ .Values.forgejo.existingSecret }}
{{- else -}}
    {{ include "forgejo-runner.fullname" . }}-token
{{- end -}}
{{- end -}}

{{/*
Storage class helper.
*/}}
{{- define "forgejo-runner.storageClass" -}}
{{- $storageClass := .Values.persistence.storageClass | default .Values.global.storageClass -}}
{{- if $storageClass }}
storageClassName: {{ $storageClass | quote }}
{{- end -}}
{{- end -}}

{{/*
Image pull secrets helper.
*/}}
{{- define "forgejo-runner.imagePullSecrets" -}}
{{- $pullSecrets := .Values.imagePullSecrets | default list -}}
{{- range .Values.global.imagePullSecrets -}}
    {{- $pullSecrets = append $pullSecrets (dict "name" .) -}}
{{- end -}}
{{- if (not (empty $pullSecrets)) }}
imagePullSecrets:
{{- toYaml $pullSecrets | nindent 0 }}
{{- end }}
{{- end -}}

{{/*
Runner name helper.
*/}}
{{- define "forgejo-runner.runnerName" -}}
{{- if .Values.runner.name -}}
    {{ .Values.runner.name }}
{{- else -}}
    {{ include "forgejo-runner.fullname" . }}
{{- end -}}
{{- end -}}
