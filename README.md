# TurtleShell

**Build anything. Carry less.**

TurtleShell is a declarative application framework for building observable applications with an AI coding assistant or by hand. Define entities, relationships, actions, triggers, workflows, views, forms and pages in application-owned YAML files. TurtleShell handles the common persistence and execution machinery; custom Go handlers and HTML templates are available where needed.

**Current published developer preview: 0.9.0-rc.1.** Intended for trusted local development, not public production hosting. This public repository contains distribution and developer documentation; you do not need access to the private framework source.

## Install and model an application

Install [Homebrew](https://brew.sh/) and run:

```bash
brew install zepner/tap/turtleshell
turtle version
turtle new myapp
cd myapp
turtle validate
turtle build . /tmp/myapp.turtle
turtle graph
```

No Docker, PostgreSQL server or Go toolchain is required for this basic source-authoring path. The published 0.9.0-rc.1 uses `turtle new DIRECTORY`; do not assume commands from unreleased builds are available.

```text
myapp/
  AGENTS.md           Guidance for AI coding assistants
  TURTLE.md           Language reference bundled with the executable
  entity.task.yaml    Minimal starter model
```

Run `turtle studio --model` and open http://127.0.0.1:8090 to explore the application's architecture without querying the runtime. Use `turtle help`, `turtle language` and `turtle language --list` to discover supported commands and syntax.

## Build with your AI

Open the application directory in your coding assistant and describe the application you want. For example:

> Build me a personal project tracker using TurtleShell. It should help me organize projects, track tasks and see progress. Show me the file structure as we build.

The generated AGENTS.md and TURTLE.md explain the authoring process and accepted syntax. Keep application definitions in your own repository. Validate changes before running them. Do not invent unsupported syntax or recreate the framework's infrastructure in application code.

## Run a working application

For persistent records and runtime execution, install [Docker](https://docs.docker.com/get-docker/) and make sure it is running. From a parent directory, use a fresh application name:

```bash
turtle start firstapp
```

This creates a task application, starts its local database and opens the application and Studio. The app is at http://127.0.0.1:8080 and Studio at http://127.0.0.1:8090. Try creating and completing a task.

To run an existing application from its own directory:

```bash
turtle dev --watch
```

In a second terminal in that same directory, run `turtle studio`. Press Ctrl+C to stop foreground processes; `turtle stop` stops the local database without deleting its volume. Do not move an application directory casually: local database identity is derived from its path.

## Learn the language

| Resource | Purpose |
| --- | --- |
| [Language reference](docs/language.md) | Accepted definitions and syntax |
| [Fields](docs/fields.md) | Types, constraints and relationships |
| [Actions](docs/actions.md) | Named operations and custom behavior |
| [Workflows](docs/workflows.md) | Sequences and durable background work |
| [Scheduling](docs/scheduling.md) | Recurring operations |
| [Webhooks](docs/webhooks.md) | Signed inbound events |
| [Integrations](docs/integrations.md) | Restricted outbound HTTP |
| [Notifications](docs/notifications.md) | System-only notification capability |
| [First task application](examples/tasks/README.md) | Small complete declarative example |

The language, fields, scheduling, webhooks, integrations and notifications references are snapshots of the documents embedded in the published 0.9.0-rc.1 candidate. Some retain historical development-branch wording; the release version and its bundled reference are the applicable boundary. The actions and workflows guides are companion documents from the same candidate, with references to unpublished examples identified. Use the installed executable's validation and help to resolve uncertainty. Report documentation gaps rather than assuming access to implementation source.

## Download without Homebrew

[Download v0.9.0-rc.1](https://github.com/zepner/homebrew-tap/releases/tag/v0.9.0-rc.1) for macOS or Linux, Intel/AMD64 or ARM64. Verify the published SHA256SUMS before extracting and running the matching executable. macOS binaries are ad-hoc signed; Developer ID signing and notarization are not yet available, so Gatekeeper may require explicit approval. Do not bypass security checks for unverified downloads.

Native source-authoring smoke tests passed on all four targets in release CI; Linux AMD64 also passed database runtime smoke. The Intel Mac Homebrew upgrade and formula smoke test passed. Clean-machine installation and broader native runtime qualification remain open.

## Preview boundaries and feedback

The starter is unauthenticated. Keep application, Studio and database on trusted local systems. Use documented authentication and ownership rules for multi-user application experiments. Do not expose the preview publicly. Application-owned Go handlers are trusted code, not a sandbox. Public production support, compatibility guarantees and independent adoption have not been established.

Report installation issues, unsupported requirements or documentation problems in [Issues](https://github.com/zepner/homebrew-tap/issues). Include the executable version, platform, minimal application definitions and observed error, excluding secrets and private data.

**Your idea. Your AI. Your application.**
