# Reusable NAV remote tasks

[`union-nav-shared`](https://github.com/navikt/union-nav-shared) is an implementation
example source and catalogue of remote tasks available to all NAV Union users.
Consider reuse when behavior fits, rather than reimplementing an integration.
Source reviewed in November 2026, not deployed-interface verified or runtime-tested.

## Discover integrations proactively

Users need not know which shared tasks exist. For ordinary requests such as “read
an SFTP CSV and upload it to GCS,” inspect this catalogue and current source before
writing custom integration clients. Present suitable shared tasks and meaningful
caveats; do not silently choose a custom implementation just because it can be
written securely.

For SFTP → GCS, consider `sftp.read_file` and `gcs.upload_file`. Explain the shared
reader's host-verification and text-only limitations. Offer informed use of the
existing tasks or a secure user-owned alternative, and resolve the user's choice
before implementing a consequential alternative. A single custom task may avoid
additional persistence of sensitive data, but explain that tradeoff rather than
treating PII guidance as an automatic prohibition on supported file transfer.

Before finalizing a write/transfer, clarify whether an existing destination should
be replaced, rejected, or given a distinct versioned name when not already known.
Do not claim overwrite was requested when the user only asked for an upload.
Also resolve intended identities and secret references through setup guidance.

### Keep composition proportionate

- Generate thin orchestration around the chosen shared tasks, not an approval or
  execution-policy framework. Keep security warnings, informed choices, and
  approvals in the conversation or agreed documentation. Do not add a Boolean
  such as `TRANSFER_SETUP_APPROVED` unless the user actually requires that control;
  it is not platform authorization or a privacy boundary.
- No mandatory PII interview: avoid logging/previews/payload disclosures by default.
  Ask only when sensitivity changes handling; flag material intermediate File
  persistence without automatically blocking supported transfers.
- Choose a supported version-selection policy appropriate to the workload. Do not
  require deployment-version IDs as placeholders by default or mistake source
  revisions for deployed versions. Pinning is a choice, not a mandatory setup gate.
- Keep platform/task defaults unless evidence warrants changes. Do not invent
  memory/disk allocations, cache/reuse overrides, or multiple layers of execution
  controls. A specified large file may justify assessing buffering/resources;
  explain the evidence and any provisional sizing instead of prescribing it blindly.
- Apply the agreed retry policy where needed, not as justification for unrelated
  tuning. Verify every concrete override API and effective behavior against live
  docs; do not expand SDK surface just to make a template look safer.
- Clearly labelled placeholders are appropriate for requested templates or unresolved
  setup. For a requested working task, resolve essential configuration with the user
  rather than accumulating placeholders and validation machinery.

Examples refer to project `nav-shared`, domain `production`. Verify deployed task
names/interfaces, version policy, caller identity overrides, network access, source
permissions, and secret scope. Source availability does not grant underlying data
access or prove deployment. Do not automatically adopt `auto_version="latest"`.

If a link fails or no matching task appears, inspect the current repository tree.
Compare code, README, and deployed interface; documentation may lag implementation.
Ignore this repository's deployment examples for now: use the NAV deployment guide.

## Catalogue

| Source directory | Remote task | Behavior/prerequisites to check |
| --- | --- | --- |
| [`bigquery`](https://github.com/navikt/union-nav-shared/tree/main/tasks/bigquery) | `bigquery.df_to_bigquery` | DataFrame load with `WRITE_TRUNCATE` replaces contents; currently assumes a Parquet object layout. |
| Same directory | `bigquery.gcs_to_bigquery` | CSV load with `WRITE_APPEND`, schema autodetection and skipped header; repeats can duplicate rows. |
| [`gcs`](https://github.com/navikt/union-nav-shared/tree/main/tasks/gcs) | `gcs.upload_file` | Copies a GCS-backed Flyte File to bucket/path; needs source and destination access; returns URI. |
| Same directory | `gcs.upload_df` | Converts CSV/Parquet DataFrame data into one CSV object; returns URI. |
| [`oracle`](https://github.com/navikt/union-nav-shared/tree/main/tasks/oracle) | `oracle.read_oracle_sql` | Query → DataFrame; connection string injected as secret environment variable `ORACLE_DSN`, not a task input. |
| [`read-cloudsql`](https://github.com/navikt/union-nav-shared/tree/main/tasks/read-cloudsql) | `cloudsql.read_sql` | PostgreSQL Cloud SQL IAM-authenticated read → DataFrame; instance, database, IAM user, query, network and source permissions required. |
| [`sftp`](https://github.com/navikt/union-nav-shared/tree/main/tasks/sftp) | `sftp.read_file` | Remote file → Flyte File; mounted base64-encoded RSA/Ed25519 private key; text-only UTF-8 behavior at review. **Security note below is mandatory.** |
| Same directory | `sftp.write_file` | Flyte File → remote path; mounted key; check overwrite/retry behavior. **Security note below is mandatory.** |
| [`quarto-publish`](https://github.com/navikt/union-nav-shared/tree/main/tasks/quarto-publish) | `quarto.publish` | Publishes rendered directory; production target is the default; secret injection required. |
| [`slack`](https://github.com/navikt/union-nav-shared/tree/main/tasks/slack) | `slack.post_message` | Preferred for posting from task code; takes a message and channel and uses the `slack-token` secret. |

Before invoking, assess side effects, sensitive payload persistence, retries,
concurrency, and failure reporting. Do not introduce integrations or new output/
artifact contracts merely because tasks are available. Find consumer examples in
[example navigation](examples.md).

Shared DataFrame/File/Directory outputs can persist personal records. Availability
to all users is not approval for all data categories. Follow
[personal-data handling](execution-and-validation.md#personal-data-and-disclosure)
before transferring sensitive data. Never post PII to Slack or publish it in Quarto
reports merely because the integration is available.

## SFTP security note

**Users may use existing shared SFTP tasks as-is, but the agent must highlight
their host-verification issue and recommend a secure user-owned implementation.**

At review, both tasks use Paramiko `AutoAddPolicy()` without loading trusted host
keys: unknown SSH server keys are accepted, leaving impersonation/man-in-the-middle
risk. Private-key base64 encoding does not address server verification.

Recommend verified trusted host keys and rejection of unknown/mismatched keys in
a user-owned task. Do not copy permissive verification into new code. Explain the
risk and respect the user's informed choice; do not block the existing shared task
solely for this known caveat or silently rewrite the workload. Recheck source to
see whether the issue has since been fixed.

The read task currently decodes contents as UTF-8; do not assume binary support.
At review, README `file_path`/`sftp_port` differed from source `remote_file_path`/
`port`; use the verified deployed interface, not copied old arguments.

If the user chooses a secure implementation, account for verified trusted host
keys, the agreed private-key encoding/passphrase requirements, appropriate
connection/authentication/read timeouts, cleanup, and scratch-space needs. Do not
reuse a base64-encoded shared-task secret as a raw key file without adaptation.
Keep client error details free of personal data/credentials while retaining safe
diagnostic categories where useful. Explain upload-outcome uncertainty and manual
rerun/concurrency risks; no automatic retries does not establish exactly-once use.

## Quarto publication

Publisher source, README, and consumer example rechecked on 2026-11-13:

- Inputs include `quarto_dir`, `quarto_id`, `env` (default `prod`), `batch_size`
  (default `"10"`). Inject a Flyte secret as `QUARTO_PUBLISH_TOKEN`, never as an
  ordinary `token` input or plaintext `env_vars`. Missing tokens raise an error.
- Old `token=`/`batch=` calls need adapting to the deployed interface. `env="dev"`
  selects a publishing target, not the Union domain; choose it explicitly.
- Publisher now calls `batch_upload_quarto()` directly and restores the working
  directory; this addresses the old unchecked publishing subprocess pattern.
  Verify outcome, deployed version, and library behavior for actual use.

Rendering/publication needs explicit directory transfer, not a shared local path.

## Slack and notifications

For **final status of a triggered run**, prefer Union's native trigger notifications.
Configure the terminal phases you need (success, failure, timeout, or abort) in
`flyte.Trigger.notifications`. Union's control plane sends the notification, so
it can report failures before task code starts or outside that code. Notifications
attached to a trigger apply to runs started by that trigger. Their message templates
can use run metadata such as the run name and phase; they cannot access task data.

For Slack delivery, follow the
[NAV notifications guide](https://github.com/navikt/dataplattform-iac/blob/main/docs/produkter/union/notifikasjoner.md):
use `flyte.notify.Webhook` with `https://notifications.intern.data.nav.no/slack/<channel>`.
For a private channel, add the **Union notifier** app to the channel. Check the
[Union trigger notification reference](https://www.union.ai/docs/v2/union/user-guide/triggers/trigger-notifications/)
and the [NAV task example](https://github.com/navikt/union-dataplattform-test-tasks/blob/2e13f0e44e1a661733748c4d161475b73a0c8918/tasks/notification/task.py)
for SDK syntax and template variables. Include error text only when it is safe to
share in Slack.

For **messages that use data available inside a task**, such as a custom report,
prefer the shared `slack.post_message` task. Custom report design stays team-owned.

At review, Slack task checks HTTP status but not the JSON `ok` field. An HTTP-200
API rejection may still produce success; highlight relevant delivery-validation
limits without withdrawing the current posting recommendation. Recheck live code.
