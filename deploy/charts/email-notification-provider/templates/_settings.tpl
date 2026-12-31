{{/*
What is fixed for this connector and not a choice of the user. The README of chart-lib describes the settings:
https://github.com/OmniTrustILM/helm-common#settings
*/}}
{{- define "email-notification-provider.settings" -}}
{{- /* the default is the chart name, which is an alias with capital letters in the platform chart */}}
containerName: email-notification-provider
names:
  deployment: email-notification-provider-deployment
  service: email-notification-provider-service
  secret: email-notification-provider-secret
probePaths: {liveness: /health/liveness, readiness: /health/readiness, startup: /health/liveness}
env:
  - name: PORT
    value: {{ .Values.service.port | quote }}
  - name: LOGGING_LEVEL_COM_OTILM
    value: {{ .Values.logging.level | quote }}
  - name: JAVA_OPTS
    value: {{ .Values.javaOpts | quote }}
  - name: SMTP_HOST
    value: {{ .Values.smtp.host | quote }}
  - name: SMTP_PORT
    value: {{ .Values.smtp.port | quote }}
  - name: SMTP_AUTH
    value: {{ .Values.smtp.auth | quote }}
  - name: SMTP_TLS
    value: {{ .Values.smtp.tls | quote }}
{{- /* values.yaml has the keys of the older charts, so a key that is missing was set to null by the user */}}
legacyValues: true
database: {env: jdbc, usernameKey: dbUsername, passwordKey: dbPassword}
secret:
  data:
    smtpUsername: {{ .Values.smtp.username | quote }}
    smtpPassword: {{ .Values.smtp.password | quote }}
  env:
    - {name: SMTP_USERNAME, key: smtpUsername}
    - {name: SMTP_PASSWORD, key: smtpPassword}
testPath: /v1
{{- end -}}
