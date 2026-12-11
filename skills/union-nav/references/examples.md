# Example navigation

Use the maintained
[`union-dataplattform-test-tasks/tasks`](https://github.com/navikt/union-dataplattform-test-tasks/tree/main/tasks)
repository, not a new example suite. This is a non-exhaustive navigation index.
Inspect selected task code, dependencies, working directory, and prerequisites;
do not copy real destinations, secrets, schedules, retries, or resource settings.

If a link fails or no suitable example appears, inspect the current repository tree
for renamed/new tasks. Directory names are useful navigation, not proof of behavior
or NAV feature availability. These entries were source-reviewed, not runtime-tested;
recheck live sources when using them.

Examples may print DataFrame previews or other sample payloads. Do not copy those
patterns into workloads with PII/sensitive personal data. Use synthetic/anonymized
test data and follow [personal-data handling](execution-and-validation.md#personal-data-and-disclosure).

## Common examples

| Need | Example directory | Note |
| --- | --- | --- |
| Python composition and typed output | [`python`](https://github.com/navikt/union-dataplattform-test-tasks/tree/main/tasks/python) | A main task calls a subtask. |
| dbt | [`dbt`](https://github.com/navikt/union-dataplattform-test-tasks/tree/main/tasks/dbt) | Plugin execution, project/profile inclusion, BigQuery access, node results; not dbt docs publication. |
| Notebook | [`notebook`](https://github.com/navikt/union-dataplattform-test-tasks/tree/main/tasks/notebook) | Papermill, notebook source, inputs/output, data access. |
| R | [`r`](https://github.com/navikt/union-dataplattform-test-tasks/tree/main/tasks/r) | R-image helper, packages, script and data inclusion. |
| Quarto | [`quarto`](https://github.com/navikt/union-dataplattform-test-tasks/tree/main/tasks/quarto) | Rendering, transferable directory, shared publication; see [shared tasks](shared-tasks.md#quarto-publication). |
| GPU | [`gpu-task`](https://github.com/navikt/union-dataplattform-test-tasks/tree/main/tasks/gpu-task) | Resource request and CUDA check; verify availability for the workload. |
| Slack posting from task code | [`slack`](https://github.com/navikt/union-dataplattform-test-tasks/tree/main/tasks/slack) | Calls the shared Slack task; see [Slack and notifications](shared-tasks.md#slack-and-notifications). |
| Final run status alerts | [`notification`](https://github.com/navikt/union-dataplattform-test-tasks/tree/2e13f0e44e1a661733748c4d161475b73a0c8918/tasks/notification) | Union trigger sends a failure notification through the NAV Slack webhook. |
| Cloud SQL | [`read-cloudsql`](https://github.com/navikt/union-dataplattform-test-tasks/tree/main/tasks/read-cloudsql) | Shared reader and identity selection; requires source authorization. |
| Oracle → GCS → BigQuery | [`oracle-to-bigquery`](https://github.com/navikt/union-dataplattform-test-tasks/tree/main/tasks/oracle-to-bigquery) | Remote-task composition, environments/identities, real writes; inspect dependency groups/working directory. |
| Oracle write/read | [`oracle-test`](https://github.com/navikt/union-dataplattform-test-tasks/tree/main/tasks/oracle-test) | Creates/inserts/reads/drops a table: disposable test target required. Missing-argument issue was fixed in source on 2026-11-12. |
| SFTP → GCS | [`sftp`](https://github.com/navikt/union-dataplattform-test-tasks/tree/main/tasks/sftp) | Real writes, file transfer, secret overrides. **Read and communicate the [SFTP security note](shared-tasks.md#sftp-security-note).** |

For reusable implementations rather than just examples, read [shared tasks](shared-tasks.md).
For dependency/CI variants, use [`union-deploy`](https://github.com/navikt/union-deploy),
not a copied per-example dependency scheme. Inspect [`nav-union`](https://github.com/navikt/nav-union)
for image-helper behavior. Use example `.union/` and workflows only alongside the
approved guides, never as permission to copy platform-internal configuration.

## Optional artifacts

[`artifact-creator`](https://github.com/navikt/union-dataplattform-test-tasks/tree/main/tasks/artifacts/artifact-creator)
and [`artifact-consumer`](https://github.com/navikt/union-dataplattform-test-tasks/tree/main/tasks/artifacts/artifact-consumer)
illustrate named DataFrame publication and artifact-triggered consumption. Use
only for a real requirement and verified platform support; database writes or
within-execution value passing do not automatically need artifacts.

## Parallel execution and niche diagnostics

The [`istio/https`](https://github.com/navikt/union-dataplattform-test-tasks/tree/main/tasks/istio/https)
and [`istio/tcp`](https://github.com/navikt/union-dataplattform-test-tasks/tree/main/tasks/istio/tcp)
examples demonstrate parallel task execution with `asyncio.gather` and result
collection. Inspect that pattern without copying their diagnostic infrastructure
or assuming their exception-collection policy fits the user's workflow.

DNS/Istio diagnostics are only for niche requirements, not normal user examples.
[`internal-dns-resolve`](https://github.com/navikt/union-dataplattform-test-tasks/tree/main/tasks/internal-dns-resolve)
is not a destination inventory. TCP diagnostics do not imply external TCP support.
The removed `bert-model` example must not be recommended.
