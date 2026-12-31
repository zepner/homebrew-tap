# Fields

A field describes one value on a record. Turtle uses its type for storage, validation and native form controls.

```yaml
title:
  type: string!
  label: Task title
  min_length: 1
  max_length: 200
priority:
  type: integer = 1
  min: 1
  max: 5
completed: boolean = false
due: date = today
```

Supported types are string, text, boolean, integer, decimal, enum, date, datetime, email, url, json, file, ref(ENTITY) and ref(ENTITY)[]. Use ! for required values, or required: true in expanded metadata. Boolean, integer and decimal defaults and the date default today are supported. Dates represent calendar days, not timestamps.

Integer and decimal min/max and text min_length/max_length are optional. Integer bounds are canonical integers of at most nine digits; decimal bounds use the decimal literal contract below. Length bounds must be nonnegative. Defaults and literal action assignments must satisfy constraints.

Optional missing values are allowed. An explicit empty string has length zero. PostgreSQL counts Unicode code points; browser length checks count UTF-16 code units. Browser controls help users enter values, but database validation is authoritative. Tightening constraints checks existing records and rejects incompatible changes without rewriting them.

Labels and formatters affect presentation, not physical field storage. See the the full reference (`turtle language`) for supported formatters, references and unique field combinations.

No arbitrary list, custom widget or custom field type syntax yet. The legacy SQL planner does not support all entity features; use turtle dev for reconciliation.

## Decimal

```yaml
amount:
  type: decimal! = 0.10
  min: 0
  max: 999999.99
```

Decimal accepts up to 18 whole digits and 6 fractional digits, an optional
minus sign, and no exponent notation, leading zeros (except zero itself),
NaN or infinity. Excess precision is rejected, never rounded. Go validation
uses exact rational comparison; PostgreSQL uses unrestricted numeric with
explicit range and scale checks in field_decimal. Projections and page JSON
expose JSON numbers; consumers must use decimal-aware parsing to retain full
precision. Native HTML uses text controls with inputmode=decimal and server-side
exact validation. Empty optional updates clear the value; omitted creates use
the declared default. Numeric filters, sort, grouping, count, sum, avg, min,
max and typed synchronous action parameters are supported. Aggregate results
may exceed field precision; PostgreSQL determines average scale.

Additive default backfills and constraint tightening use the existing
transactional reconciliation. Changing an existing field from integer to
decimal requires an explicit migration. Decimal uniqueness declarations,
managed user extensions, custom handlers, fixed action literals, action
preconditions and currency-specific formatting are not supported. Decimal is
not a currency or accounting type.

## Enum

```yaml
status:
  type: enum!
  default: pending
  options:
    - pending
    - in_progress
    - completed
```

Enums require expanded metadata and 1–64 unique identifiers, each matching
the normal lowercase identifier grammar. Defaults use the separate default
property and must be an option. Numeric and length constraints are not
supported. Options preserve declaration order. The selected identifier is
stored in field_text and in the JSON projection as a string. Nullable
enum_options metadata distinguishes enums from ordinary text; database
constraints enforce membership on writes and projections.

Native forms display sentence-case labels in dropdowns; raw values and CLI
output retain the identifiers. Optional empty submissions clear the value.
Adding and reordering options, removing unused options and changing defaults
are metadata changes; existing values and versions are preserved. Removing
an option in use fails reconciliation transactionally. Text/enum conversion
requires explicit migration. Adding a required enum with a default backfills
existing records through the ordinary schema-backfill path.

Equality and inequality filters, lexical sorting, grouping and counts are
supported. Enum parameters derive membership from every compared or assigned
field; parameter forms show the intersection of assignment options. Native
action literals can set or require enum values. Custom option labels,
enum uniqueness, managed user fields and custom Go handler enum fields
are outside the initial contract. The source-checkout example `examples/task-lifecycle` is not bundled.

## Datetime

```yaml
scheduled_at: datetime!
created_on: datetime! = now
reminder_at: datetime
```

Datetime represents an instant. Inputs require RFC3339 with uppercase T and Z or a numeric UTC offset, seconds and up to six fractional digits. Invalid dates, leap seconds, absent offsets and excess precision are rejected. UTC years 0001–9999 are supported. Storage uses field_datetime (timestamptz); projections expose canonical UTC strings, without unnecessary fractional zeros. Original offsets are not retained.

Omitted now defaults use the database transaction timestamp. Empty optional values clear the field. Adding a defaulted field backfills with the reconciliation timestamp, not original creation time. Default changes do not rewrite existing records. Type changes and required additions without defaults to populated entities require explicit migration.

Chronological comparisons, sorting, typed inputs, exact-instant grouping, count and synchronous datetime! action parameters are supported. Native forms accept explicit-offset text, display UTC and defer blank now defaults to the database. Static defaults, bounds, uniqueness, managed user extensions, custom handler datetime fields, fixed action literals, datetime preconditions, arithmetic, dynamic now filters, calendar buckets, named timezone pickers and recurrence are deferred. See examples/appointments.

## Email and URL

```yaml
email: email!
website: url
```

Both types use field_text with separate semantic_text metadata. The Go
runtime and PostgreSQL enforce a shared ASCII syntax contract. Values retain
their original spelling and case; validation does not normalize them.

Email accepts a single dot-atom local part (up to 64 bytes) and a dotted
domain with DNS-style labels, up to 254 bytes total. Display names, quoted
local parts, address lists and internationalized local parts are not supported.

URL accepts lowercase http or https schemes, a DNS-style hostname (including
localhost and IPv4-shaped names), optional numeric port 1–65535, and optional
path, query and fragment. Percent escapes must be hexadecimal. Credentials,
IPv6 literal hosts, unescaped non-ASCII characters, spaces and multiple
fragment delimiters are rejected. Maximum length is 2048 bytes. Neither type
checks DNS, identity, deliverability, reachability or network safety.

Native forms use email and url inputs. Optional empty values remove the
field; missing required values fail. Exact comparisons use the corresponding
typed input and are case-sensitive; contains uses a string input and
case-insensitive literal substring matching. Sorting, grouping, counts and
required synchronous action parameters are supported.

Defaults, extra field constraints, managed user extensions, semantic field
uniqueness and fixed action literals are deferred. Changing between text,
email and url requires explicit migration, even though their physical
storage is shared. Adding optional fields preserves existing record versions.
See examples/contact-directory.

## JSON

```yaml
metadata: json
analysis: json!
```

JSON accepts UTF-8 objects and arrays up to 65,536 submitted bytes. Nested
scalars, null, arrays and objects are allowed; top-level scalars and null
are rejected. Go checks syntax without floating-point decoding; PostgreSQL
also enforces JSONB representability (numeric range, Unicode escapes and
zero code points). The dedicated field_json table uses composite foreign
keys and cascades on record deletion. Projections retain structured values.
JSONB normalizes whitespace, duplicate keys, key ordering and numeric
notation. Use precision-aware clients for large numbers.

Updates replace the entire field; empty optional inputs remove the field,
whereas {} and [] are stored values. Required empty inputs fail. Adding
optional fields preserves record versions; adding required fields to
populated entities or changing types requires explicit migration. Schema
backfill preserves existing JSON. Views can select JSON fields, including
through ordinary reference paths. Required json! action parameters can
replace a JSON field, not clear it. Native forms use textareas, with
precision-preserving indentation when it fits the input limit. HTTP form
bodies have a 256 KiB aggregate URL-encoded limit. A normalized document
larger than the input limit is not editable through the native form.

Defaults, extra constraints, uniqueness, managed user fields, nested path
selection and querying, sorting, grouping, aggregates on JSON fields,
partial updates, custom handler assignments, JSON schema validation and
JSON search indexes are deferred. See examples/service-analysis.

## File

```yaml
report: file!
recording: file
```

A file field associates one immutable binary with a record. Required fields
must have an attachment on creation and cannot be cleared. Native create
and edit forms accept multipart uploads; omitting an upload on edit preserves
the existing association. An optional attachment can be removed explicitly.
The maximum binary size is 10 MiB; filenames are display metadata, not paths.
Multipart requests are limited to 20 MiB plus 256 KiB.

The local adapter publishes a fresh random storage key in .turtle/blobs,
outside the public asset tree. It computes SHA-256 and sniffs MIME type.
PostgreSQL stores immutable file metadata and a single-owner association;
record projections expose only id, filename, content_type and size.
Binary contents, private storage keys and checksums are not exposed in
application projections. Ordinary scalar assignments cannot adopt file IDs.

Binary publication precedes the database transaction. Association, record
version, projection and entity events commit together. Failed or ambiguous
database calls retain the published binary for offline cleanup. A replacement
or record deletion detaches the old object without immediately deleting it.

Downloads resolve the current association using entity read permissions and
record scope in authenticated applications. Native edit forms show download
links; downloads are forced attachments. CLI file operations use trusted
local operator authority and verify downloaded length and checksum.

Run turtle file gc or turtle file gc --dry-run to inspect the inventory.
For reclamation, stop all application and file processes while leaving
PostgreSQL running, then use turtle file gc --apply --offline. A missing
attached binary blocks cleanup; unknown entries are preserved. Back up the
database and binary directory together while offline.

Configurable limits, MIME allowlists, malware scanning, multiple-file fields,
shared attachments, S3 storage, online garbage collection, inline previews,
file defaults, named creation actions with file inputs, ordinary action
parameters, file sorting and managed user attachments are deferred.
See examples/service-records.

## Boolean form values

Required boolean controls accept only true or false. A declared default is preselected on creation; editing uses the stored value. An optional boolean can explicitly be unset: a blank submitted value clears or omits its stored field, while false remains a real value. Omitting the input entirely uses the declared default on creation and preserves the existing value on update. The stored projection omits unset fields. Required blank inputs without a creation default are rejected; required fields cannot be cleared on update.

## Relationship identity and errors

Record IDs are globally unique within one application database, not per entity type. Use the actual ID returned by record creation or a record list. A reference must point to an existing record of the declared target entity; a collection uses an array of such IDs. Missing or wrong-type targets receive the same field-specific unavailable-target diagnostic. Authenticated operations still require reference authority and do not reveal whether inaccessible targets exist. Deleting a referenced record remains blocked by referential integrity.

## Scalar constraint evolution

For ordinary entities, existing boolean, integer and decimal fields may change requiredness and defaults without rewriting records. Tightening requiredness checks every existing record's physical value and current projection; missing or inconsistent values reject activation, even when a new default is declared. Populate missing values explicitly before tightening. Relaxing requiredness preserves records. New defaults affect future creation only; existing-field metadata changes do not increment record versions or emit backfill events. Managed user fields and requiredness changes for other field types retain existing migration restrictions. Field removal and incompatible type changes still require explicit migration.
