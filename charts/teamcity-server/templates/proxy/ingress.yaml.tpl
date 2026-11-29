{{- if $.Values.proxy.ingress.enabled }}
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: {{ $.Release.Name }}-proxy
  {{- with $.Values.proxy.ingress.annotations }}
  annotations:
    {{- toYaml . | nindent 4 }}
  {{- end }}
spec:
  ingressClassName: {{ $.Values.proxy.ingress.ingressClassName }}
  tls:
  - secretName: {{ tpl $.Values.tls.secretName $ | quote }}
    hosts:
    {{- range $key := $.Values.proxy.ingress.hosts }}
    - {{ tpl $key $ }}
    {{- end }}
    {{- range $index, $value := $.Values.teamcity.nodes }}
    {{- with $value.ingress }}
    {{- if .host }}
    - {{ tpl .host $ }}
    {{- end }}
    {{- end }}
    {{- end }}
  rules:
  {{- range $key := $.Values.proxy.ingress.hosts }}
  - host: {{ tpl $key $ }}
    http:
      paths:
        - path: /
          pathType: Prefix
          backend:
            service:
              name: {{ $.Release.Name }}-proxy
              port:
                name: http
  {{- end }}
  {{- range $index, $value := $.Values.teamcity.nodes }}
  {{- with $value.ingress }}
  {{- if .host }}
  - host: {{ tpl .host $ }}
    http:
      paths:
        - path: /
          pathType: Prefix
          backend:
            service:
              name: {{ $.Release.Name }}-direct-h{{ $index }}
              port:
                name: http
  {{- end }}
  {{- end }}
  {{- end }}
{{- end }}
