{{- define "democicd.fullname" -}}
{{- printf "%s-%s" .Chart.Name .Release.Name -}}
{{- end -}}

{{- define "democicd.selectorLabels" -}}
app.kubernetes.io/name: {{ .Chart.Name | quote }}
app.kubernetes.io/instance: {{ .Release.Name | quote }}
{{- end -}}

{{- define "democicd.labels" -}}
{{ include "democicd.selectorLabels" . }}
app.kubernetes.io/managed-by: {{ .Release.Service | quote }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | quote }}
{{- end -}}
