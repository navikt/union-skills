# Execution safety and validation

Check current APIs and defaults in the
[official Union v2 guide](https://www.union.ai/docs/v2/union/user-guide/).
For local runs and task resource settings on NAV, see the
[first-task quickstart](https://github.com/navikt/dataplattform-iac/blob/main/docs/produkter/union/oppsett.md).
Do not prescribe universal numerical retry, timeout, or resource defaults.

## Settings and side effects

- For existing workloads, preserve intended behavior and relevant explicit
  settings through supported equivalents. Otherwise retain platform defaults;
  flag meaningful differences instead of inventing tuning or assuming equivalence.
- Do not introduce caching or optimizations as incidental changes. A cached success
  usually cannot substitute for a new database write, delivery, or external submission.
  Verify effective cache settings for side-effecting tasks.
- Distinguish parallel tasks within one execution from overlapping executions.
  Preserve justified concurrency restrictions without blanket serialization.
- A timeout does not necessarily stop a submitted external job or undo partial
  writes. Explain cancellation/recovery limitations where relevant.
- Do not turn recommendations into generated approval flags or a custom execution
  framework. Keep approval decisions in the interaction and add runtime controls
  only for an evidenced workload need or explicit user requirement. Avoid speculative
  resource/cache/reuse overrides and verify APIs for any necessary settings.

## Retries and reruns

Assess retryability per task and at orchestration level: partial writes/commits,
checkpoint/offset recovery, external submissions, file deliveries, and concurrency.
Do not force a non-retryable workload to become retryable as a prerequisite.

- Recommend scoped improvements when their benefit justifies maintenance cost.
  Do not silently change transactions, overwrite/delivery rules, or checkpoints.
- Do not blindly copy an old retry count or enable automatic retries when safety
  is unresolved. Explain the risk and agree the configuration.
- If safe retries are outside scope or safety changes are declined, explicitly
  disable automatic retries on affected tasks through documented SDK settings.
  Verify effective task/environment/override behavior.
- Agree recovery expectations. Zero retries does not make manual reruns or
  overlapping executions safe and does not promise exactly-once behavior.

## Files and state

Tasks, including orchestration/main tasks and subtasks, do not share a filesystem.
Scratch files may stay local within a task; clean up resources and do not rely on
local files surviving retries or later executions.

Use documented file/directory transfer or explicit external storage for required
cross-task data. Keep generation/publication together or transfer files explicitly
(e.g. dbt docs). Cross-run state needs durable storage by agreement. Do not invent
artifacts just to represent database side effects.

## Personal data and disclosure

Union workloads often process sensitive personal data. Keep PII and sensitive
record payloads out of ordinary task inputs/outputs, logs, reports, artifacts,
execution/task names, tags, and other metadata. This includes previews such as
DataFrame `head()`, SQL literals, filenames/URIs containing personal identifiers,
and exception messages that echo records or request bodies.

- Prefer processing inside authorized source/destination systems or within a task,
  passing only necessary non-sensitive references between tasks. A reference is
  not automatically safe if its path/name encodes personal information.
- Do not manufacture outputs carrying personal records to represent an ordering
  dependency. File/DataFrame abstractions can persist data; they are not privacy
  boundaries or proof that storage, access, and retention are approved.
- If personal-data transfer/persistence is actually required, surface the need and
  confirm the team's approved handling, access, and retention arrangements before
  designing it. Do not silently introduce disclosure or assume the platform is
  suitable for every data category.
- Do not request real personal records, full query results, or unredacted logs for
  debugging. Use synthetic or appropriately anonymized fixtures and sanitized
  evidence; merely removing names may not anonymize a record.
- Log aggregate/non-sensitive progress and errors, not payloads. Review error paths
  and client exception messages as well as intentional logging for disclosures.

## Proportionate tests and validation

- Follow existing test conventions, reuse tests, and add focused checks for touched
  behavior where valuable. Import safety, transformations, interfaces, and controlled
  integration/reconciliation checks may be useful; a large suite or coverage target
  is not mandatory. Do not import unsafe modules as a diagnostic shortcut.
- Recommend deployment to **development**, execution against **test data**, and
  validation of expected outcomes/side effects before production use. Confirm that
  credentials and destinations actually select test resources: the domain alone
  does not prevent production access.
- Obtain execution/write approval before integration tests or external submissions.
  If isolated targets or representative data are unavailable, state the gap and
  agree a proportionate alternative, not an unsolicited production probe.
- Report static review, passing tests, successful deployment, and validated runtime
  behavior separately. A success status is not proof of business correctness.
- Use useful redacted progress/failure logs and clear versions/ownership without
  imposing a new framework. Keep custom reporting team-owned.
- Get agreement for consequential changes and production execution; editing code
  is not permission to deploy, run, or change infrastructure/triggers. Preserve
  scope and existing specific approval without asking again for routine edits.

For final status alerts, prefer native Union trigger notifications so early
failures and failures outside task code can be reported. For messages posted
from task code, use the shared Slack task. See
[Slack and notifications](shared-tasks.md#slack-and-notifications).
