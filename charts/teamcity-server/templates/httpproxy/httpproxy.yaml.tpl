{{- if $.Values.httpProxy.enabled }}
{{- with $.Values.httpProxy }}
---
apiVersion: projectcontour.io/v1
kind: HTTPProxy
metadata:
  name: {{ $.Release.Name }}-routes
  {{- with .annotations }}
  annotations:
    {{- toYaml . | nindent 4 }}
  {{- end }}
spec:
  {{- with .ingressClassName }}
  ingressClassName: {{ . }}
  {{- end }}
  routes:
  {{- range $index, $value := $.Values.teamcity.nodes }}
    - conditions:
        - prefix: /
        - header:
            name: Cookie
            {{- if and $value.env $value.env.NODE_ID }}
            regex: '(.*;\s*)?X-TeamCity-Node-Id-Cookie={{ $value.env.NODE_ID | regexQuoteMeta }}(;.*)?'
            {{- else }}
            regex: '(.*;\s*)?X-TeamCity-Node-Id-Cookie={{ $.Release.Name | regexQuoteMeta }}-{{ $index }}(;.*)?'
            {{- end }}
      enableWebsockets: true
      timeoutPolicy:
        {{- toYaml $.Values.httpProxy.timeoutPolicy | nindent 8 }}
      requestHeadersPolicy:
        set:
          - name: X-TeamCity-Proxy
            value: "type=contour; version={{ $.Chart.AppVersion }}"
      healthCheckPolicy:
        path: /healthCheck/ready
        {{- toYaml $.Values.httpProxy.healthCheck | nindent 8 }}
      services:
        - name: {{ $.Release.Name }}-direct-{{ $index }}
          port: 8111
  {{- end }}
    - conditions:
        - prefix: /
        - header:
            name: User-Agent
            contains: Mozilla
        - header:
            name: Cookie
            notcontains: X-TeamCity-Node-Id-Cookie=
            treatMissingAsEmpty: true
      enableWebsockets: true
      timeoutPolicy:
        {{- toYaml .timeoutPolicy | nindent 8 }}
      requestHeadersPolicy:
        set:
          - name: X-TeamCity-Proxy
            value: "type=contour; version={{ $.Chart.AppVersion }}"
      healthCheckPolicy:
        path: /healthCheck/preferredNodeStatus
        {{- toYaml .healthCheck | nindent 8 }}
      loadBalancerPolicy:
        strategy: Cookie
      services:
        - name: {{ $.Release.Name }}
          port: 8111
    - conditions:
        - prefix: /
      enableWebsockets: true
      timeoutPolicy:
        {{- toYaml .timeoutPolicy | nindent 8 }}
      requestHeadersPolicy:
        set:
          - name: X-TeamCity-Proxy
            value: "type=contour; version={{ $.Chart.AppVersion }}"
      healthCheckPolicy:
        path: /healthCheck/preferredNodeStatus
        {{- toYaml .healthCheck | nindent 8 }}
      loadBalancerPolicy:
        strategy: RequestHash
        requestHashPolicies:
          - headerHashOptions:
              headerName: Host
      services:
        - name: {{ $.Release.Name }}
          port: 8111

{{- range $i, $host := .hosts }}
---
apiVersion: projectcontour.io/v1
kind: HTTPProxy
metadata:
  name: {{ $.Release.Name }}-proxy{{ if $i }}-{{ $i }}{{ end }}
  {{- with $.Values.httpProxy.annotations }}
  annotations:
    {{- toYaml . | nindent 4 }}
  {{- end }}
spec:
  {{- with $.Values.httpProxy.ingressClassName }}
  ingressClassName: {{ . }}
  {{- end }}
  virtualhost:
    fqdn: {{ tpl $host $ | quote }}
    tls:
      secretName: {{ tpl $.Values.tls.secretName $ }}
  includes:
    - name: {{ $.Release.Name }}-routes
{{- end }}

{{- range $index, $value := $.Values.teamcity.nodes }}
{{- if and $value.ingress $value.ingress.host }}
---
apiVersion: projectcontour.io/v1
kind: HTTPProxy
metadata:
  name: {{ $.Release.Name }}-node-{{ $index }}
  {{- with $.Values.httpProxy.annotations }}
  annotations:
    {{- toYaml . | nindent 4 }}
  {{- end }}
spec:
  {{- with $.Values.httpProxy.ingressClassName }}
  ingressClassName: {{ . }}
  {{- end }}
  virtualhost:
    fqdn: {{ tpl $value.ingress.host $ | quote }}
    tls:
      secretName: {{ tpl $.Values.tls.secretName $ }}
  routes:
    - conditions:
        - prefix: /
      enableWebsockets: true
      timeoutPolicy:
        {{- toYaml $.Values.httpProxy.timeoutPolicy | nindent 8 }}
      services:
        - name: {{ $.Release.Name }}-direct-h{{ $index }}
          port: 8111
{{- end }}
{{- end }}
{{- end }}
{{- end }}
