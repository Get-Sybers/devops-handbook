# Release Workflow

This standard releases the collection to Ansible Automation Hub and Ansible Galaxy. It handles secrets, so secret hygiene is part of the job: tokens live only in CI environments (and locally in a gitignored `.env`), never in the repo or in command output.

## The sanctioned shape of release.yaml

Triggers on `release: [published]` and reuses `ansible/ansible-content-actions/.github/workflows/release.yaml@main` with `environment: release`, passing:

- `ah_token: ${{ secrets.AH_TOKEN }}`
- `ansible_galaxy_api_key: ${{ secrets.ANSIBLE_GALAXY_API_KEY }}`

Internally it runs `release_ah.yaml` then `release_galaxy.yaml`: **Automation Hub first; if the AH release fails, the Galaxy release is skipped.** Two narrower variants exist when you want one target only — AH-only via `release_ah.yaml` (needs just `ah_token`) and Galaxy-only via `release_galaxy.yaml`.

## Required environments and secrets

- Environment **`release`**: `AH_TOKEN`, `ANSIBLE_GALAXY_API_KEY`.
- Environment **`push`**: a bot token for automated PRs (e.g., a GitHub App or PAT).
- If the AH token refresh workflow exists, confirm it ran successfully before releasing.

## Pre-release checklist

1. Generate the changelog: run `antsibull-changelog` locally, open a PR, get it merged.
2. Confirm `galaxy.yml` `version:` matches the version you are about to release — that `version:` is what gets pushed to AH and Galaxy.

## Cutting the release

1. Create a new release on the Git platform.
2. New tag in the form `v<version>`, e.g. `v5.2.1`. The `v` prefix stays on the tag and is stripped in AH and Galaxy.
3. Title = the tag.
4. Paste the changelog from `CHANGELOG.rst`.
5. Publish. Watch CI: AH runs first, then Galaxy. If AH fails, Galaxy fails too.
