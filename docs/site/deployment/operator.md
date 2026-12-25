---
sidebar_position: 2
sidebar_label: Kubernetes Operator
---

# Deploy with the Kubernetes Operator

The Kubernetes Operator deploys the connector from one resource. First [prepare the database, the SMTP server and the Secret](index.md).

## 1. Create the `Connector` resource

Save this as `email-notification-provider.yaml`:

```yaml
apiVersion: otilm.com/v1alpha1
kind: Connector
metadata:
  name: email-notification-provider
  namespace: ilm
spec:
  replicas: 1
  image:
    repository: hub.omnitrustregistry.com/ilm/email-notification-provider
    tag: "<VERSION>"
  service:
    port: 8080
  securityContext:
    runAsNonRoot: true
    readOnlyRootFilesystem: true
  volumes:
    - name: tmp
      mountPath: /tmp
      emptyDir:
        medium: Memory
        sizeLimit: 1Mi
  env:
    - name: JDBC_URL
      value: "jdbc:postgresql://postgres.example.com:5432/emailnp?characterEncoding=UTF-8"
    - name: SMTP_HOST
      value: "smtp.example.com"
    - name: SMTP_PORT
      value: "587"
    - name: SMTP_AUTH
      value: "true"
    - name: SMTP_TLS
      value: "true"
    - name: SPRING_MAIL_PROPERTIES_MAIL_SMTP_STARTTLS_REQUIRED
      value: "true"
  secretRefs:
    - name: email-notification-provider-credentials
      type: env
      keys:
        - secretKey: dbUsername
          envVar: JDBC_USERNAME
        - secretKey: dbPassword
          envVar: JDBC_PASSWORD
        - secretKey: smtpUsername
          envVar: SMTP_USERNAME
        - secretKey: smtpPassword
          envVar: SMTP_PASSWORD
  probes:
    liveness:
      path: /health/liveness
    readiness:
      path: /health/readiness
    startup:
      path: /health/liveness
      failureThreshold: 45
  healthCheck:
    path: /v1/health
```

Adjust these values:

| Value | What to set |
|---|---|
| `namespace` | The namespace of the platform. See [Network access](#network-access) for another one |
| `<VERSION>` | A [released version](https://github.com/OmniTrustILM/email-notification-provider/releases) of the connector |
| `JDBC_URL` | The address and the name of your database |
| `SMTP_HOST`, `SMTP_PORT` | The address of your SMTP server |
| `SMTP_AUTH` | `false` for an SMTP server without a login. The values of `smtpUsername` and `smtpPassword` in the Secret must then be empty |
| `SMTP_TLS`, `SPRING_MAIL_PROPERTIES_MAIL_SMTP_STARTTLS_REQUIRED` | Keep `true` for a server with STARTTLS. See [Encrypt the connection](configuration.md#encrypt-the-connection-to-the-smtp-server) for others |

Then apply it:

```bash
kubectl apply -f email-notification-provider.yaml
```

## 2. Check the deployment

```bash
kubectl -n ilm get connector email-notification-provider
```

Wait until `PHASE` is `Running` and `HEALTHY` is `True`. If the pod does not start, see [Troubleshooting](../troubleshooting.md).

## 3. Register the connector

The operator registers only connectors with interfaces of version 2, and this connector has version 1. Register it by hand:

1. In the platform, open **Connectors** and create a connector.
2. Enter the URL `http://email-notification-provider.ilm.svc.cluster.local:8080`, keep the authentication type `None`, and click **Connect**.
3. Select the tab **v1**. The connector has no interfaces of version 2.
4. Enter a name, for example `Email-Notification-Provider`, and create the connector.

Do not add `registration` to the resource: the registration would fail.

Continue with the [integration guide](../integration-guide.md).

## Network access

The connector does not authenticate its callers, so anyone who reaches it can send e-mails through it. The operator creates a NetworkPolicy that admits all pods in the namespace of the connector, and the operator itself. If the platform runs in another namespace, add a NetworkPolicy that admits the pods of ILM Core to port 8080.

If other workloads share the namespace, first apply your own NetworkPolicy, under another name than the connector. It must admit ILM Core and the operator. Then set `spec.networkPolicy.enabled` to `false`.

## Change or remove the connector

Change the resource and apply it again. The [configuration reference](configuration.md) lists the settings, and [The Connector CR](https://docs.otilm.com/docs/certificate-key/installation-guide/deployment/deployment-operator/custom-resources/connector) describes all fields. The operator restarts the pod when the Secret changes.

When you delete the resource, the database, the Secret and the registration in the platform remain. Remove the registration in the platform by hand.
