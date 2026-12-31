---
sidebar_position: 2
---

# Deployment

The connector is one container with a PostgreSQL database and a connection to your SMTP server. Prepare both and one Secret, then deploy with Helm or with the Kubernetes Operator.

## Before you begin

You need:

- the platform in version 2.21.0 or later
- a namespace in Kubernetes; the examples use `ilm`
- a PostgreSQL server, version 14 or later, that the cluster can reach
- an SMTP server that the cluster can reach, and an account on it if it requires a login

The image and the chart are public, so you need no registry account.

## 1. Prepare the database

Create a user and a database, or use an existing one. The user must be allowed to create a schema:

```sql
CREATE USER emailnp WITH PASSWORD '<DB_PASSWORD>';
CREATE DATABASE emailnp OWNER emailnp;
```

On its first start, the connector creates the schema `emailnp` and its tables.

## 2. Check the SMTP server

The connector logs in to the SMTP server when it starts. If that fails, it does not start. Find out:

| Question | Setting |
|---|---|
| What are the host name and the port? | `SMTP_HOST` and `SMTP_PORT`, 587 by default |
| Does the server require a login? | `SMTP_AUTH`, `true` by default |
| Does the server use STARTTLS or TLS? | [Encrypt the connection](configuration.md#encrypt-the-connection-to-the-smtp-server) |
| Is its certificate from a private CA? | [Trust a private CA](configuration.md#trust-a-private-ca) |
| Which sender addresses may the account use? | You enter the sender address later, in the [notification instance](../integration-guide.md#1-create-the-notification-instance) |

## 3. Create the Secret

The Secret holds the credentials of the database and of the SMTP account:

```bash
kubectl -n ilm create secret generic email-notification-provider-credentials \
  --from-literal=dbUsername=emailnp \
  --from-literal=dbPassword='<DB_PASSWORD>' \
  --from-literal=smtpUsername='<SMTP_USER>' \
  --from-literal=smtpPassword='<SMTP_PASSWORD>'
```

For an SMTP server without a login, keep `smtpUsername` and `smtpPassword` in the Secret with empty values, and set `SMTP_AUTH` to `false` when you deploy the connector.

## 4. Deploy the connector

| | [Helm](helm.md) | [Kubernetes Operator](operator.md) |
|---|---|---|
| You write | A values file | A `Connector` resource |
| Registration in the platform | By hand, or automatic if you set it | By hand |
| Network access | You switch on a NetworkPolicy in the values | The operator creates a NetworkPolicy |
| Requires | Helm 3.8 or later | Kubernetes Operator 1.1.0 or later |

### As part of the platform chart

If you installed the platform with its Helm chart, you can deploy the connector with it. It then uses the database of the platform, and is registered and upgraded together with the platform:

1. [Create the Secret](#3-create-the-secret) as above, with the user and the password of the platform database.
2. Add this to the values of the platform, with the name of your platform release:

   ```yaml
   emailNotificationProvider:
     enabled: true
     existingSecret: email-notification-provider-credentials
     smtp:
       host: smtp.example.com
       port: 587
     networkPolicy:
       enabled: true
       ingress:
         - podSelector:
             matchLabels:
               app.kubernetes.io/name: platform-core
         - podSelector:
             matchLabels:
               batch.kubernetes.io/job-name: <PLATFORM_RELEASE>-register-connectors-job
         - podSelector:
             matchLabels:
               app.kubernetes.io/component: test-connection
   ```

   The policy [restricts the network access](helm.md#2-restrict-network-access) to ILM Core, to the job that registers the connectors, and to the pod that `helm test` starts. It needs version 2.22.0 or later of the platform chart. Older versions ignore `networkPolicy`.

3. Upgrade the platform.

4. In the platform, open **Connectors** and approve `Email-Notification-Provider`.

Continue with the [integration guide](../integration-guide.md).

## Sizing

<!-- ilm:sizing -->

Neither method sets resource requests by default. To set them, use `image.resources` in the Helm values, or `spec.resources` in the `Connector` resource.
