---
sidebar_position: 6
---

# Troubleshooting

Start with the log of the connector. With Helm:

```bash
kubectl -n ilm logs deployment/email-notification-provider-deployment
```

With the Kubernetes Operator:

```bash
kubectl -n ilm logs deployment/email-notification-provider
```

## The connector does not start

| Symptom | Cause | Solution |
|---|---|---|
| The pod is in `CreateContainerConfigError`. With the Kubernetes Operator, there can also be no pod, and the `Connector` is `Failed` | The Secret or one of its four keys is missing | [Create the Secret](deployment/index.md#3-create-the-secret) in the namespace of the connector |
| The log says `Mail server is not available` | The connector does not reach the SMTP server, or cannot log in | Read the cause in the log, and find it in the next rows |
| `Couldn't connect to host` | The address or the port is wrong, or a firewall blocks the connection | Check `SMTP_HOST` and `SMTP_PORT` |
| `535` or `Authentication failed` | The user or the password is wrong | Correct the Secret and restart the pod |
| `failed to connect, no password specified?` | The login is on, but the Secret has no SMTP user or password | Add them, or set `SMTP_AUTH` to `false` |
| `PKIX path building failed` | The certificate of the SMTP server is from a CA that Java does not trust | [Trust the CA](deployment/configuration.md#trust-a-private-ca) |
| The start stops without a message after the database is ready | The server expects TLS from the start, usually on port 465 | [Turn on TLS](deployment/configuration.md#encrypt-the-connection-to-the-smtp-server) |
| The log says that the connection to the database was refused or timed out | The connector does not reach the database | Check the address and the port. With Helm, set `global.database.pgBouncer.enabled` to `false` if you do not use PgBouncer |
| The log says that the password authentication failed | The credentials of the database are wrong | Correct the Secret and restart the pod |
| The log says that the permission was denied | The database user may not create the schema | Make it the owner of the database, or grant it `CREATE` on the database |

## The platform does not reach the connector

| Symptom | Cause | Solution |
|---|---|---|
| The connector is offline in the platform | The URL is wrong, or a NetworkPolicy blocks ILM Core | Check the URL, and admit the pods of ILM Core |
| The registration fails | The connector was added as v2 | Add it as v1 |

## A notification instance cannot be saved

| Symptom | Cause | Solution |
|---|---|---|
| The content template is refused | It has a syntax error, or contains `?html` | Correct the template. See [Templates](templates.md#templates-with-html) |
| An instance with this name already exists | The name is in use in the connector | Choose another name |
| An internal error, with a long subject | The subject is longer than 255 characters | Shorten it |

## An e-mail does not arrive

First open the [Event Viewer](https://docs.otilm.com/docs/certificate-key/concept-design/core-components/workflow/event-viewer) of the platform.

| Symptom | Cause | Solution |
|---|---|---|
| The Event Viewer has no entry | No trigger is attached to the event, or it did not match | Check the trigger and its rules |
| The notification failed, and the log says that there is no valid recipient | No recipient has a valid address | Check the addresses of the [recipients](integration-guide.md#recipients). A group or role needs an address of its own |
| The notification failed because of the template | A value is missing and has no default, or the subject has a syntax error | [Add a default](templates.md#safe-access). The log names the position |
| The notification failed because the mail could not be sent | The SMTP server is unavailable, or refuses the sender or a recipient | Read the answer of the server in the log |
| Some recipients are missing | Their address is missing or invalid | Look for warnings in the logs of the connector and of ILM Core |
| The notification was sent, but no e-mail arrives | The mail system filtered it or could not deliver it | Check the spam folder and the log of the SMTP server |

## Find out more

Set these variables to get more details in the log. With Helm, set `logging.level` to `DEBUG` for the first one, and [add the others](deployment/configuration.md#set-a-variable-that-has-no-chart-value) to `additionalEnv.variables`. With the Kubernetes Operator, add them to `spec.env`:

| Variable | Shows |
|---|---|
| `LOGGING_LEVEL_COM_OTILM=DEBUG` | More details about each notification, with the names and addresses of the recipients, but without the data of the event |
| `SPRING_MAIL_PROPERTIES_MAIL_DEBUG=true` | The conversation with the SMTP server, including addresses and the content of the e-mails |
| `NOTIFICATION_LOG_REQUEST_PAYLOAD=true` | Together with `DEBUG`, the whole notification |

> **Warning:** The last two write sensitive data to the log. A notification can contain one-time credentials, for example for the event **Certificate registered**. Turn them off after the search.
