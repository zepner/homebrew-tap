# Signed inbound webhooks (v0.7 developer preview)

Webhooks consume optional inbound HTTP automation through a local declaration, not a second execution engine.

```yaml
# webhook.order_received.yaml
secret: order_signing_key
action: process_order
actor: user:42
record: 12
```

The filename derives the exact route POST /webhooks/order_received. The secret references an existing environment-backed secret declaration, not a credential value. Use system authority only for an unauthenticated application or an existing positive user ID for an authenticated application. Source selects the action and fixed record; request input cannot select authority or routing.

Native literal updates ignore authenticated body content. Parameterized native updates bind flat JSON keys directly to required action inputs. Reject unknown or missing keys, duplicates, null, nested values and trailing JSON. Scalar JSON types must match action inputs; numeric lexemes are preserved. JSON-valued parameters are not supported.

## Signing protocol

Send exactly one of each Turtle-Delivery, Turtle-Timestamp and Turtle-Signature header. HMAC-SHA256 signs the exact bytes turtle-webhook-v1, webhook name, delivery ID, Unix seconds and raw body separated by single LF bytes. Signature is v1= followed by 64 lowercase hexadecimal digits. Delivery IDs are 1–128 ASCII letters, digits, underscores or hyphens. Timestamp is canonical positive decimal Unix seconds; freshness is inclusive five minutes in either direction. Use a cryptographically random signing secret of at least 32 bytes. Body limit is 64 KiB. Query strings, encoded bodies and duplicate headers are rejected. Verification precedes binding. The current signing key is the only supported key; provider-specific signing formats are not automatically supported.

## Durable execution

The receipt key is (name, delivery_id), independent of revision. A matching body digest returns the committed receipt; a conflicting digest is rejected. The native mutation and receipt commit atomically. Current actor authority, record scope and registry are checked even on replay. Removing the declaration retains history. Raw request bodies and credentials are not persisted.

Successful new or repeated deliveries return HTTP 200 with minimal acknowledgment, not business data. Invalid signatures return 401, invalid typed payload 422, oversized bodies 413, execution rejection 409, and unavailable or uncertain execution 503. Retry an uncertain response with the same delivery ID and body, freshly signed if necessary.

Studio Webhooks displays source declarations and the latest 100 committed receipts. Registry match is not proof that a server is listening. No payload digests, credentials, bodies or rejected attempt history are shown.

See the signed order update example for a working local sender and release readiness for authenticated HTTP acceptance. This is trusted loopback development, not public production ingress.
