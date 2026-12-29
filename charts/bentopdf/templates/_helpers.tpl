{{- define "bentopdf.labels" -}}
app.kubernetes.io/name: bentopdf
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}
