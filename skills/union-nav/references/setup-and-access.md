# Setup and access

Fetch [project onboarding](https://github.com/navikt/dataplattform-iac/blob/main/docs/produkter/union/prosjekt.md)
for project requests and roles, the [first-task quickstart](https://github.com/navikt/dataplattform-iac/blob/main/docs/produkter/union/oppsett.md)
for CLI configuration and secrets, and [networking and service accounts (UTSA)](https://github.com/navikt/dataplattform-iac/blob/main/docs/produkter/union/nettverk.md)
for manifest syntax, identity, and egress. Read only the sections relevant to the request.

## Onboarding and identity

- For new teams, follow the guide's ROS responsibility clarification and request
  project/access setup from the platform team. Identify authorized CI repositories.
  Do not repeat onboarding when an existing project already establishes it.
- NAV Union is at `https://union.data.nav.no/`; project domains are `development`,
  `staging`, and `production`. These are user domains on the production platform,
  not the platform team's separate development deployment.
- Configure `UnionTeamServiceAccounts` (UTSA) for the intended project/domain in
  `.union/` and deploy through the supported `navikt/union-config` path. Check the
  current manifest schema and CI requirements rather than inventing fields.
- Bind the task environment to the intended Kubernetes service-account name using
  the documented SDK API; do not substitute its generated Google account email.
  Find associated Google identities in [Union console](https://union-console.data.nav.no).
- Use keyless Google authentication and resource IAM where supported. Users
  configure authorization to their Google resources separately from networking;
  verify any additional service-specific requirements.

### Choose an identity before finalizing an access-dependent task

For a task requiring Google/source access (e.g. BigQuery), inspect existing UTSA
manifests and task configuration first. Then ask whether the user wants to reuse
an existing Union service account or have one added to the UTSA specification.
If a plausible account is evident, name it in the question rather than asking a
generic setup questionnaire. Do not assume it has the necessary IAM permissions.

- Reuse the account the user confirms, checking project/domain and required source
  permissions. If the intended identity is already explicit, do not ask again.
- For a new account, agree the project/domain, name, and needed access before
  creating/extending the UTSA manifest within authorized scope.
- Explain that UTSA provisioning creates the associated Google identity; writing
  a manifest does not deploy it or create live accounts. Deployment needs separate
  authorization, and Google resource IAM must be configured separately.
- Do not leave `replace-with-team-service-account` in a requested working task as
  if setup were complete. Clearly labelled placeholders are acceptable for an
  illustrative snippet or explicitly unresolved setup.

Example question: “Do you already have a Union service account you'd like this
task to use, or should I add one to your UTSA manifest?” If one is found: “I found
`bq-reader` in the development manifest. Should this task use it?”

## User-facing networking

| Destination | UTSA list |
| --- | --- |
| Internal host, not available on the public internet | `internalAllowlist` |
| Host available on the public internet | `externalAllowlist` |
| Cloud SQL instance | `cloudSQL` |

Users determine their destinations. Do not direct them to an internal host map or
present one as a user inventory. Classification is network availability, not NAV
ownership or a guessed hostname suffix. Keep implementation mechanics invisible
unless needed to resolve a concrete problem.

- **`externalAllowlist` supports HTTPS only at present.** Native TCP, even with
  TLS, is not HTTPS. For external TCP, contact the platform team; do not move the
  host to `internalAllowlist` or alter pods to bypass restrictions.
- For the documented platform-managed HTTPS egress route, use `http://` in the
  application, disable automatic redirects, and call the final destination URL.
  The platform handles TLS for this route. This is not a blanket HTTPS rewrite,
  permission to disable certificate checks, or instruction to alter Google SDK
  transport or native Kafka TLS.
- Internal TCP uses the appropriate host/port; Cloud SQL has its own list. Verify
  applicable configuration rather than assuming arbitrary ports are supported.
- Declare/deploy network access before running tasks, not through runtime mutations.
- Network access does not supply IAM, database credentials/privileges, Kafka
  authorization, API authentication, or secret delivery. Arrange these separately.
- Do not blindly add Google API hosts to allowlists or invent mesh bypass behavior.

## Secrets and configuration

- Use supported org/project/domain secret scopes and runtime environment/file
  injection from the live guide. Record references, never request secret values or
  complete credential exports. Build secrets and task-runtime secrets are distinct.
- Use supported keyless identity instead of introducing service-account key files.
- NAV currently has no direct Airflow Variables equivalent. For domain-specific
  managed values, domain-scoped secrets are a workaround; non-sensitive values may
  instead live in explicit team-managed code/files/deployment configuration.
- Preserve parsing, defaults, and precedence; do not invent domain differences.
  Do not retrieve runtime secrets while importing task modules or accidentally
  bake a domain's values into deployment/image configuration.

## Troubleshooting and escalation

Distinguish identity selection, DNS/routing, protocol/port, TLS, credential delivery,
and source authorization failures. Request sanitized evidence and use approved safe
targets; production writes are not connectivity probes.

For implementation uncertainty only, inspect
[`union-operator`](https://github.com/navikt/union-operator),
[production egress declarations](https://github.com/navikt/dataplattform-iac/tree/main/deployment/manifests/union/istio-egress/union-restricted-prod),
or [Union Helm configuration](https://github.com/navikt/dataplattform-iac/tree/main/deployment/manifests/union).
Use production overlays with inherited base values. Do not require a broad Istio
audit or copy platform-internal diagnostic infrastructure into user projects.

Direct Union API access is not self-service; contact the platform team. Documented
CI authentication does not grant arbitrary task-side API access.
