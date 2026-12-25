---
sidebar_position: 3
---

# Configuration reference

The connector reads its settings from environment variables when it starts.

| Method | Where to set a variable |
|---|---|
| Helm | The chart value in the table |
| Kubernetes Operator | `spec.env` of the `Connector` resource, or `spec.secretRefs` for a value from the Secret |

<!-- ilm:parameters -->

| Variable | Default | Helm chart value | Description |
|---|---|---|---|
| `JDBC_URL` | none, required | set from `database.*` | JDBC URL of the PostgreSQL database |
| `JDBC_USERNAME` | none, required | `existingSecret`, key `dbUsername` | User of the database |
| `JDBC_PASSWORD` | none, required | `existingSecret`, key `dbPassword` | Password of the database user |
| `SMTP_HOST` | none, required | `smtp.host` | Host name of the SMTP server |
| `SMTP_PORT` | `587` | `smtp.port` | Port of the SMTP server |
| `SMTP_AUTH` | `true` | `smtp.auth` | Whether the SMTP server requires a login. For a server without one, set `false` and leave the user and the password empty: the connector uses them whenever they are set |
| `SMTP_USERNAME` | empty | `existingSecret`, key `smtpUsername` | User of the SMTP account |
| `SMTP_PASSWORD` | empty | `existingSecret`, key `smtpPassword` | Password of the SMTP account |
| `SMTP_TLS` | `true` | `smtp.tls` | Whether the connector uses STARTTLS when the server offers it. See [Encrypt the connection](#encrypt-the-connection-to-the-smtp-server) |
| `SPRING_MAIL_PROPERTIES_MAIL_SMTP_STARTTLS_REQUIRED` | `false` | `additionalEnv.variables` | Whether the connector refuses an SMTP server that does not offer STARTTLS |
| `SPRING_MAIL_PROPERTIES_MAIL_SMTP_SSL_ENABLE` | `false` | `additionalEnv.variables` | Whether the connection uses TLS from the start, usually on port 465 |
| `LOGGING_LEVEL_COM_OTILM` | `INFO` | `logging.level` | Level of the log lines of the connector: `TRACE`, `DEBUG`, `INFO`, `WARN` or `ERROR` |
| `NOTIFICATION_LOG_REQUEST_PAYLOAD` | `false` | `additionalEnv.variables` | Whether `DEBUG` log lines contain the whole notification. [Only for troubleshooting](../troubleshooting.md#find-out-more) |
| `DB_SCHEMA` | `emailnp` | `additionalEnv.variables` | Schema of the connector in the database |
| `PORT` | `8080` | `service.port` | Port the connector listens on |
| `JAVA_OPTS` | empty | `javaOpts` | Options of the Java virtual machine, such as `-Xmx512m` |

<!-- /ilm:parameters -->

## Set a variable that has no chart value

Add it to `additionalEnv.variables`:

```yaml
additionalEnv:
  variables:
    - name: DB_SCHEMA
      value: emailnp_test
```

The other variables on this page are set in the same way. With the Kubernetes Operator, add them to `spec.env`.

## Encrypt the connection to the SMTP server

| The server uses | Settings |
|---|---|
| STARTTLS, usually on port 587 | `SMTP_TLS=true`, the default, and `SPRING_MAIL_PROPERTIES_MAIL_SMTP_STARTTLS_REQUIRED=true` |
| TLS from the start, usually on port 465 | `SMTP_PORT=465` and `SPRING_MAIL_PROPERTIES_MAIL_SMTP_SSL_ENABLE=true`, without `SPRING_MAIL_PROPERTIES_MAIL_SMTP_STARTTLS_REQUIRED` |
| No encryption, usually on port 25 | `SMTP_TLS=false`, without `SPRING_MAIL_PROPERTIES_MAIL_SMTP_STARTTLS_REQUIRED` |

Without `SPRING_MAIL_PROPERTIES_MAIL_SMTP_STARTTLS_REQUIRED=true`, the connector sends e-mails and credentials unencrypted if the server does not offer STARTTLS.

## Trust a private CA

The connector accepts a certificate of the SMTP server only from a CA that Java trusts. For a server with a certificate from a private CA, give the connector a truststore with this CA:

1. Create the truststore from the CA certificate, and store it in the cluster:

   ```bash
   keytool -importcert -noprompt -alias smtp-ca -file ca.crt \
     -keystore truststore.jks -storetype JKS -storepass changeit
   kubectl -n ilm create configmap email-notification-provider-truststore \
     --from-file=truststore.jks
   ```

2. Mount it. With Helm:

   ```yaml
   additionalVolumes:
     - name: truststore
       configMap:
         name: email-notification-provider-truststore
   additionalVolumeMounts:
     - name: truststore
       mountPath: /truststore
       readOnly: true
   javaOpts: "-Djavax.net.ssl.trustStore=/truststore/truststore.jks"
   ```

   With the Kubernetes Operator, add this to `spec` of the `Connector` resource. Add the variable to the `env` list that is already there:

   ```yaml
   configMapRefs:
     - name: email-notification-provider-truststore
       type: volume
       mountPath: /truststore
   env:
     - name: JAVA_OPTS
       value: "-Djavax.net.ssl.trustStore=/truststore/truststore.jks"
   ```

The truststore replaces the CAs that Java trusts by default. The host name in the certificate must match `SMTP_HOST`.

## Limit the waiting time

By default, the connector waits for the SMTP server without a time limit. Set limits, in milliseconds, so that a server that does not answer cannot block it:

```yaml
additionalEnv:
  variables:
    - name: SPRING_MAIL_PROPERTIES_MAIL_SMTP_CONNECTIONTIMEOUT
      value: "5000"
    - name: SPRING_MAIL_PROPERTIES_MAIL_SMTP_TIMEOUT
      value: "10000"
    - name: SPRING_MAIL_PROPERTIES_MAIL_SMTP_WRITETIMEOUT
      value: "10000"
```

## Credentials in the chart values

Without `existingSecret`, the chart creates the Secret `email-notification-provider-secret` from `database.username`, `database.password`, `smtp.username` and `smtp.password`. Helm then keeps these values in its release history, so prefer your own Secret. Your Secret must have another name than this one.
