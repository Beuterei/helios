{{- define "jellyfin.labels" -}}
app.kubernetes.io/name: jellyfin
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}
