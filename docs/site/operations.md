---
sidebar_position: 5
---

# Operate the connector

## Monitor the connector

| Path | Content |
|---|---|
| `/v1/health` | The state of the connector, its database and the SMTP server |
| `/health/liveness`, `/health/readiness` | The probes of Kubernetes. They do not check the database or the SMTP server |

The platform shows the state from `/v1/health` at the connector. Watch it: the pod stays ready while the SMTP server or the database is unreachable, but notifications fail.

The connector has no metrics. It writes its log to the standard output. The log contains the e-mail addresses of the recipients, so protect it accordingly.

## When the SMTP server is unavailable

- **While the connector runs:** notifications fail during this time and are not repeated. Only events that the platform raises regularly, such as **Certificate expiring**, can cause a new notification later. The connector recovers by itself when the server is back.
- **When the connector starts:** it stops, and Kubernetes starts it again until the server answers.

[Limit the waiting time](deployment/configuration.md#limit-the-waiting-time), so that a server that does not answer cannot block the connector.

## Back up the database

The database holds the notification instances with their sender addresses and templates. It holds no e-mails. Back up the schema `emailnp`: the platform refers to the instances, and without them no e-mail is sent.

## Change the SMTP server or the credentials

1. Change the settings of the connector or its Secret.
2. With Helm, restart the pod if you changed only the Secret:

   ```bash
   kubectl -n ilm rollout restart deployment email-notification-provider-deployment
   ```

   With the Kubernetes Operator, the pod restarts by itself.

During the update, the old pod keeps running until the new one is ready. If the new settings are wrong, the new pod does not start and the old one stays in use.

## Run several replicas

Several replicas can share one database. Set the number of replicas:

- Helm: `replicaCount: 2`
- Kubernetes Operator: `spec.replicas: 2`

The chart does not support autoscaling. Remove the `autoscaling` values: with `autoscaling.enabled: true`, the chart does not set the number of replicas, and `replicaCount` has no effect. Without it, the chart always sets the number. If you have an autoscaler of your own, remove it and set the number of replicas that you need before you upgrade.

## Upgrade

1. Back up the database.
2. Install the new version:
   - With the Kubernetes Operator, change `spec.image.tag` and apply the resource.
   - With Helm, use the values of your installation. Remove `image.tag` and `image.digest` from them first if you did not set them on purpose: otherwise the old image stays in use.

     ```bash
     helm upgrade email-notification-provider \
       oci://hub.omnitrustregistry.com/ilm-helm/email-notification-provider \
       --version <VERSION> --namespace ilm --values values.yaml --wait
     ```

3. Check `/v1/health`, and look in the log for [templates that need a change](templates.md#templates-with-html).

The connector updates its tables when it starts. To go back to an older version, restore the backup.
