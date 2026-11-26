# Union skills for Nav

Agent skills for working with Union/Flyte on Nav's self-hosted platform.

| Skill | Use it for |
| --- | --- |
| [`union-nav`](skills/union-nav/SKILL.md) | Creating, configuring, deploying, and troubleshooting Nav Union workloads. |


## Install directly from GitHub

The installer needs Bash and takes a **skills directory** as its destination. It
copies each selected skill as a subdirectory, including `SKILL.md` and its
references. It does not edit agent configuration or replace an existing skill
without confirmation.

### OpenCode

This installs `union-nav` from `navikt/union-skills` into the current project's
OpenCode skills directory, without cloning the repo:

```bash
(set -o pipefail; curl -fsSL https://raw.githubusercontent.com/navikt/union-skills/main/install.sh | bash -s -- .opencode/skills union-nav)
```

To install all skills globally for OpenCode:

```bash
(set -o pipefail; curl -fsSL https://raw.githubusercontent.com/navikt/union-skills/main/install.sh | bash -s -- "$HOME/.config/opencode/skills" --all)
```

### GitHub Copilot

Run this from the root of your project to install `union-nav` for Copilot in
VS Code or Copilot CLI:

```bash
(set -o pipefail; curl -fsSL https://raw.githubusercontent.com/navikt/union-skills/main/install.sh | bash -s -- .github/skills union-nav)
```

To install all skills for your user across projects:

```bash
(set -o pipefail; curl -fsSL https://raw.githubusercontent.com/navikt/union-skills/main/install.sh | bash -s -- "$HOME/.copilot/skills" --all)
```

If your GitHub CLI supports [`gh skill install`](https://cli.github.com/manual/gh_skill_install),
you can also install directly without piping a script into Bash:

```bash
gh skill install navikt/union-skills union-nav --agent github-copilot --scope project
```

### Pinning and private access

The installer downloads and unpacks a GitHub archive using `curl` and `tar`, then
cleans up the temporary files. Only pipe code you trust into Bash. For a pinned
install, replace `main` in the URL with a commit SHA and pass `--ref <SHA>` before
the destination, using that same SHA.

For a private repository, use GitHub CLI (`gh`) authenticated with read access:

```bash
(set -o pipefail; gh api -H 'Accept: application/vnd.github.raw+json' 'repos/navikt/union-skills/contents/install.sh?ref=main' | bash -s -- --github-auth .opencode/skills union-nav)
```

For Copilot, use `.github/skills` instead of `.opencode/skills` in that command.

### Install from an existing checkout

```bash
bash install.sh .opencode/skills union-nav
```

For another agent or a custom location, pass the directory it uses to discover
skills. To install all skills, omit the skill ID or pass `--all`. In OpenCode,
mention `@union-nav` to load it explicitly.

### Update an installed skill

Rerun the same Bash install command with the newer revision. If selected skills
are already installed, the installer lists them and asks whether to replace them.
Answer `y` to replace the full directories, including any locally edited files.
Back up local edits you want to keep. Press Enter to decline. If you decline or
there is no interactive terminal, nothing is installed or replaced.
