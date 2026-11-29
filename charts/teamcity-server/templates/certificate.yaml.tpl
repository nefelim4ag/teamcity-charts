{{- if $.Values.tls.certificate.enabled }}
{{- if not $.Values.tls.certificate.issuerRef.name }}
{{- fail "tls.certificate.issuerRef.name must be set" }}
{{- end }}
---
apiVersion: cert-manager.io/v1
kind: Certificate
metadata:
  name: {{ tpl $.Values.tls.secretName $ }}
spec:
  secretName: {{ tpl $.Values.tls.secretName $ }}
  dnsNames:
    {{- if $.Values.httpProxy.enabled }}
    {{- range $.Values.httpProxy.hosts }}
    - {{ tpl . $ | quote }}
    {{- end }}
    {{- else if $.Values.proxy.ingress.enabled }}
    {{- range $.Values.proxy.ingress.hosts }}
    - {{ tpl . $ | quote }}
    {{- end }}
    {{- end }}
    {{- range $.Values.teamcity.nodes }}
    {{- if and .ingress .ingress.host }}
    - {{ tpl .ingress.host $ | quote }}
    {{- end }}
    {{- end }}
  issuerRef:
    {{- toYaml $.Values.tls.certificate.issuerRef | nindent 4 }}
{{- end }}
