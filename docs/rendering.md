# Rendering: views, forms and templates

A view reads data. A form collects input and submits an operation. A page puts these blocks together at a URL. Turtle resolves the data first, then renders it. Templates do not query the database.

## Native rendering

A page can list form and view blocks in order. Turtle provides neutral HTML controls and tables automatically. A failed block shows an error without exposing incomplete data; other blocks may remain usable.

## Customize the design

Use template.page.NAME.html, template.view.NAME.html or template.form.NAME.html and set template: NAME in the matching declaration.

A page template is a fragment inside the native main element, not a complete HTML document. It owns the visible heading and layout. Use the helper `{{render_block "view.tasks"}}` to place a declared resolved block. The native navigation stays outside the page fragment. View templates receive resolved records and may use render_actions and render_links for each record. Form templates can wrap the native controls using `{{render_native}}`. Helpers retain the submission controls and escaping.

Custom templates are trusted application source. They use Go html/template, not arbitrary Go code. Rendering errors fall back to native markup and record diagnostics. See the the full reference (`turtle language`) and Bayline (source-checkout example: `examples/service-intake/README.md`, not bundled).

## Public assets

Place CSS, JS and images inside assets/ at the application root. Link them explicitly from templates:

```html
<link rel="stylesheet" href="/assets/css/app.css">
<script src="/assets/js/app.js" defer></script>
<img src="/assets/images/logo.svg" alt="Company logo">
```

Assets are public even in an authenticated app. Do not place secrets or private data there. Supported extensions: css, js, png, jpg, jpeg, gif, webp, avif, svg, ico. Limits: 4 MiB per file, 16 MiB total, 256 files. Only regular files with safe paths are accepted; symlinks and hidden paths are rejected.

Turtle serves compiled assets, not arbitrary files on disk. Same-origin CSS, scripts and images are allowed; custom inline JavaScript is not. No mandatory frontend framework, Node build or CSS processor.

In watch mode, edits limited to template bodies and assets replace the runtime after updating the installed hash, without full database reconciliation.

## Refresh a view automatically

Add refresh: live to a view. While the page is visible, a small browser script polls about every two seconds and replaces changed live-view markup. It does not replace the whole page or standalone forms. Focused or edited controls defer normal replacement; a permission or resolution error removes stale content.

Every refresh checks access again. This is polling, not event streaming. Custom page content outside rendered blocks and contextual titles do not auto-refresh.

## Read JSON instead of HTML

Send Accept: application/json with a GET to a page URL. The response contains version 1 and a page model with declared fields and allowed controls. It uses the same session permissions as HTML. No session tokens or internal query columns are returned. JSON is read-only; there is no public JSON mutation API.

## View pagination

Add `page_size: 20` to a list view to display 20 records at a time. Sizes from 1 to 100 are supported. Without page_size the existing 1,000-row cap remains. Detail views cannot be paginated.

Native views show Previous and Next links and the current page number. Each view has its own URL parameter, for example `?page_tasks=2` for view.tasks. Other query parameters, including the context ID, are preserved. Custom view templates can use `.Pagination.Page`, `.Pagination.Previous` and `.Pagination.Next` to render their own links, or render_native for native controls. JSON blocks include an optional pagination object with page, page_size, previous and next. Live refresh uses the current URL.

Use `turtle view tasks --page=2` for trusted CLI reads of a context-free view. Pages are numbered 1 through 10000. The database filters by permission and conditions before applying the limit and offset. Record ID breaks sort ties. The browser fetches one extra authorized row to detect a next page, without showing that extra row. No total-count query is needed. Offset pagination does not freeze a snapshot across requests; inserts, deletions or sort changes can move records between pages.
