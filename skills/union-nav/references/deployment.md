# Deployment and domains

Fetch the [NAV deployment guide](https://github.com/navikt/dataplattform-iac/blob/main/docs/produkter/union/deploy.md)
and relevant [`union-deploy`](https://github.com/navikt/union-deploy) examples before
writing CI configuration. For SDK discovery, remote-task references, and versions,
use current [official v2 docs](https://www.union.ai/docs/v2/union/user-guide/).

## Supported path

- Production task deployment must go through GitHub Actions. The caller repository
  must be authorized for the Union project. Use the maintained reusable workflow;
  verify inputs, release reference, and permissions rather than copying old YAML.
- For new CI configuration, prefer pinning `union-deploy`'s reusable workflows
  to the full commit SHA of the latest supported release for each workflow.
  Resolve the release tags separately: `v2` for `deploy.yaml` and `run-v1` for
  `run.yaml` (for example, `gh api repos/navikt/union-deploy/commits/v2 --jq .sha`).
  Check that the exact `workflow-path@SHA` is in the
  [`dataplattform-runner` allowlist](https://github.com/navikt/dataplattform-iac/blob/main/environment/sandbox/features/arc/terragrunt.hcl)
  before using it in a job's `uses:`. The supported release tags still work;
  if the latest release SHA is missing from the allowlist, use the supported tag
  or ask the platform team to allow the SHA if an immutable pin is required.
- Deploy/register is not run/execute. Permission to edit a workflow does not imply
  permission to push, trigger CI, run tasks, or change production schedules.
- Use the [first-task quickstart](https://github.com/navikt/dataplattform-iac/blob/main/docs/produkter/union/oppsett.md)
  for local development deploy/run and the [UTSA guide](https://github.com/navikt/dataplattform-iac/blob/main/docs/produkter/union/nettverk.md)
  for `union-config`. Task deployment and UTSA deployment are separate operations.
- User domains (`development`, `staging`, `production`) live on the production
  platform. Do not copy platform-team development endpoint/overlay settings into
  user guidance or invent domain differences.

## CI, source inclusion, and runtime images

- Determine which task file and environments the deploy command discovers; do not
  assume all Python files or remotely referenced tasks are deployed together.
- In a first-deployment handoff, name the task definition the deploy command
  must discover and the local workload modules it imports. Verify the selected
  bundle root covers both; don't add packaging overrides just to satisfy this
  check. If packaging hasn't been checked, say what remains unverified.
- CI installs dependencies to import task definitions and execute deployment.
  Runtime images separately require the source and dependencies tasks use.
- Check `working-directory`: CLI file inputs and paths used during import/build
  must resolve from the actual working directory, not automatically from each
  Python file's directory. Preserve appropriate package/import conventions.
- Dependency-group selection in CI does not automatically select image dependencies.
  Workspace-member deployment does not automatically include sibling source.
- Remote image building happens through Union's supported builder, not ordinary
  image construction on the GitHub Actions runner. Build access/credentials differ
  from runtime task identity and networking.
- Remote Python builds use the Artifact Keeper PyPI proxy, without direct
  `pythonhosted.org` access. A `uv.lock` can be compatible with that path; see
  [lockfiles and remote builds](tasks-and-environments.md#lockfiles-and-remote-builds).
  A successful local run does not verify the remote build's index or versions.
- The NAV deployment guide states the workflow does not use `uv.lock` and
  resolves CI dependencies anew. Recheck live behavior before claiming local/CI/
  image version consistency.

## Remote tasks, configuration, and execution

- Verify remote task identity, project/domain, version policy, interface, access,
  and deployment order. `latest` may be convenient but is not a universal policy;
  repository source does not prove the interface deployed in Union.
- Keep code/behavior consistent across domains where practical. Use only evidenced
  or user-required configuration differences, preserving parsing and precedence.
  Runtime secrets must not be assumed available at import/deployment time.
- Trigger management is separate from runtime configuration. Do not add/enable
  schedules, calendars, or artifact triggers without a requirement and approval.
- Recommend development/test-data validation; read
  [execution guidance](execution-and-validation.md) before running anything.
- Direct API access is not self-service. CI's credential flow is not an invitation
  to retrieve/provision API keys for task-side integrations; contact the platform
  team. Custom images and unsupported connectivity also require escalation.

## Maintained deployment variants

Use [`union-deploy`](https://github.com/navikt/union-deploy) for requirements files,
`pyproject.toml`, dependency groups, multiple environments, workspace members,
and supported ContainerTask examples. Choose only what the project needs.
Do not use deployment examples from `union-nav-shared` as CI guidance for now.

For failures, identify the failing stage: authorization, CI import/dependencies,
file/working-directory resolution, remote build, registration, or runtime execution.
Request sanitized evidence and do not solve platform restrictions through pod or
registry workarounds.
