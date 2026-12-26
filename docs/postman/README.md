# Postman collection

Try the API of the connector by hand, without the platform: create a notification instance, send a notification and read the e-mail. The e-mails go to [Mailpit](https://mailpit.axllent.org), a test mail server that delivers nothing.

| File | Content |
|---|---|
| `email-notification-provider.postman_collection.json` | The requests, in four folders |
| `email-notification-provider.postman_environment.json` | The variables, with test values only |

## 1. Start the connector, a database and Mailpit

```sh
docker network create emailnp
```

```sh
docker run -d --rm --name emailnp-db --network emailnp \
  -e POSTGRES_DB=emailnp -e POSTGRES_USER=emailnp -e POSTGRES_PASSWORD=local-test \
  postgres:18-alpine
```

```sh
docker run -d --rm --name emailnp-mail --network emailnp \
  -p 127.0.0.1:8025:8025 axllent/mailpit:v1.35.1
```

```sh
docker run -d --name emailnp-connector --network emailnp --restart on-failure \
  -p 127.0.0.1:8080:8080 \
  -e JDBC_URL=jdbc:postgresql://emailnp-db:5432/emailnp \
  -e JDBC_USERNAME=emailnp -e JDBC_PASSWORD=local-test \
  -e SMTP_HOST=emailnp-mail -e SMTP_PORT=1025 -e SMTP_AUTH=false -e SMTP_TLS=false \
  hub.omnitrustregistry.com/ilm/email-notification-provider:1.3.0
```

The connector listens on `http://localhost:8080` after a few seconds, and Mailpit shows the e-mails at `http://localhost:8025`. Everything is lost when the containers stop. To try your own build, use the tag of your image.

## 2. Set the variables

Import both files into Postman and select the environment. The defaults work for the containers above.

| Variable | Purpose |
|---|---|
| `connectorUrl` | Address of the connector |
| `mailpitUrl` | Address of Mailpit |
| `senderAddress`, `recipientAddress` | Addresses in the e-mail |
| `instanceName`, `instanceUuid` | Set by the requests of folder 2, new for every run |

> **Warning:** If you connect the connector to a real SMTP server, the e-mail is delivered to `recipientAddress`.

## 3. Run the requests

Run the folders in order:

1. **Connector:** interfaces, health and attribute definitions.
2. **Send an e-mail:** creates a notification instance, sends a notification, and reads the e-mail from Mailpit.
3. **Errors:** requests that the connector refuses.
4. **Clean up:** deletes the notification instance.

To run everything from the command line, use [newman](https://github.com/postmanlabs/newman):

```sh
npx newman run docs/postman/email-notification-provider.postman_collection.json \
  -e docs/postman/email-notification-provider.postman_environment.json
```

## 4. Stop the containers

```sh
docker rm -f emailnp-connector emailnp-mail emailnp-db
```

```sh
docker network rm emailnp
```
