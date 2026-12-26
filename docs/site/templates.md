---
sidebar_position: 4
---

# Templates

The subject and the content of an e-mail are [FreeMarker](https://freemarker.apache.org/docs/) templates. The connector replaces each `${...}` with a value from the notification. If it cannot replace one, no e-mail is sent, so [give every value a default](#safe-access).

## Example

This content fits the event **Approval requested**. It works with and without event data, and for an approval without a deadline:

```html
<p>${(notificationData.creatorUsername)!"A user"} asks for approval to ${(notificationData.resourceAction)!"act"} on ${(objectData.subject.name)!"an object"}.</p>
<p>Department: ${(objectData.customAttributes.department.values[0])!"not set"}</p>
<p>Decide by: ${(notificationData.expiryAt)!"no deadline"}</p>
```

A link to a certificate in the platform. Replace the address with that of your platform:

```html
<#if (notificationData.certificateUuid)?has_content>
<p><a href="https://ilm.example.com/administrator/#/certificates/detail/${notificationData.certificateUuid}">Open the certificate</a></p>
</#if>
```

## Template data

| Name | Content |
|---|---|
| `event` | Code of the event, such as `certificate_uploaded` |
| `resource` | Type of the object that the event is about, such as `certificates` |
| `notificationData` | Data of the event. The fields depend on the event: see the column **Event Data** of the [supported events](https://docs.otilm.com/docs/certificate-key/concept-design/core-components/workflow/event#supported-events) |
| `objectData` | Data about the object, if the notification profile has [event data](https://docs.otilm.com/docs/certificate-key/concept-design/core-components/notification-profile#event-data) turned on |

`objectData` always has the `subject`. The other parts are there only if their category is turned on and has data:

| Part of `objectData` | Content |
|---|---|
| `subject` | The object, with its `resource`, `uuid` and `name` |
| `customAttributes` | Custom attributes by name, each with its `label`, `contentType` and list of `values` |
| `metadata` | Groups of metadata, each with its `connectorName`, `sourceObjectType` and `attributes` by name |
| `associations` | Associated objects, each with its `resource` (`users` for the owner, `groups`, `raProfiles`), `uuid` and `name` |
| `content` | Content of the object, with its `format`, such as `X509_DER_BASE64`, and its `data` |

The [send notification operation](https://docs.otilm.com/api/connector-notification-provider#tag/notification-instances-management/POST/v1/notificationProvider/notifications/{uuid}/notify) describes the complete data.

## Safe access

Any value can be missing: an event does not always have all fields, and `objectData` is there only with event data. Put the whole path in parentheses, and add a default after `!`:

```text
Department: ${(objectData.customAttributes.department.values[0])!"not set"}
```

For a list, use the empty list `[]` as the default, and put it in parentheses before a function such as `?filter`:

```text
<#assign owners = ((objectData.associations)![])?filter(a -> a.resource == "users")>
Owner: <#if owners?has_content>${owners[0].name}<#else>none</#if>
```

## Escaping

The connector escapes the values in the content, so that text from a user, such as a comment, cannot add HTML to the e-mail. This makes a value safe in these two places only:

- in the text of an element: `<p>${...}</p>`
- in a quoted, harmless attribute, such as `title="${...}"` or `alt="${...}"`

Do not put a value into:

| Place | Risk |
|---|---|
| An attribute without quotes | A space in the value starts another attribute |
| An event handler, such as `onclick` | The value can run as script |
| A `<script>` or `<style>` element | The value is read as code |
| A complete link in `href` or `src` | The value can lead to any address |

For a link, write the address in the template and insert only a value that cannot change the target, such as a UUID, as in the [example](#example).

To insert a value as HTML, write `${value?no_esc}`. Use it only for values that you trust.

The subject is plain text, and its values are not escaped.

### Templates with `?html`

The connector refuses a content template that contains `?html`, because it escapes the values itself. The log of the connector names the stored templates that need this change when it starts. How to change the template depends on what it does with the value:

- **It only prints the value**, as in `${value?html}`: remove `?html`.
- **It works with the escaped text**, for example compares, measures or changes it: replace `?html` with `?esc?markup_string`. If the template prints the changed text, also add `?no_esc` at the end, so that the text is not escaped twice.

For example, this template shows the line breaks of a comment. Before:

```text
${comment?html?replace("\n", "<br>")}
```

After:

```text
${comment?esc?markup_string?replace("\n", "<br>")?no_esc}
```

## When a template is checked

| When | What the connector checks |
|---|---|
| You save the notification instance | The syntax of the content. The syntax of the subject is not checked |
| A notification is sent | Everything. An error in the subject, or a missing value without a default, makes the notification fail |

Send a test notification after each change.
