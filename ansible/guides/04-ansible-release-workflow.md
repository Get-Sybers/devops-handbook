# Release Workflow

This guide covers publishing a collection to Ansible Galaxy. The API key lives in
the CI secret store, never in the repository or command output.

## Release workflow

The release workflow builds the collection from the tagged commit, runs the
conformance gate, and publishes the resulting artifact to Galaxy only after the
gate passes.

## Publishing

- Keep the collection version in `galaxy.yml` aligned with the release tag.
- Build the artifact with `ansible-galaxy collection build`.
- Publish only the validated artifact, using a protected Galaxy API key.
- Record user-facing changes in the collection changelog before publishing.
