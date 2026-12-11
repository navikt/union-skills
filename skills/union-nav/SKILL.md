---
name: union-nav
description: Create, configure, deploy, and troubleshoot Union/Flyte workloads on NAV's self-hosted platform. Use for NAV Union tasks, composition, environments, pip/uv dependencies, images, UTSA networking, identity/IAM, secrets, CI deployment, shared remote tasks, Slack posting, run notifications, and execution safety.
license: MIT
---

# Union at NAV

Help users build and operate Union workloads using supported NAV practices.
Answer direct questions without a migration interview. Airflow source discovery,
multi-repository migration handoffs, and cutover procedures are out of scope for
this skill.

## Working approach

1. Identify the current intent and inspect relevant repository code/configuration.
   Follow its conventions; make the smallest maintainable change that solves the
   problem. Ask only for missing evidence or decisions that affect the work.
2. Read the relevant reference below, not every reference. Paths are relative to
   this skill directory; supporting files are not loaded automatically.
   For task creation, inspect a relevant maintained test-task example and the
   `nav-union` helper before choosing image/environment code. Prefer
   `nav_union.utils.default_image()` for ordinary Python tasks, as shown in the
   NAV quickstart.
   Use the selected dependency file/groups for runtime installation, not a competing
   hardcoded package list. Check current releases and resolved versions rather
   than inventing remembered minimums; do not assume the base image's SDK version.
   For source-access tasks, inspect existing UTSA/configuration and resolve the
   intended service account with the user: reuse one or prepare an agreed UTSA
   addition. Read [identity selection](references/setup-and-access.md#choose-an-identity-before-finalizing-an-access-dependent-task);
   do not assume IAM or treat a placeholder as completed setup.
   For integration requests, inspect [shared tasks](references/shared-tasks.md)
   before implementing clients, even if the user does not mention remote tasks.
   Explain suitable reuse options and caveats; agree meaningful custom alternatives
   and destination write/overwrite behavior rather than silently choosing them.
   Keep composition thin: approvals are conversation decisions, not generated
   Boolean gates. Do not require version-ID placeholders or add speculative
   resources/cache/reuse overrides; introduce controls only for evidenced needs.
3. Fetch live documentation before prescribing concrete APIs or platform recipes.
   Target the latest `flyte` SDK for new guidance, but inspect actual project/CI
   versions; do not silently upgrade a repository or assume versions match.
4. Explain blockers, required adaptations, and optional improvements separately.
   Proceed with authorized routine edits; agree consequential behavior changes.
5. Validate proportionately and state what was inspected, tested, deployed, or run.
   Recommend development/test-data validation without assuming execution approval.

## Essential boundaries

- Do not bypass platform controls: no Istio disabling, risky pod overrides,
  node-scheduling changes, arbitrary pod labels, unauthorized registries, copied
  image-pull secrets, or network-dependent init-container workarounds.
- Remote Python builds must use the Artifact Keeper PyPI proxy, not direct
  `pythonhosted.org` access. Keep the project's dependency setup: a `uv.lock`
  beside `pyproject.toml` is not a reason to switch to `requirements.txt`.
  See [lockfiles and remote builds](references/tasks-and-environments.md#lockfiles-and-remote-builds).
- Network reachability is not source authorization. Use supported keyless identity
  where available; credentials are not a workaround for missing IAM permissions.
- Keep secrets out of ordinary task inputs, version-controlled values, logs, and
  persisted outputs. Use documented secret injection and least-privilege access.
- **Keep personally identifiable information (PII) and sensitive personal data out
  of ordinary task inputs/outputs, logs, reports, artifacts, execution names, and
  other metadata.** Prefer non-sensitive references and task-local processing in
  authorized systems. Use synthetic/anonymized examples; never request real
  personal records or assume Union persistence is an approved disclosure path.
- Pods do not share a filesystem. Do not invent outputs/artifacts for database
  writes, new triggers, caching, or retry behavior without a requirement/agreement.
- Editing code does not authorize deployment, execution, production writes, or
  infrastructure changes. Existing specific authorization need not be asked again.
- **For any SFTP recommendation, read the SFTP security note in
  [shared tasks](references/shared-tasks.md#sftp-security-note).** The existing
  shared tasks are usable with a mandatory warning; do not copy permissive SSH
  host verification into new implementations.

## Route by intent

| Need | Read |
| --- | --- |
| Onboarding, UTSA, internal/public endpoints, Cloud SQL, identity/IAM, secrets, connectivity | [Setup and access](references/setup-and-access.md) |
| New/adapted task, composition, typed outputs, environments, dependencies, images/builds | [Tasks and environments](references/tasks-and-environments.md) |
| Retries, partial failure, resources/timeouts, caching, files, testing and safe execution | [Execution and validation](references/execution-and-validation.md) |
| Deploy/register, CI paths, discovery, versions, domain configuration, deployed execution | [Deployment](references/deployment.md) |
| Find an example, dbt/notebooks/R/Quarto/GPU, parallel execution | [Examples](references/examples.md) |
| Slack alerts for final run status or messages from task code | [Slack and notifications](references/shared-tasks.md#slack-and-notifications) |
| Reuse an integration, Oracle/Cloud SQL/GCS/BigQuery/SFTP, Quarto publication | [Shared tasks](references/shared-tasks.md) |

Combine references only as needed; e.g. shared-task access may also require setup.

## Source and availability policy

- API behavior: [official Union v2 guide](https://www.union.ai/docs/v2/union/user-guide/).
  Prefer Markdown retrieval: start with
  [user-guide.md](https://www.union.ai/docs/v2/union/user-guide.md) or use
  [llms.txt](https://www.union.ai/docs/v2/union/llms.txt) to locate a topic. Fetch
  only relevant pages, following their Markdown links; fall back to HTML if a
  Markdown endpoint is unavailable. Upstream documentation is not proof of NAV support.
- NAV recipes: start at the [Union docs index](https://github.com/navikt/dataplattform-iac/blob/main/docs/produkter/union/index.md)
  or go directly to [project onboarding](https://github.com/navikt/dataplattform-iac/blob/main/docs/produkter/union/prosjekt.md),
  the [first-task quickstart](https://github.com/navikt/dataplattform-iac/blob/main/docs/produkter/union/oppsett.md),
  [networking and service accounts (UTSA)](https://github.com/navikt/dataplattform-iac/blob/main/docs/produkter/union/nettverk.md),
  [Slack notifications](https://github.com/navikt/dataplattform-iac/blob/main/docs/produkter/union/notifikasjoner.md),
  or [deployment](https://github.com/navikt/dataplattform-iac/blob/main/docs/produkter/union/deploy.md).
  Do not treat other pages in that directory as authoritative by default; some
  pages do not reflect the platform.
- Check live sources. For private GitHub reads, use available authenticated access
  if authorized; an anonymous 404 may be an access issue, not a removed document.
  State inaccessible/conflicting evidence instead of guessing or bypassing it.
- Direct Union API access and custom images are not self-service: contact the
  platform team. External TCP is currently unsupported by `externalAllowlist`:
  escalate, never reclassify a host to bypass restrictions.
- As of 2026-11-13, Informatica image and invocation guidance remains unresolved.
  Recheck with the platform team when relevant.
