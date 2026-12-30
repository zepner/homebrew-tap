# External integrations (v0.7 developer preview)

Outbound HTTP is an optional capability consumed by integration actions. A destination declaration alone does not install execution storage.

```yaml
# integration.analyze.yaml
url: https://api.example.com/v1/check
method: POST
bearer_secret: api_token
timeout_seconds: 15
```

Static HTTPS public DNS hostnames and default port only; no IP literals, userinfo, query, fragment or interpolation. GET (default) has no body; POST requires an object mapping for application actions. Timeout defaults to 15 seconds, allowed 1–60; request and response limits are 1 MiB. Transport pins validated public IPv4 addresses with hostname TLS verification. No redirects, environment proxies, IPv6-only or private-network destinations. This is defense in depth, not production egress control.

Secrets resolve immediately before transmission from declared environment references; never put credential values in YAML, logs or diagnostic output.

```yaml
# action.analyze_request.yaml
entity: request
integration: analyze
request:
  metadata: entity.metadata
```

```yaml
# workflow.review.yaml
steps:
  - queue: analyze_request
  - wait: analyze_request
```

POST maps directly named scalar and JSON fields, including record ID if explicitly requested; no file bytes or reference fields. Missing optional values become null. Maximum 50 request fields. GET omits request. Direct run, trigger/view targets, handlers, creation, related mutations, native assignments and preconditions cannot be combined with integration execution. Use an explicit wait when later steps depend on success.

## Response mapping

Optional response maps JSON entity fields to response.body or response.body.PROPERTY. Only whole objects/arrays or top-level object/array properties are accepted (64 KiB field limit). No null, scalar coercion, headers or arbitrary traversal. Explicit mapped data is intended for storage. Completion checks exact dispatch attempt, registry, source and current record version, actor grant and scope before atomically committing mapped fields, projection, events and successful receipt. Status-only success records HTTP status without an entity mutation or event. A failed local completion after an external effect remains uncertain.

## Durable dispatch and bounded retry

Before transmission the worker commits dispatch intent, exact canonical request snapshot and source version. Only acknowledged preparation permits a send. Successful completion deletes the snapshot; uncertain outcomes retain it. Snapshots may contain sensitive application data accessible to trusted administrators and backups. No raw bodies are exposed by ordinary job inspection.

Expired claims before intent remain reclaimable; unresolved intent after expiry or ambiguous completion becomes INTEGRATION_UNCERTAIN. No automatic replay for unknown delivery, failed persistence or missing commit acknowledgment.

POST can declare idempotency: required and deduplication_seconds: 86400 (120–604800). The provider must actually implement durable deduplication. Each job has a persisted unique random operation key sent as Idempotency-Key. Retry-enabled actions use the standard attempts, delay and backoff mapping. Compilation checks the nominal timeout/delay budget against the provider window. Retries are supported only without bearer credentials; ordinary bearer integrations without retries are supported. Only allowlisted connection failures and HTTP 429/503 qualify. Replay preserves the exact body/key and fences the original deadline, record version, current authority, revision and lease. A changed record or expired deadline stops replay. A response read failure after 2xx is not a retry candidate. Provider deduplication and clock assumptions require external qualification.

## Operator reconciliation

Use turtle job uncertain, turtle job inspect ID and turtle job resolve ID --outcome failed|succeeded only after independently verifying the provider outcome and ensuring no original worker can still transmit. Resolution is a separate one-time attestation; it removes the retained snapshot and unresolved status. It never resends, fabricates a success receipt, modifies records or resumes a workflow. Even externally confirmed success leaves the original job failed. Inspection exposes safe metadata including the operation key, not bodies. Restrict to trusted local operators.
