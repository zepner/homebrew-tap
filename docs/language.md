# Turtle language reference

This reference describes the accepted syntax on the development branch. Turtle uses a small, restricted YAML-like language: each file describes one part of the app. It is not a general YAML parser. Use this reference when writing definitions. Run `turtle language --list` for the installed topic index and `turtle language TOPIC` for a focused guide. The installed compiler settles syntax questions; use `turtle validate` before activation. Companion guides are embedded in the executable, not separate application files.

## Source files

Use typed filenames: entity.NAME.yaml, action.NAME.yaml, trigger.NAME.yaml, workflow.NAME.yaml, view.NAME.yaml, form.NAME.yaml, page.NAME.yaml, role.NAME.yaml, menu.main.yaml, auth.default.yaml. Optional capabilities use secret.NAME.yaml, integration.NAME.yaml, schedule.NAME.yaml, webhook.NAME.yaml, notification.NAME.yaml, notification_provider.NAME.yaml and message.NAME.txt. Calendar schedule at values use their documented quoted syntax as a specific exception to the ordinary scalar grammar. Custom Go handlers use handler.NAME.yaml and handler.NAME.go; custom templates use template.page.NAME.html, template.view.NAME.html or template.form.NAME.html. Names are lowercase ASCII letters followed by lowercase letters, digits or underscores, at most 48 characters. File location is organizational; identity comes from the filename. Definitions are discovered recursively, excluding hidden directories. Duplicate identities and unsupported YAML files fail compilation. Use unquoted scalars, two-space indentation for nested mappings/lists, blank lines and full-line # comments. Do not use inline comments, anchors, aliases, flow lists, arbitrary YAML objects or quoted scalar syntax. At least one entity is required.

## 1. Entities and relationships

entity.note.yaml:

```yaml
title: string!
body: text
owner: ref(user)!
archived: boolean = false
reviewed: boolean = false
processed: boolean = false
priority: integer = 1
```

Field types: string, text, boolean, integer, decimal, enum, date, datetime, email, url, json, file, ref(ENTITY), ref(ENTITY)[].

Dates represent calendar days without time or timezone, use YYYY-MM-DD (years 0001–9999), and have native date inputs. Optional dates can be cleared on update with an empty value; omit them on create. Date fields support the dynamic default today, resolved on creation in the runtime host timezone. Forms prepopulate the resolved day; explicit dates win. Changing or removing a date default does not modify existing records. Adding a required date field to populated entities still requires explicit migration; optional new date fields are not backfilled.

An exclamation mark immediately after the type makes a field required. Defaults are supported for boolean literals true/false, signed integer literals with at most nine digits (excluding the sign), exact decimal literals (see Fields (`turtle language fields`)), today for dates and now for datetimes. Enums use expanded options and default metadata; see Fields (`turtle language fields`).

Reference targets must resolve. ref(ENTITY) is a single reference; ref(ENTITY)[] is a collection of unique record IDs. Optional collections default to empty; required collections must contain at least one record. Collections use native multi-select forms.

id, created_at and updated_at are reserved implicit record properties. Only id is available as an implicit view field. Entity declarations must contain at least one field. No general-purpose lists or arbitrary custom constraint code.

An optional reserved _unique section lists comma-separated groups of one to eight integer, boolean, date or single-reference fields using two-space-indented list items (for example, - habit, day). Field and group order are normalized; duplicate groups or fields are rejected. A group is enforced only when all values are present and non-null.

Uniqueness is global within the entity type, not implicitly owner-scoped. PostgreSQL enforces derived unique keys on projection writes; collisions roll back the complete mutation. Reconciliation validates existing records atomically, and removing a declaration removes only the derived constraint, not data. Text and reference collections are not supported in unique keys in this increment.

Optional expanded fields use exactly two-space-indented type, label, format, required, min, max, min_length and max_length keys as applicable. See Fields (`turtle language fields`) for constraint rules. Type uses the same compact type, required marker and default grammar.

Label is a nonempty unquoted presentation string. Forms and views inherit it; absent labels are derived from field names. Related view headings retain the relationship prefix and use declared labels when available. Labels and formatters affect the compiled registry hash but do not change physical field storage.

Native view presentation supports yes_no and checkbox for booleans, short_date and long_date for dates (English month names), number for integers (comma grouping), and label for single references. Reference labels derive from target name, then title, then #ID; unreadable targets remain blank. Related field paths inherit terminal field formatters. Raw query output, forms, sorting, filters and action preconditions remain unchanged.

Native CRUD and relationships are derived. Optional additive fields and supported default backfills reconcile transactionally; removals and incompatible changes are rejected, not automatically migrated.

## 2. Actions

action.archive_note.yaml:

```yaml
entity: note
requires:
  archived: false
set:
  archived: true
```

entity and either a nonempty set mapping or a handler are required for existing-record actions.

Optional label supplies human-facing button text wherever the action is exposed; the action name remains its execution identity. requires is optional. Both mappings accept only existing boolean, integer and enum fields with matching literals.

Native views derive per-record action visibility from existing preconditions and advisory capability checks. Required state fields are fetched internally without adding visible columns. Missing or null state hides the action. Visibility is advisory; preconditions and authorization remain enforced transactionally on submission.

Preconditions are checked before mutation; all assignments apply atomically with projection and event updates.

Native set/requires literals are limited to booleans, integers and enum options. See Actions (`turtle language actions`) for custom Go handlers and creation inputs. Direct cross-entity updates support a related mapping keyed by single-record reference fields, each containing a nonempty set mapping of boolean, integer or enum literals. See Actions (`turtle language actions`) for transactional and permission guarantees. Arbitrary expressions are not supported.

## 3. Triggers

trigger.note_archived.yaml:

```yaml
on: action.archive_note.completed
run: note_processing
```

Both keys required. Source must be a defined custom action completion event. Target must be a custom action or workflow on the same entity. Cycles are rejected, including those traversing workflow steps.

New or changed trigger activation starts after the existing event boundary. Worker delivery uses durable receipts and inherits the event's actor when authentication is enabled. Native entity events exist in storage but cannot yet be subscribed to by this grammar.

## 4. Workflows

workflow.note_processing.yaml:

```yaml
steps:
  - review_note
  - process_note
```

Define the referenced actions:

action.review_note.yaml:

```yaml
entity: note
requires:
  archived: true
set:
  reviewed: true
```

action.process_note.yaml:

```yaml
entity: note
requires:
  reviewed: true
set:
  processed: true
```

A workflow needs at least one defined custom action; all steps target one entity. Names cannot collide with action names. Sequential execution uses a stored step snapshot and a receipt per completed step. Resume continues from stored progress.

Queue, wait and named output bindings are supported; see Workflows (`turtle language workflows`) for syntax, retry policy and result passing. No parallel groups, nested workflows, conditional steps or whole-workflow atomic transactions. Separate schedule declarations can invoke supported actions. Authenticated workflow start and each step have separate permission checks.

## 5. Views

view.my_notes.yaml:

```yaml
entity: note
fields:
  - id
  - title
  - owner.username
  - archived
where: not archived
sort: priority desc
display: table
actions:
  - archive_note
links:
  - page.edit_note
```

entity and a nonempty fields list required.

Optional title sets the block heading and empty sets the no-results message (including detail views); neither affects query behavior or replaces error messages. Field paths are direct or one-hop reference paths.

Optional where accepts a scalar condition expression or a two-space-indented list of conditions combined with AND. Boolean shorthand FIELD and not FIELD are supported. Boolean comparisons use == or != with true/false. Enum comparisons use == or != with declared option identifiers. Integer, decimal, date and datetime comparisons use ==, !=, <, <=, >, >= with typed literals; date operands are YYYY-MM-DD or today; datetime operands are explicit-offset RFC3339 timestamps with up to six fractional digits. Today resolves once per generated query using the Go runtime host's local timezone, independently of the database container. Logical operators not, and, or have descending precedence; parentheses override precedence. Missing values remain unknown under negation and SQL three-valued logic; only true selects a row.

The special record-context predicate id == context.id must remain an exact standalone scalar, not a compound expression or list item.

Direct reference collections support FIELD contains positive-ID or FIELD contains context.id. Direct single references support FIELD == context.id and FIELD != context.id. These predicates may be combined with ordinary conditions and logical operators. All contextual predicates in a view must resolve to the same target entity; missing, wrong-type, nonexistent or unauthorized context cannot select records, even under negation.

Optional sort is FIELD asc or FIELD desc; reference collections cannot be sorted. display defaults to table; detail requires id == context.id.

actions are unique defined same-entity existing-record actions. A view may opt into polling with refresh: live, and list workflow.NAME.status as a read-only execution status field. links are unique page references requiring compatible same-entity record context. Context pages receive ?id=ID.

Views are read-only, capped at 1000 rows when pagination is disabled; no arbitrary SQL, or string comparisons. Related reads, including condition and sort paths, are subject to authorization. A user must have appropriate user.read access for owner.username; omit that field if unnecessary.

## 6. Forms

form.new_note.yaml:

```yaml
action: note.create
fields:
  - title
  - body
redirect: page.notes
```

form.edit_note.yaml:

```yaml
action: note.update
fields:
  - title
  - body
redirect: page.notes
```

Forms support native ENTITY.create, ENTITY.update and named creation actions (see Creation actions below).

Optional title and submit_label customize the block heading and submit button. All presentation strings are nonempty unquoted scalars; omitted metadata retains generated labels or existing defaults. Nonempty unique list of existing fields required.

Create must expose every required field lacking a default, except a ref(user) owner derived when all roles granting create scope it to the same owner field. Trusted CLI callers must supply required owner explicitly.

Update forms require record context. Create forms may declare a two-space-indented defaults mapping of exposed single-reference fields to context.id. All such fields must target the same entity, which becomes the form context.

Browser forms validate the typed context and its read permission, preselect it from authorized reference choices, and use it on omitted submission fields. Explicit selections override the default, including clearing optional references. The create transaction rechecks context existence and authorization.

CLI form submission has no page context and requires explicit values for these fields. Contextual defaults are not supported on update forms.

Optional redirect references an existing page without record context. No arbitrary update-handler forms, widget overrides or direct workflow initiation.

## 7. Pages

page.notes.yaml:

```yaml
path: /notes
title: Notes
blocks:
  - form.new_note
  - view.my_notes
```

page.edit_note.yaml:

```yaml
path: /edit_note
title: Edit note
blocks:
  - form.edit_note
```

path defaults to /NAME; title defaults to NAME.

A contextual page may set title to context.FIELD, where FIELD is a direct string or text field on its derived context entity. The runtime resolves the title through a scoped read of the context record; it supplies both the heading and document title. Missing, unreadable, blank or unavailable titles fall back to the humanized page name. Links to contextual pages use that static page name rather than the expression. No interpolation or arbitrary title expressions are supported.

Static paths contain slash-separated alphanumeric, underscore or hyphen segments, or root /. Unique paths, nonempty unique ordered blocks. Blocks reference defined form.NAME or view.NAME.

All record-context blocks on one page must derive the same context entity, which may differ from the entity listed by a contextual view. A project detail view can therefore share a page with a task view filtered by project == context.id. /login, /logout and /uli reserved when auth enabled. No dynamic path parameters, layout declarations or custom blocks.

## 8. Menu

menu.main.yaml:

```yaml
- page.notes
```

One main menu; unique existing context-free pages in order. No nested menus or record-context links. UI visibility does not grant authority.

## 9. Authentication

auth.default.yaml:

```yaml
providers:
  - password
```

Only password provider supported. Authentication derives native user entity fields username (required string), email (required string), active (boolean default true). An optional entity.user.yaml extends user with custom fields; native fields, password and password_hash cannot be redefined.

Password credentials, sessions and one-time login links are separate from entity data. Native login, logout and developer-login screens share a theme.

The trusted operator command turtle uli --user=NAME or --id=ID issues a five-minute, single-use local URL; no additional provider declaration is needed. Confirmation checks the active account and consumes the token atomically with session creation. Successful sign-in selects the first main-menu page visible under the existing capabilities, or a fallback screen. This does not grant authority or introduce page-level authorization.

Anonymous application GET requests redirect to sign-in; an empty identity registry displays first-run CLI provisioning instructions. Anonymous mutations are rejected and authenticated users without access to a page receive a forbidden response. Local development only; external providers, password reset and production security hardening are not implemented.

## 10. Roles

role.note_member.yaml:

```yaml
allow:
  - note.create
  - note.read
  - note.list
  - note.update
  - archive_note
  - review_note
  - process_note
  - workflow.note_processing.start
  - user.read
where:
  note: owner == actor.id
```

Roles require authentication. allow lists exact capabilities, no wildcards. Native capabilities: ENTITY.create/read/list/update/delete (managed user permits only read/list via native operations), custom action names, workflow.NAME.start.

Optional where maps entity to a single ownership predicate FIELD == actor.id, where FIELD is ref(user). Scope applies to record operations, including automation. No arbitrary policy expressions, tenant predicates or field-level permissions.

Assign roles explicitly through trusted CLI; declaration does not assign authority. Read/list permissions on user can expose account metadata; prefer not granting them unless necessary. The example above grants user.read solely to support owner.username in the example view; remove both together for a more restrictive example.

## Compile and run

From the application directory, run turtle build . /tmp/notes.turtle to validate and package source, turtle dev --watch to reconcile/start local application and worker, and turtle studio to inspect the graph. The examples above illustrate the grammar. A closely related, more restrictive standalone fixture is available in examples/notes and has been compiled and exercised in a browser. Authentication requires provisioning a user and assigning its role before using protected pages. Consult the CLI for supported user commands. Keep application data separate from the source package.

## Not implemented

The broader architecture documents discuss proposed external module runtime, general expressions, custom field widgets, external identity providers, public write APIs, richer layouts and deployment automation. Separate scheduling, signed inbound webhooks and system-only email notification declarations are implemented; use `turtle language scheduling`, `turtle language webhooks` and `turtle language notifications`. They do not imply arbitrary trigger sources or public production ingress. Do not generate these declarations as if the current compiler accepted them. Use the installed compiler to settle syntax ambiguities.

## Runtime presentation boundary

The native HTTP runtime resolves a page into an internal structured model before rendering HTML. View records carry only declared fields, raw JSON values and formatted display values, plus per-record action availability. Form fields carry logical types, typed values and authorized choices. Rendering is a query-free adapter; errors do not expose partial block data. The internal model supports read-only JSON and custom HTML templates as described below; it is not a public write API.

### JSON page representation (version 1)

Application page routes support read-only GET with Accept: application/json. The default remains HTML; quality weights and wildcards are respected, and unsupported media ranges receive 406. The JSON envelope contains version: 1 and page, or a classified error for request-level failures.

Page blocks expose only declared fields, typed raw values, display values, resolved form values and choices, available row actions and permitted navigation links. Failed blocks expose a classified error, not partial values. Sibling blocks remain usable. Requested context IDs describe the request, not proof of record access. Record IDs are strings when needed for actions or links; raw field integers and references are JSON numbers.

The contract does not expose session tokens, CSRF tokens, internal query columns or raw database diagnostics.

Authentication uses the existing session cookie; anonymous JSON page requests receive 401, forbidden pages 403, and JSON requests other than GET 405. Login, logout and developer login remain HTML endpoints. Existing HTML form submissions are unchanged. No separate API declarations, JSON mutations, bearer authentication or CORS are introduced. Responses vary by Accept and Cookie and are not cacheable.

Native application pages permit same-origin connections via Content Security Policy connect-src 'self', including browser fetch requests for the JSON representation. Other CSP restrictions remain unchanged. Authentication screens retain their stricter policy.

### Optional HTML templates

Flat typed source filenames template.page.NAME.html, template.view.NAME.html and template.form.NAME.html are discovered recursively by identity.

A page, view or form may set template: NAME; the compiler validates the matching type, rejects duplicate identities and parses Go html/template syntax. Template contents are packaged and included in the registry hash so watch detects changes. The JSON representation is unaffected.

Page templates own the content, visible heading and styling within the unbranded main shell (native navigation, if declared, remains outside it) and receive the resolved page model; render_block "view.NAME" renders an already resolved declared block (a unique bare name is also accepted). Unauthorized omitted blocks render nothing.

View and form templates replace their native block markup and receive the resolved block. render_native renders the original block, and view templates may call render_actions . or render_links . for a record within range .Records. These helpers preserve the native submission controls and HTML escaping. A form template may wrap its native form using render_native.

No database access or arbitrary Go functions are exposed. Missing template keys use the native renderer. Failed custom renders fall back to native markup and record a classified diagnostic. Templates are trusted local source, not sandboxed user input. Independent block definitions and template.block.NAME.html are deferred. No layout declaration is introduced.

### Application-owned Go handlers

An action may use handler: NAME instead of set. Create handler.NAME.yaml with entity, reads and writes, and handler.NAME.go with package main and func Handle(p Params) (Result,error). Run turtle generate handler NAME to obtain a documented stub. The runtime builds the source using a local Go toolchain and standard library. The generated parameter bag contains declared scalar inputs, actor and action information. Return proposed changes; the runtime validates and commits them using its native version-checked mutation path. Handlers can be ordinary actions, workflow steps, queued jobs or direct trigger targets. They support boolean, integer, string and text fields. Execution is trusted local code, not a sandbox. Compilation and execution share a 45-second deadline; stdout is limited to 64 KiB. See Actions (`turtle language actions`) and Workflows (`turtle language workflows`) for guarantees and limitations.

Optional `dependencies:` lists direct capability names. Names must be unique and known to the trusted catalog. An explicitly empty list is rejected; omit the key when no dependencies are needed. The default CLI catalog includes http, secrets, files, scheduler, webhooks and notifications. Handler dependency metadata does not inject executable interfaces; unsupported executable handler dependencies fail closed.

### Handler scaffolding

Declare handler.NAME.yaml first, then run `turtle generate handler NAME` from the application root. Turtle validates the contract and generates handler.NAME.go alongside the declaration, with parameter documentation derived from the entity fields, read/write contract and current bridge protocol. The initial stub deliberately returns an error until implemented.

Existing source is never overwritten by generation. `turtle generate handler NAME --refresh` replaces only the single marked generated parameter comment region, preserving the surrounding source. Unmarked or ambiguous regions are rejected; existing unmarked files require manually adding markers or adopting the example comments. Refresh is explicit; it does not modify business logic or execute the handler. No database access is needed. The Go toolchain is required only for handler execution, not scaffolding.

### Compiled handler cache

The local runtime now reuses successfully compiled executables in the user's OS cache directory under turtleshell/handlers/v1. Cache identity incorporates immutable source, generated bridge, Go version/path, effective Go environment, host target and cache format. Changes select a new binary automatically. Compilation uses a private staging directory and atomic publication; failed builds do not publish an executable. Concurrent cold misses may compile redundantly.

Every invocation still receives a fresh authorized snapshot and runs in a fresh temporary working directory; results are never cached. The cache is disposable and is not a security sandbox. Old entries are not automatically pruned yet; delete the handler cache while Turtle is stopped to reclaim disk space. A local Go toolchain is still required for cache lookup and compilation.

### Handler-backed workflow steps

Ordinary same-entity workflow steps may reference handler-backed actions. Compiled actions carry a handler revision derived from the declaration and source. Persisted workflow steps bind that revision and the full action definition; resuming requires the matching currently installed definition. If source or contract changes, an unfinished older step fails closed rather than executing new code. Restore and reconcile the original definition to resume.

The worker rechecks persisted actor, current step, capability, scope, installed registry and record version across snapshot and commit.

A successful proposal uses the native transaction to persist the mutation, completion event, step receipt and progress together. Concurrent attempts can calculate more than once, but only one can commit; external side effects remain unsupported. Triggers may directly target matching handler-backed actions or start workflows containing handlers. No new workflow syntax or schema is required.

### Direct handler trigger targets

A trigger may now target a handler-backed action directly. The installed activation binds the action and handler revision. The worker resolves matching installed code, verifies event identity, entity, activation boundary, durable actor and capability, and loads only authorized declared fields.

Commit repeats the guards and version check; mutation, completion event and delivery receipt are atomic.

Replayed delivered events return already_delivered without calculation when the matching handler is available. Competing deliveries may calculate more than once but cannot commit twice. Existing trigger retry behavior applies; external side effects remain unsupported. No new syntax or database schema.

## Creation actions (implemented)

An action may declare `operation: create`, an `inputs:` list of entity fields, and optional fixed boolean/integer/enum `set:` assignments.

Inputs and assignments must be disjoint. Required fields without defaults must be covered. Native persistence validates values and constraints; the initial record and `action.NAME.completed` event commit together at version 1. Forms may target this action by name and expose only its inputs; the compiler derives their entity metadata. `turtle run NAME --field=value` and `turtle form NAME --submit --field=value` share the creation path.

Authenticated submissions require the named action capability and apply its ownership scope, reference permissions and session provenance; no implicit native create grant is required.

Creation actions can be trigger sources but cannot yet be workflow steps, trigger targets, existing-record view actions, or custom handlers. Workflows are independently connected through triggers; their failure does not undo a successfully committed creation.

### Static application assets

The optional application-root `assets/` directory contains public CSS, JavaScript and images. Templates explicitly link `/assets/...`; no YAML property or automatic loading is needed. The compiler includes supported regular files in the package and hash, and `/assets` is reserved. Use `turtle language rendering` for limits and security semantics. A custom page template provides its visible heading, layout and style; the native renderer is an unbranded fallback.

## View pagination

Add `page_size: 20` to a list view to display 20 records at a time. Sizes from 1 to 100 are supported. Without page_size the existing 1,000-row cap remains. Detail views cannot be paginated.

Native views show Previous and Next links and the current page number. Each view has its own URL parameter, for example `?page_tasks=2` for view.tasks. Other query parameters, including the context ID, are preserved. Custom view templates can use `.Pagination.Page`, `.Pagination.Previous` and `.Pagination.Next` to render their own links, or render_native for native controls. JSON blocks include an optional pagination object with page, page_size, previous and next. Live refresh uses the current URL.

Use `turtle view tasks --page=2` for trusted CLI reads of a context-free view. Pages are numbered 1 through 10000. The database filters by permission and conditions before applying the limit and offset. Record ID breaks sort ties. The browser fetches one extra authorized row to detect a next page, without showing that extra row. No total-count query is needed. Offset pagination does not freeze a snapshot across requests; inserts, deletions or sort changes can move records between pages.

## Parameterized views

A view may declare a named input mapping. This lets an application supply values without changing query logic.

```yaml
entity: task
inputs:
  keyword: string
fields:
  - title
where: title contains input.keyword
page_size: 20
```

Inputs support string, integer, decimal, boolean, date, enum, datetime, email and url, with an optional ! required marker. Each declared input must be used in a condition. Strings support equality, inequality and case-insensitive literal substring matching (contains); numeric/date/datetime comparisons use existing operators and booleans and enums use equality/inequality. Enum inputs must match options of every compared field. Email and URL equality/inequality require matching semantic inputs; contains accepts a string input. Exact semantic comparisons preserve case. Missing optional inputs evaluate to unknown, not a removed condition. An explicit empty string matches all non-null text for contains. Required missing or invalid values fail before querying. Text is limited to 4096 UTF-8 bytes; up to 16 inputs per view.

For view.tasks use URL parameter input_tasks.keyword, or turtle view tasks --input.keyword=example. The application owns the input UI; use a template with a GET form. Pagination preserves input parameters. Input values are bound separately from parsed conditions, never interpreted as query syntax. Permissions apply before filtering and pagination. There is no search index, ranking or full-text search engine in core.

## Aggregate views

An aggregate view summarizes matching records instead of returning individual records. For example:

```yaml
entity: task
where: completed
aggregate:
  total: count(id)
  average_priority: avg(priority)
```

Without group_by, the result is one row (count is zero when no records match; other aggregates return null). With group_by, each distinct combination of values produces a row:

```yaml
entity: expense
group_by:
  - category
aggregate:
  total: sum(amount)
  quantity: count(id)
sort: total desc
page_size: 20
```

Count counts non-null scalar values; count(id) counts records. Sum, avg, min and max accept direct integer and decimal fields. Grouping accepts direct string, text, integer, decimal, boolean, date, enum, datetime, email and url fields, including null as its own group. Up to four group fields and sixteen aggregate aliases. Alias names must be unique and must not duplicate group names. Columns appear in group order followed by aliases alphabetically. No fields, record actions, links or detail display on aggregate views. Only grouped views can sort or paginate. Group ordering provides stable tie-breakers. Numeric results are JSON numbers; averages use PostgreSQL numeric precision. Templates receive ordinary resolved columns and rows, without record IDs. Permissions and existing conditions (including inputs) filter source records before aggregation. No SQL expressions, relation aggregates, charting or reporting engine is introduced.

## Parameterized update actions (development branch)

A native named update action can declare required typed parameters as an inputs mapping. Unlike creation actions, which list input field names, update parameters have explicit types and can have names different from the fields they change.

```yaml
entity: task
inputs:
  due: date!
requires:
  completed: false
set:
  due_date: input.due
```

Invoke with `turtle run reschedule_task --id=1 --input.due=2027-01-15`. Supported parameter types are string!, integer!, decimal!, boolean!, date!, enum!, datetime!, email!, url! and json!. All parameters must be used in assignments and provided at invocation. String parameters may also target text fields. Enum parameters must match every destination's options; contextual forms derive their common choices. The existing field constraints and transactional mutation checks still apply. Values are data, not expressions. Synchronous CLI invocation and contextual forms are supported. Row actions, workflow steps, trigger targets and handler parameters are not supported yet; a parameterized action can still emit its normal completion event and serve as a trigger source. No database schema change.

### Forms for parameterized actions

```yaml
# form.reschedule.yaml
action: reschedule_task
submit_label: Reschedule
fields:
  - due
```

List every required parameter once, using the parameter name rather than the destination field. Turtle derives the input types from the action. When a parameter feeds one field, its bounds and length constraints are reflected in the form; all destination constraints are enforced during binding regardless. Parameters start blank. The page supplies the record context through its id query parameter. Link to that page from a normal view using links. The browser requires record read and named action permission, not generic update permission. A successful submission uses the normal action transaction and completion event. Contextual defaults are not supported on these forms. CLI inspection uses turtle form reschedule; submission uses turtle form reschedule --submit 1 --due=2027-01-15. CLI is trusted operator execution. JSON page output remains read-only.
