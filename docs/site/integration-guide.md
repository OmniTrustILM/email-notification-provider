---
sidebar_position: 3
---

# Integration guide

Send a first e-mail from the platform: create a notification instance, use it in a notification profile, and send the profile when an event occurs.

## Before you begin

You need:

- the connector, [deployed](deployment/index.md) and registered as a v1 connector
- a sender address that your SMTP server accepts
- a recipient with an e-mail address, such as your own user in the platform

## 1. Create the notification instance

Open **Settings** > **Events**, select the tab **Notification Instances**, and create a [notification instance](https://docs.otilm.com/docs/certificate-key/concept-design/core-components/notification). Select the connector as **Notification Instance Provider** and `EMAIL` as **Notification Instance Kind**. The name must be unique in the connector.

### Instance attributes

| Attribute | Description |
|---|---|
| Sender email address | Address that the e-mails are sent from |
| Email subject | Subject of the e-mail, as a plain-text [template](templates.md). Up to 255 characters |
| Email content template | Content of the e-mail, as an HTML [template](templates.md) |

For a first test with the event **Certificate uploaded**, use this subject:

```text
New certificate: ${(notificationData.subjectDn)!"unknown"}
```

And this content:

```html
<h3>A certificate was uploaded</h3>
<p>Subject: ${(notificationData.subjectDn)!"unknown"}</p>
<p>Issuer: ${(notificationData.issuerDn)!"unknown"}</p>
<p>Serial number: ${(notificationData.serialNumber)!"unknown"}</p>
```

### Mapping attributes

The platform sends the e-mail address of each user, group or role to the connector. Addresses can also come from a [custom attribute](https://docs.otilm.com/docs/certificate-key/settings/custom-attributes) that you map:

| Mapping attribute | Content type | Description |
|---|---|---|
| Recipient email address | `STRING` | Further addresses of the recipient |

The mapping is optional, except for the recipient type **Object**. The platform reads the custom attribute from the recipient: the user, the group or the role, and for **Owner** the user who owns the object. Only for **Object** does it come from the object of the event, such as a certificate.

Create the custom attribute with the content type `STRING` for the matching resource, and fill it in there. It can hold several addresses: as several values, or as one value with the addresses separated by `,` or `;`.

## 2. Create the notification profile

Open **Notification Profiles** and create a [notification profile](https://docs.otilm.com/docs/certificate-key/concept-design/core-components/notification-profile), and select the notification instance. For the first test, choose the recipient type **User** and your own user.

### Recipients

| Recipient type | The e-mail goes to |
|---|---|
| User | The address of the user, and the mapped addresses |
| Group, Role | The address of the group or role itself, not of its members, and the mapped addresses. Without an address of its own, it is skipped |
| Owner | The user who owns the object of the event. For approvals and comments, this is the object that the approval or comment is about |
| Object | Only the mapped addresses, from the custom attribute on the object of the event. For approvals and comments, only if they are about a certificate |
| Default | The [default recipients](https://docs.otilm.com/docs/certificate-key/concept-design/architecture/notifications#default-recipients) of the event |
| None | Not supported for e-mail |

A recipient without a valid address is skipped. The warning is in the log of ILM Core if a group, a role or an object has no address, and in the log of the connector if an address is invalid. If no valid address remains, the notification fails.

All recipients of a notification receive the same e-mail and see each other's addresses.

To use data about the object of the event in the templates, such as its custom attributes or its owner, turn on [event data](https://docs.otilm.com/docs/certificate-key/concept-design/core-components/notification-profile#event-data) in the profile.

## 3. Send the profile on an event

The platform sends the notification profile when a trigger tells it to. Follow [Send notifications on events](https://docs.otilm.com/docs/certificate-key/concept-design/core-components/notification-profile#send-notifications-on-events), and select the event **Certificate uploaded** for this test.

For the events **Certificate expiring** and **Certificate renewal due**, set **Frequency** and **Repetitions** in the notification profile. Without them, the platform can send an e-mail for each certificate every hour.

## 4. Test it

Upload a certificate that is not in the inventory yet. The e-mail arrives after a few seconds.

If it does not arrive, open the [Event Viewer](https://docs.otilm.com/docs/certificate-key/concept-design/core-components/workflow/event-viewer) of the platform: in **Settings** > **Events**, select the event. It shows whether the trigger matched and whether the notification failed. See also [Troubleshooting](troubleshooting.md#an-e-mail-does-not-arrive).
