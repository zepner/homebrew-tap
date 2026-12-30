# First task application

This example shows how a small application can be described with five files. Use a fresh directory created by `turtle new tasks`; add or replace the starter definition with the contents shown here (only in the fresh example). Keep the generated AGENTS.md and TURTLE.md.

| File | Purpose |
| --- | --- |
| [entity.task.yaml](entity.task.yaml) | Task data and defaults |
| [action.complete_task.yaml](action.complete_task.yaml) | Named state transition |
| [form.new_task.yaml](form.new_task.yaml) | Create a task |
| [view.tasks.yaml](view.tasks.yaml) | List tasks and expose completion |
| [page.tasks.yaml](page.tasks.yaml) | Compose form and view |

Run `turtle validate` and `turtle build . /tmp/tasks.turtle` from the application directory. With Docker running, use `turtle dev --watch` and open http://127.0.0.1:8080. Create a task, then complete it. Use `turtle record list task` and `turtle trace task ID --graph` (substitute the actual ID) to inspect persisted behavior. This is a documented starter pattern, not a separate public-example runtime qualification. It is unauthenticated and for trusted local development only.
