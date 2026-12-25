---
sidebar_position: 1
sidebar_label: Helm
---

# Deploy with Helm

First [prepare the database, the SMTP server and the Secret](index.md).

## 1. Write the values

Save this as `values.yaml`, with the addresses of your database and your SMTP server:

```yaml
existingSecret: email-notification-provider-credentials
database:
  host: postgres.example.com
  port: 5432
  name: emailnp
smtp:
  host: smtp.example.com
  port: 587
  auth: true    # false for a server without a login
  tls: true     # STARTTLS
additionalEnv:
  variables:
    - name: SPRING_MAIL_PROPERTIES_MAIL_SMTP_STARTTLS_REQUIRED
      value: "true"    # refuse a server without STARTTLS
global:
  database:
    pgBouncer:
      enabled: false    # connect to the database directly
```

For a server that does not use STARTTLS, see [Encrypt the connection](configuration.md#encrypt-the-connection-to-the-smtp-server).

By default, the chart connects through PgBouncer, the connection pool for the database of the platform, at `pg-bouncer-service:5432`. Turn it off as shown when you use your own database.

## 2. Restrict network access

The connector does not authenticate its callers, so anyone who reaches it can send e-mails through it. The chart creates no NetworkPolicy. Admit only ILM Core before you install it. The network plugin of the cluster must enforce NetworkPolicies. This example fits a platform that its Helm chart installed in the same namespace:

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: email-notification-provider
  namespace: ilm
spec:
  podSelector:
    matchLabels:
      app.kubernetes.io/name: email-notification-provider
  policyTypes: [Ingress]
  ingress:
    - from:
        - podSelector:
            matchLabels:
              app.kubernetes.io/name: platform-core
      ports:
        - port: 8080
```

Check the labels of your Core pods:

```bash
kubectl -n ilm get pods --show-labels
```

Then save the policy as `networkpolicy.yaml` and apply it:

```bash
kubectl apply -f networkpolicy.yaml
```

## 3. Install the chart

Replace `<VERSION>` with a [released version](https://github.com/OmniTrustILM/email-notification-provider/releases) of the connector:

```bash
helm install email-notification-provider \
  oci://hub.omnitrustregistry.com/ilm-helm/email-notification-provider \
  --version <VERSION> --namespace ilm --values values.yaml --wait
```

## 4. Check the deployment

Forward the port in one terminal:

```bash
kubectl -n ilm port-forward service/email-notification-provider-service 8080:8080
```

And read the health in another:

```bash
curl -s http://localhost:8080/v1/health
```

The status of the connector, and of its parts `database` and `smtp`, must be `ok`. If the pod does not start, see [Troubleshooting](../troubleshooting.md).

## 5. Register the connector

1. In the platform, open **Connectors** and create a connector.
2. Enter the URL `http://email-notification-provider-service.ilm.svc.cluster.local:8080`, keep the authentication type `None`, and click **Connect**.
3. Select the tab **v1**. The connector has no interfaces of version 2.
4. Enter a name, for example `Email-Notification-Provider`, and create the connector.

Continue with the [integration guide](../integration-guide.md).

## Change other values

The [configuration reference](configuration.md) lists the settings of the connector. All values of the chart, with their descriptions:

```bash
helm show values oci://hub.omnitrustregistry.com/ilm-helm/email-notification-provider --version <VERSION>
```

Apply a change with `helm upgrade` and the same options as in step 3. After you change the Secret, restart the pod yourself:

```bash
kubectl -n ilm rollout restart deployment email-notification-provider-deployment
```

## Remove the connector

```bash
helm uninstall email-notification-provider --namespace ilm
```

The database, your Secret, the NetworkPolicy and the registration in the platform remain. Remove the registration in the platform by hand.
