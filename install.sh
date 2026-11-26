#!/usr/bin/env bash
set -euo pipefail

usage() {
    printf 'Usage: bash install.sh DESTINATION [SKILL_ID|--all]\n'
    printf '       bash -s -- [--github-auth] [--ref REF] DESTINATION [SKILL_ID|--all]\n'
    printf 'Remote source: navikt/union-skills (default ref: main)\n'
}

die() {
    printf 'install.sh: %s\n' "$*" >&2
    exit 1
}

confirm_overwrite() {
    local answer
    printf 'Replace the listed skill directories? Local edits will be lost. [y/N] '
    IFS= read -r answer || return 1
    case $answer in
        [yY]|[yY][eE][sS]) return 0 ;;
        *) return 1 ;;
    esac
}

replace_skill() {
    local source=$1 target=$2 staging
    # Stage the new copy beside the target before moving the old one.
    staging=$(mktemp -d "$destination/.union-skills-update.XXXXXXXX")
    mkdir -- "$staging/new"
    if ! cp -R -- "$source/." "$staging/new/"; then
        rm -rf -- "$staging"
        die "Copy failed; existing skill left unchanged at $target"
    fi
    if ! mv -- "$target" "$staging/previous"; then
        rm -rf -- "$staging"
        die "Could not move existing skill at $target"
    fi
    if ! mv -- "$staging/new" "$target"; then
        if [[ ! -e $target && ! -L $target ]] && mv -- "$staging/previous" "$target"; then
            rm -rf -- "$staging"
            die "Update failed; restored existing skill at $target"
        fi
        die "Update failed; recover the previous skill from $staging/previous"
    fi
    rm -rf -- "$staging"
}

if [[ $# -eq 1 && ( $1 == --help || $1 == -h ) ]]; then
    usage
    exit 0
fi

github_auth=false
remote=false
ref=main
if [[ -z ${BASH_SOURCE[0]:-} ]]; then
    remote=true
fi
if [[ ${1:-} == --github-auth ]]; then
    github_auth=true
    remote=true
    shift
fi
if [[ ${1:-} == --ref ]]; then
    [[ $# -ge 3 ]] || { usage >&2; exit 1; }
    ref=$2
    remote=true
    shift 2
fi

if [[ $# -lt 1 || $# -gt 2 || -z $1 || $1 == --* ]]; then
    usage >&2
    exit 1
fi

destination=$1
selection=${2:-}
if [[ $# -eq 2 && $selection != --all ]]; then
    [[ $selection =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || die "Invalid skill ID: $selection"
fi

if [[ $remote == true ]]; then
    repository=navikt/union-skills
    [[ $ref =~ ^[A-Za-z0-9][A-Za-z0-9._-]*(/[A-Za-z0-9][A-Za-z0-9._-]*)*$ ]] || die 'Expected a GitHub branch, tag, or commit SHA.'
    temp_dir=$(mktemp -d "${TMPDIR:-/tmp}/union-skills.XXXXXXXX")
    trap 'rm -rf -- "$temp_dir"' EXIT
    mkdir -- "$temp_dir/source"
    if [[ $github_auth == true ]]; then
        gh api "repos/$repository/tarball/$ref" > "$temp_dir/source.tar.gz" || die 'Could not download the GitHub archive with gh.'
    else
        curl -fsSL "https://codeload.github.com/$repository/tar.gz/$ref" -o "$temp_dir/source.tar.gz" || die 'Could not download the GitHub archive.'
    fi
    tar -xzf "$temp_dir/source.tar.gz" -C "$temp_dir/source" --strip-components=1 || die 'Could not unpack the GitHub archive.'
    source_dir=$temp_dir/source/skills
else
    source_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/skills" && pwd)
fi
[[ -d $source_dir ]] || die 'No skills directory found.'

if [[ $# -eq 1 || $selection == --all ]]; then
    skills=()
    for entry in "$source_dir"/*; do
        [[ -d $entry && ! -L $entry && -f $entry/SKILL.md ]] || continue
        skills+=("${entry##*/}")
    done
    [[ -n ${skills[0]:-} ]] || die 'No skills found.'
else
    [[ ! -L $source_dir/$selection && -f $source_dir/$selection/SKILL.md ]] || die "Unknown skill: $selection"
    skills=("$selection")
fi

# Check every selected target and get approval before installing anything.
overwrite=()
has_existing=false
for index in "${!skills[@]}"; do
    skill=${skills[$index]}
    target=$destination/$skill
    if [[ -e $target || -L $target ]]; then
        [[ ! -L $target && -d $target && -f $target/SKILL.md ]] || die "Not an installed skill directory: $target (nothing installed)"
        [[ ! $source_dir/$skill -ef $target ]] || die "Source and destination are the same: $target"
        overwrite[$index]=true
        has_existing=true
        printf 'Skill already exists: %s\n' "$target" >&2
    fi
done

if [[ $has_existing == true ]]; then
    # Bash is reading the script from stdin in a curl pipeline; ask on the terminal.
    (confirm_overwrite </dev/tty >/dev/tty) 2>/dev/null || die 'Overwrite not confirmed (nothing installed). Run in an interactive terminal to update.'
fi

mkdir -p -- "$destination"
for index in "${!skills[@]}"; do
    skill=${skills[$index]}
    target=$destination/$skill
    if [[ ${overwrite[$index]:-} == true ]]; then
        [[ ! -L $target && -d $target && -f $target/SKILL.md ]] || die "Destination changed: $target"
        replace_skill "$source_dir/$skill" "$target"
        printf 'Updated %s at %s\n' "$skill" "$target"
    else
        mkdir -- "$target"
        cp -R -- "$source_dir/$skill/." "$target/" || die "Copy failed; check the partial install at $target"
        printf 'Installed %s to %s\n' "$skill" "$target"
    fi
done
