# Turtle Shell
**Build anything. Carry less.** · #TurtlePower

Imagine taking an idea and turning it into a working application while understanding more about how software works with every step.

That's the experience of building in Turtle.

Working alongside your favorite AI, you can bring your ideas to life without getting buried in technical complexity. Watch your application take shape, see how its pieces connect, follow processes as they happen, and understand what went wrong when something doesn't work.

Turtle makes the inner workings of your application visible, understandable and accessible.

The more you build, the more you learn. The more you learn, the more ambitious your ideas can become.

**Bring your own AI. Build in Turtle.**

## Start building in Turtle

```bash
brew install zepner/tap/turtleshell && turtle start myapp
```

All you need is [Homebrew](https://brew.sh/) and [Docker](https://docs.docker.com/get-docker/) running. Turtle creates your first working application, starts your local environment and opens Turtle Studio.

Open the new `myapp` directory in your favorite AI coding assistant and describe what you want to build. Turtle includes the instructions your AI needs to get started.

**Your idea. Your AI. Your application.**

[Download Turtle Shell](https://github.com/zepner/homebrew-tap/releases/tag/v0.5.1-dev) for macOS or Linux if you prefer a standalone executable.

## What happens next?

Your application opens at http://127.0.0.1:8080 and Turtle Studio at http://127.0.0.1:8090. Try creating a task and marking it complete. In Studio, explore how the application's definitions connect and observe its recorded activity.

In your AI coding assistant, open the new application folder and try:

> Read AGENTS.md and TURTLE.md. Help me build a personal project tracker in Turtle.

Your application updates as its definitions change. Keep the terminal running while you build. Press Ctrl+C to stop the application and Studio; your records remain in the local database.

To return to the same project, run:

```bash
cd myapp
turtle dev --watch
```

In another terminal, from the same project directory, run `turtle studio`.

## Developer preview

Turtle Shell 0.5.1-dev is an experimental release for trusted local development only. Do not expose the application or Studio to untrusted networks. The starter application is intentionally unauthenticated.

The Intel Mac installation and Homebrew smoke test have passed. Apple Silicon and Linux binaries are available, but their runtime verification is still pending.

Report installation problems or share feedback in [Issues](https://github.com/zepner/homebrew-tap/issues).

**Build anything. Carry less.**
