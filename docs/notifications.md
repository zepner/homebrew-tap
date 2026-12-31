# Notifications (v0.7 developer preview)

Notifications express message intent, not a separate workflow engine. A system-only application can declare:

```yaml
# notification.order_confirmation.yaml
entity: order
channel: email
provider: transactional_email
to: email
subject: Order confirmed
template: order_confirmation
```

The recipient must be a direct semantic email field on the source entity. The subject is a bounded literal. The named application-owned plain-text message may contain exact direct-field placeholders such as {{customer_name}}. No expressions, loops, traversal, recursive expansion, address lists, HTML, attachments, SMS or push are supported.

```yaml
# notification_provider.transactional_email.yaml
channel: email
transport: http
adapter: json_email_v1
integration: email_delivery
from: notifications@example.com
```

The adapter sends a JSON object containing from, to, subject and text to a compatible HTTPS POST relay with a declared bearer credential reference. This is a Turtle-defined relay contract, not native compatibility with a commercial vendor. Supply a trusted relay, permitted sender and secret environment variable before attempting live delivery. The reference application deliberately uses a placeholder endpoint. Automated acceptance uses a simulated provider.

```yaml
# action.send_confirmation.yaml
entity: order
notification: order_confirmation
```

Invoke this action through the existing durable workflow queue and wait steps. Compilation derives capability dependencies, the external execution envelope and complete field read set. There is no second queue or notification-specific persistence. Authenticated applications, user actors, automatic retries and response mappings are rejected for notification actions.

## Execution and visibility

The execution revision binds the notification, source field definitions, provider, integration, credential reference, message source and versioned dependency graph. Secret values and record values are excluded. Unrelated field changes do not invalidate the selected closure. Previously queued jobs using an older notification revision fail closed; do not rewrite their stored action definitions.

Before sending, the worker validates the installed registry and exact claimed action, reads the authorized scalar snapshot, composes a bounded message and atomically commits the exact outbound bytes under the same claim and record version. A positive commit acknowledgment is required before transmission. Ordinary mapped HTTP dispatch cannot transmit a notification's raw field set.

A successful provider HTTP acknowledgment is not proof of inbox delivery. A lost acknowledgment is uncertain, not permission to resend. Accepted snapshots are removed; uncertain snapshots remain for operator reconciliation. A committed business mutation is not undone by a later notification failure.

Studio's Notifications mode displays declarations, provider names, job state, HTTP status and uncertainty/reconciliation metadata without message contents, recipient addresses or credentials. It is a trusted local read-only operator surface. Use turtle job uncertain, turtle job inspect ID and, only after confirming the outcome independently, turtle job resolve ID --outcome failed|succeeded. Do not rerun a workflow to force another delivery. No automatic resend is supported.

The source-checkout example `examples/notifications/README.md` is not bundled. Configure a compatible HTTPS relay and environment credential using `turtle language integrations`. Production relay compatibility, inbox delivery, retention policies and deployment privilege separation remain unqualified.
