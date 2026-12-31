# Actions

An action is a named operation that changes application data. It gives the change a recognizable name, a permission and a completion event. Use ordinary CRUD for simple editing and named actions for business operations.

## Literal action

```yaml
# action.complete_task.yaml
entity: task
requires:
  completed: false
set:
  completed: true
```

The record must already exist. The requires mapping is a business precondition: the task must be incomplete. It does not grant permission. Both requires and set accept boolean, integer and enum literals for existing fields.

Run `turtle run complete_task --id=42` using an actual task ID, or expose the action in a view.

## Creation action

```yaml
# action.submit_task.yaml
entity: task
operation: create
inputs:
  - title
set:
  completed: false
```

The caller supplies the listed inputs; the fixed values cannot be overridden. A creation action creates a record and its completion event together. A form can target it by name. It may start automation through a separate trigger. Creation actions cannot be existing-record actions, handler actions or workflow steps.

## Custom Go handler

For a calculation, use handler instead of set:

```yaml
# action.increase_priority.yaml
entity: task
handler: increase_priority
```

```yaml
# handler.increase_priority.yaml
entity: task
reads:
  - priority
writes:
  - priority
```

Run `turtle generate handler increase_priority` and implement the generated Go file. The input contains only declared fields, actor and action information. Return proposed field changes. Turtle validates types, scope, preconditions and record version before applying them.

Handlers may read/write boolean, integer, string and text fields. Text results must be valid non-null JSON strings, no NUL characters, at most 16 KiB per decoded value. They require a local Go toolchain and are trusted code, not a security sandbox.

## Execution guarantees

The runtime checks authority before reading protected input and again before writing. A handler proposal is rejected if another operation changed the record in the meantime. Successful mutation, projection and events commit together. Workflow/job/trigger receipts also commit with the mutation. A handler can calculate twice under concurrency, so do not assume external side effects happen exactly once.

Queued actions can declare a bounded retry policy; see workflows (`turtle language workflows`). Direct actions do not automatically retry stale proposals. Use the full reference (`turtle language`) for grammar and handler demo (source-checkout example: `examples/handler-demo/README.md`, not bundled) for a runnable example.

## Cross-entity update action

```yaml
entity: task
requires:
  completed: false
set:
  completed: true
related:
  project:
    set:
      needs_review: true
```

Each related key is a direct single-record reference field on the primary entity.
Assignments must be boolean, integer or enum literals matching target fields and
constraints. A related record must exist at invocation. Same-entity-type
targets, reference collections, duplicate target records, multi-hop paths,
creation, handlers, parameters and retry policies are not supported.

The existing transaction advisory lock serializes mutations. Primary
preconditions, all writes, projections, independent version increments
and entity.updated events share one transaction. Only the primary record emits
action.NAME.completed, after every write succeeds. A failure rolls back all
record mutations and outbox rows. The returned document is the primary record.

Authenticated direct execution requires the named action grant and primary
record scope, plus ENTITY.update and its scope for each related record.
Native row actions and trusted CLI invocation are supported. Related actions
can emit trigger source events but cannot be workflow steps or trigger targets.
See task planner (source-checkout example: `examples/action-parameters/README.md`, not bundled).

Decimal values can be assigned through a required decimal! parameter on a synchronous native update action. See Fields (`turtle language fields`) for precision and constraints. Fixed decimal action literals, preconditions and related decimal assignments are not yet supported.

Enum membership does not itself enforce a transition graph. Use named actions with requires and set mappings for transitions; withhold generic update permission when direct changes must be prohibited. The source-checkout example `examples/task-lifecycle` is not bundled.

Datetime values can be assigned through required datetime! parameters on synchronous native update actions. Inputs normalize to UTC before mutation. Fixed datetime literals and datetime preconditions remain unsupported. See Fields (`turtle language fields`) and appointments (source-checkout example: `examples/appointments/README.md`, not bundled).

Email and URL values can be assigned through matching required email! and url! parameters on synchronous native update actions. Values are validated without normalization. Fixed semantic text literals and preconditions are deferred. See contact directory (source-checkout example: `examples/contact-directory/README.md`, not bundled).

JSON values can be assigned through required json! parameters on synchronous native update actions. Values replace the whole JSON field; fixed literals, JSON preconditions and partial updates are deferred. See service analysis (source-checkout example: `examples/service-analysis/README.md`, not bundled).
