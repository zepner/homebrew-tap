# Workflows and background jobs

A workflow is a named sequence of actions. It remembers which steps finished in PostgreSQL, so it can resume after a failure or restart without running already completed steps again.

## Start with a simple sequence

```yaml
# workflow.assess_request.yaml
steps:
  - estimate_request
  - publish_assessment
```

Both actions must exist and operate on the same entity. Run with `turtle run assess_request --id=42`, or define a trigger that starts the workflow when another action completes. Each step commits independently; a later failure does not undo earlier successful steps.

## Queue work and wait for the result

```yaml
steps:
  - queue: estimate_request
  - wait: estimate_request
    as: estimate
  - route_request
  - publish_assessment
```

- An ordinary step runs the action and waits for it to finish.
- A queue step saves a job and advances the workflow. The worker executes the job separately. Preconditions are checked when the job executes.
- A wait step refers to the latest earlier queue of that action in the same workflow. It does not run the action again. If the job is still running, the workflow pauses without holding a worker thread.
- An as binding names a completed step's output. Put it under an ordinary step or wait, not a queue. Names must be unique within the workflow.

If the queued job fails, its wait fails and dependent steps do not execute. If it already finished, the wait can advance immediately. A workflow that queues work without waiting may finish before the job itself.

## Passing results to a later handler

Each completed ordinary step or job saves a JSON object containing changed field values by default. A handler can declare output: true and return an additional _output object (up to 16 KiB) alongside its required field changes. The explicit output replaces the default changed-field object.

A later handler that declares workflow: true receives Params.Workflow when executed inside a workflow or job. It can read earlier authorized results using Params.Workflow.Outputs["estimate"] or Params.Workflow.Steps[index]. Each entry contains Action and raw JSON Output. Indexes start at zero. A wait supplies its result at the wait index. Queued results are not automatically available without a wait.

Direct actions have no workflow context. Output-only actions are not supported. Direct actions and direct triggers do not retain explicit output. Combined indexed and named context is limited to 64 KiB. The runtime checks access to producing actions again at commit.

## Retry selected background failures

```yaml
retry:
  attempts: 3
  delay: 5s
  backoff: exponential
```

Put this mapping in the queued action's definition. Attempts includes the initial attempt (1–10); delay is whole seconds from 1s to 1h; backoff is fixed or exponential. Only transaction conflicts and stale-record failures automatically retry within the budget. Exponential delays double, up to one hour. Other failures, including generic handler failures, are terminal.

A worker claims a job with a 120-second lease (a temporary right to complete it). Each claim has a new attempt number. An expired claim can be taken over, but the old attempt cannot commit. An explicit retry budget also limits crash reclamation; jobs without a policy retain lease recovery without automatic retries of returned failures. No heartbeat yet. A worker pass claims up to 100 jobs.

## Inspection and recovery

Use `turtle workflow list`, `turtle workflow inspect ID`, `turtle workflow resume ID`, and `turtle worker status`. In Studio choose Workflows & jobs to inspect progress, errors, attempts, leases and outputs. Studio shows the latest 100 workflows and jobs, not complete per-attempt history.

The saved workflow contains its action definitions. Handler-backed steps bind the exact handler revision; changed source cannot silently replace an unfinished older step. Restore and reconcile the matching definition to resume it. Permissions are rechecked using the original actor.

Views can display workflow.NAME.status as a read-only field (not_started, pending, running, waiting, failed, completed). This does not add a stored field and cannot be used for sorting/filtering. Users need record read permission to see it.

## Limits

No nested workflows, cross-entity steps, conditional branches, parallel groups, arbitrary event waits, scheduler, timeout/cancellation or whole-workflow transactions. External side effects are not guaranteed exactly once. Manual retry of failed jobs is not available. See Bayline (source-checkout example: `examples/service-intake/README.md`, not bundled) for a complete example.
