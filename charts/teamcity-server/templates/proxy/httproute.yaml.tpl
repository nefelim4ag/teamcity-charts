{{- if $.Values.proxy.httpRoute.enabled }}
{{- with $.Values.proxy.httpRoute }}
{{- if not .parentRefs }}
{{- fail "proxy.httpRoute.parentRefs must be set" }}
{{- end }}
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: {{ $.Release.Name }}-proxy
  {{- with .annotations }}
  annotations:
    {{- toYaml . | nindent 4 }}
  {{- end }}
spec:
  parentRefs:
    {{- tpl (toYaml .parentRefs) $ | nindent 4 }}
  hostnames:
    {{- range .hostnames }}
    - {{ tpl . $ | quote }}
    {{- end }}
  rules:
    - backendRefs:
        - name: {{ $.Release.Name }}-proxy
          port: 80
      {{- with .timeouts }}
      timeouts:
        {{- toYaml . | nindent 8 }}
      {{- end }}
{{- end }}
{{- range $index, $value := $.Values.teamcity.nodes }}
{{- if and $value.ingress $value.ingress.host }}
{{- with $.Values.proxy.httpRoute }}
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: {{ $.Release.Name }}-node-{{ $index }}
  {{- with .annotations }}
  annotations:
    {{- toYaml . | nindent 4 }}
  {{- end }}
spec:
  parentRefs:
    {{- tpl (toYaml .parentRefs) $ | nindent 4 }}
  hostnames:
    - {{ tpl $value.ingress.host $ | quote }}
  rules:
    - backendRefs:
        - name: {{ $.Release.Name }}-direct-h{{ $index }}
          port: 8111
      {{- with .timeouts }}
      timeouts:
        {{- toYaml . | nindent 8 }}
      {{- end }}
{{- end }}
{{- end }}
{{- end }}
{{- end }}
