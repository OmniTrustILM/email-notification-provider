# Deploying email-notification-provider with the ILM operator

`email-notification-provider.connector.yaml` is a `Connector` resource for a cluster where the ILM operator runs. From it the operator renders a Deployment, a Service, a ServiceAccount and a NetworkPolicy. Use it instead of the Helm chart in [`deploy/charts/email-notification-provider`](../charts/email-notification-provider), not together with it.

## Prerequisites

- The ILM operator 1.1.0 or later and its `Connector` CRD.
- A PostgreSQL database, and a user that may create a schema in it.
- An SMTP server that the cluster can reach. The connector does not start without it.
- The Secret `email-notification-provider-credentials` in the namespace of the connector, with the keys `dbUsername`, `dbPassword`, `smtpUsername` and `smtpPassword`. [Prepare the deployment](../../docs/site/deployment/index.md#3-create-the-secret) shows how to create it.

## Apply the manifest

1. Replace the placeholders:

   | Placeholder | Value |
   |---|---|
   | `<NAMESPACE>` | Namespace of the connector, for example `ilm` |
   | `<IMAGE_TAG>` | Released version of the connector |
   | `<JDBC_URL>` | JDBC URL of the database, for example `jdbc:postgresql://postgres.ilm.svc:5432/emailnp?characterEncoding=UTF-8` |
   | `<SMTP_HOST>` | Host name of the SMTP server |

2. Apply it, and wait until the phase is `Running`:

   ```bash
   kubectl apply -f email-notification-provider.connector.yaml
   kubectl -n <NAMESPACE> get connector email-notification-provider
   ```

3. Register the connector in the platform by hand, as version v1, with the URL `http://email-notification-provider.<NAMESPACE>.svc.cluster.local:8080`. The operator registers v2 connectors only.

[Deploy with the Kubernetes Operator](../../docs/site/deployment/operator.md) describes the next steps, the NetworkPolicy, and what remains when the resource is deleted.
