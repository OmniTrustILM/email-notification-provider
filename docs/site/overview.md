---
sidebar_position: 1
---

# Email Notification Provider

The Email Notification Provider delivers the notifications of the ILM platform as e-mails. It sends them through your own SMTP server, with a subject and an HTML content that you write as templates.

## How it works

1. An [event](https://docs.otilm.com/docs/certificate-key/concept-design/core-components/workflow/event) occurs in the platform, such as an uploaded certificate. A trigger for this event sends a [notification profile](https://docs.otilm.com/docs/certificate-key/concept-design/core-components/notification-profile).
2. The platform resolves the recipients of the profile and sends the notification to the connector.
3. The connector fills in the templates of the notification instance, and sends one e-mail to all recipients through the SMTP server.

| Term | Meaning |
|---|---|
| ILM Core | The central service of the platform. It calls the connector |
| Trigger | A rule in the platform that defines what happens when an event occurs |
| Notification instance | One sender address with one subject and one content template. Create an instance for each kind of e-mail you want to send |
| Notification profile | Defines who receives the notification, and through which notification instance |
| Template | Text with placeholders, which the connector replaces with the data of the event |

## What you can do

- Send e-mails to users, groups, roles, the owner of an object, or an address stored on the object.
- Write a separate subject and HTML content for each notification instance.
- Include the data of the event, and data about the object, such as its custom attributes and its owner.
- Connect to an SMTP server with or without a login, and with STARTTLS or TLS.

## What it does not do

- It does not hide the recipients from each other. All recipients of one notification see all addresses in the `To` field.
- It does not send attachments or a plain-text version of the content.
- It does not send an e-mail again after a failure. The [Event Viewer](https://docs.otilm.com/docs/certificate-key/concept-design/core-components/workflow/event-viewer) of the platform shows notifications that failed.
- It uses one SMTP server. To use another one, deploy a second connector in another namespace, with its own database, and register it under another name.

The connector implements version 1 of the [Notification Provider](https://docs.otilm.com/docs/certificate-key/connectors/provider-interfaces/notification-provider) interface, with the kind `EMAIL`.

## Where to start

1. [Prepare the database, the SMTP server and the Secret](deployment/index.md), and deploy the connector.
2. [Send a first e-mail](integration-guide.md) from the platform.
3. [Write your own templates](templates.md).
