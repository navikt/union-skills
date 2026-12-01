# Tasks, environments, and builds

For concrete task/composition/environment APIs, navigate the
[official Union v2 guide](https://www.union.ai/docs/v2/union/user-guide/).
For task/environment code, first inspect a relevant
[maintained test-task example](examples.md) and
[`nav-union`](https://github.com/navikt/nav-union). The
[NAV first-task quickstart](https://github.com/navikt/dataplattform-iac/blob/main/docs/produkter/union/oppsett.md)
shows the standard image and dependency setup with `default_image()` and
`with_uv_project()`. Use current examples for workload-specific code.

## Code placement and scope

- Adapt an existing implementation repository where practical. Prefer thin task
  definitions under `tasks/` importing implementation code; defining tasks alongside
  implementation is also acceptable by user preference or existing convention.
- Keep orchestration close to implementation when ownership/lifecycle align.
  Do not create/move/consolidate repositories without agreement, duplicate business
  logic, or add wrappers that serve no purpose.
- For new repositories, start from `uv init` and the
  [maintained task layout](https://github.com/navikt/union-dataplattform-test-tasks/tree/main/tasks).
  Do not require one task per file, a new package architecture, or one environment
  per task. Keep configuration and tests consistent with the repository.
- Make imports safe: no ingestion, database queries, or runtime credential retrieval
  during module import. Propose non-blocking refactors separately, considering
  maintenance cost; fix what prevents correct supported execution.

## Interfaces and composition

- Represent existing/required communication using supported typed returns and
  inputs. Side-effect-only tasks may return `None`; database writes do not require
  table-reference, status, row-count, or artifact outputs.
- Preserve ordering, parallel branches, and failure conditions when adapting an
  existing workload. Verify SDK call/await/concurrency semantics before generating
  composition code; async syntax alone does not establish intended behavior.
- Files/directories passed between tasks need supported transferable abstractions
  or explicit storage references, not a local pathname. See
  [execution guidance](execution-and-validation.md).
- Use artifacts/triggers only for an actual requirement and verify NAV availability.
  Ordinary within-execution values do not need published artifacts.
- Prefer documented remote tasks for intentionally independent repositories. Do
  not recommend publishing task definitions as a library unless requested. Consider
  [NAV shared tasks](shared-tasks.md) before reimplementing an integration.
- Shared-task discovery is the agent's responsibility even when users ask only for
  a business operation, not “remote tasks.” Explain suitable reuse and security/
  persistence tradeoffs before choosing a custom client implementation. Resolve
  write/overwrite behavior from evidence or targeted questions, not assumptions.
- Manual-only execution is valid. Do not add schedules or unsupported polling/
  calendar workarounds by assumption.

## Dependencies and environments

- Use pip or uv, not Poetry or other managers. If an existing project uses another
  manager, agree the adaptation rather than silently converting it wholesale.
- Keep each runtime environment's dependencies as small as practical. Choose
  independent requirements/`pyproject.toml` files, dependency groups, or shared
  dependencies according to the workload, not one mandatory repository-wide scheme.
- **Use the selected dependency file/groups as the runtime dependency source of
  truth.** If creating/using a task `pyproject.toml`, normally install it through
  `default_image().with_uv_project(..., secret_mounts=PYPI_INDEX_SECRET)`;
  select appropriate groups when needed. Use the corresponding file-based
  image API for requirements files. Do not also hardcode the same dependencies
  and versions in `with_pip_packages()` as a competing installation list.
- Preserve an existing task's dependency format and lockfile. For a new smoke
  test, follow the closest maintained example and repository conventions; both
  `pyproject.toml` and `requirements.txt` are valid.
- `with_pip_packages()` is available for deliberate small additions, not accidental
  duplication of an existing task dependency declaration. Document why an addition
  is outside the selected file/groups when that distinction matters.
- Check current releases through supported package sources and actual resolved
  local versions. For a new uv project, prefer `uv add` to hand-written remembered
  minimums; perform dependency changes only within authorized scope. A lower bound
  such as `flyte>=2.7.2` is not evidence the latest SDK was checked or installed.
- Verify intended Flyte dependencies in local, CI, and runtime environments; do
  not assume an approved base image supplies the intended SDK version. Report
  unresolved version/access evidence rather than inventing release numbers.
- Modules and task environments are separate choices. Share environments when
  dependencies, identities, and resources fit; split for compatibility/isolation
  needs, not merely because code is in a separate file.
- Verify source inclusion, working directory, import paths, environment discovery,
  and group selection. Local imports do not establish remote code distribution.
- Keep normal source bundling when the task and its same-repository workload
  imports are covered by the selected bundle root. Do not add `TaskEnvironment.include`,
  image source-copy layers, or `copy_style` overrides unless a required file would
  otherwise be missed or an existing deployment convention requires it. Verify
  the bundle root separately. Pass a build-only manifest to the image builder;
  do not also bundle it at runtime unless the task needs it there. Check the
  [Flyte packaging guide](https://www.union.ai/docs/v2/union/user-guide/tasks/task-deployment/packaging.md)
  for the project's SDK when a runtime asset (such as a SQL or template file)
  needs explicit packaging.
- CI import/deploy dependencies and task-image runtime dependencies are separate;
  see [deployment guidance](deployment.md). Preserve existing update automation
  where supported, without speculative build/cache optimization.

### Lockfiles and remote builds

- Depending on the Flyte SDK version, `with_uv_project` may discover an adjacent
  `uv.lock` or accept one explicitly via `uvlock`. Neither is inherently a
  problem: a NAV remote-build test observed the builder using the configured
  default index with a lockfile that referenced public PyPI.
- Public PyPI URLs in `uv.lock` alone do not show where the builder fetches
  packages. When validating or troubleshooting a remote build, check the
  effective index and build behavior for the project's SDK, helper, and build
  configuration. Do not assume all versions or dependency sources behave alike.
  Verify whether locked versions are honored separately from which index is used.
- Do not remove a lockfile or convert to `requirements.txt` just because Flyte
  detects it. Consider a requirements file as a fallback for a demonstrated
  incompatibility. A local smoke test does not validate remote image resolution.

## Approved image/build path

- Prefer `nav_union.utils.default_image()` for ordinary Python tasks and the
  appropriate NAV helper for specialist images. Inspect current helper code and
  test-task usage for dependency/build-secret configuration. Avoid manually
  recreating base-image/registry `.clone()` plumbing unless a concrete supported
  requirement warrants it.
- At source review on 2026-11-13, `default_image()` installs the locally installed
  `nav-union` version into the image. Check the actual local helper version before
  image construction; a permissive project constraint is not proof of its version.
  Recheck helper behavior live when applying this guidance.
- Remote Python builds resolve dependencies only through the Artifact Keeper PyPI
  proxy and cannot rely on direct `pythonhosted.org` access. Use the documented
  proxy/build-secret configuration, typically through `PYPI_INDEX_SECRET` in
  maintained helper examples. Do not bypass the proxy to make a build work;
  escalate unmet build needs to the platform team.
- Keep execution defaults unless the workload needs explicit settings. Do not add
  a cache override or other tuning to a read-only BigQuery task by habit.
- Inventory required Python/native dependencies, binaries, certificates, and source
  files. Build-time access differs from runtime UTSA access; do not move network
  installation into init containers or reuse unauthorized legacy images.
- If approved images/remote builds cannot satisfy requirements, contact the platform
  team. Custom images are not self-service: no arbitrary registry pushes, copied
  pull secrets, or pod workarounds.
- Informatica's base image and supported invocation remain unresolved as of
  2026-11-13. Do not present an old `flyte:informatica` example as ready or rewrite
  Informatica workloads; recheck with the platform team when required.
