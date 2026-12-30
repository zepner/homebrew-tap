# Scheduling (v0.7 developer preview)

Scheduling is an optional capability consumed through schedule.NAME.yaml. It uses the existing worker and native action transaction; no additional daemon or application-wide enable switch is required.

```yaml
# schedule.morning.yaml
every: day
at: "08:00"
timezone: America/Denver
missed: skip
action: finish
actor: system
record: 1
```

Fixed intervals accept every: minute, every: hour, every: N minutes or every: N hours, bounded between one minute and 365 days. They use elapsed UTC time anchored to durable activation and do not accept calendar metadata. Calendar schedules include hourly at: ":30", daily, weekly and monthly. Weekly schedules require a lowercase weekday; monthly schedules require day: 1 through day: 31. Timezones must be explicit IANA zones or UTC, never Local. Nonexistent local minutes and absent month days are skipped; repeated local minutes produce two distinct UTC occurrences. Calendar search is bounded to 370 days, with supported UTC years 1970–2099.

The target is one existing record identified by a positive signed 64-bit ID and a native literal update action without parameters, related mutations, handlers or external integrations. The missed policy is required: skip ignores occurrences strictly before the worker's recovery boundary; latest coalesces outstanding occurrences to the most recent due instant. During a live session skip processes outstanding live occurrences in order. No cron expressions, query fan-out or parameter mapping.

## Authority and execution

Use actor: system only in unauthenticated applications, or actor: user:42 (an existing positive user ID) in authenticated applications. Trusted source deployment selects the actor; each mutation rechecks current identity, grants, record scope and installed registry. No browser session or service principal grant is stored.

Reconciliation preserves an unchanged generation, activation and cursor. Editing the schedule or its action snapshot retires the generation and creates a new one. Removing a declaration retires it without deleting historical rows. Reintroducing a name creates another generation.

A successful mutation, event, unique generation/UTC occurrence receipt and cursor advance commit together. Repeated committed occurrences do not mutate again. Failed mutations roll back and retain classified failure evidence, attempt count and retry time. Backoff begins at five seconds, doubles and caps at five minutes; there is no terminal attempt limit. Latest may select a newer occurrence.

## Worker recovery

Only one live scheduler owner per application holds a PostgreSQL session advisory lock. Competitors may process unrelated jobs. Acquisition establishes a database-clock recovery boundary; every scheduler transaction fences backend PID and start timestamp under the registry lock. Losing ownership stops the affected worker. One-shot workers establish a new recovery boundary each time.

Studio Schedules displays source-derived timing, durable generations, receipts and failures. Next occurrence is calculated from the cursor, not a guarantee of dispatch time. See the scheduling reference application and release readiness for actual PostgreSQL, CLI and browser acceptance.

Trusted local development only; calendar search performance and distributed production deployment are not qualified.
