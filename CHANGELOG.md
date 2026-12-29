# Changelog

## [Unreleased]

- The Ansible section imports all content from `https://github.com` through Ansible's own mechanism,
  at a full commit and never by a manual `git clone`. Imports land in the gitignored `.ansible/` at
  the repository root, and a new guide shows the setup script that does it.
- The Ansible section treats the full-commit pin as the verification of an import, and no longer
  names `ansible-galaxy collection verify` or `ansible-dev-environment`.
- The collection template follows it: `ansible.cfg` and `scripts/setup.sh` keep every import in
  `.ansible/`. Its Molecule scenarios run in Docker and no longer in Podman, and Molecule comes from
  its GitHub repository at a full commit.
- Sections and guides are named in words, in every chapter and template, and no longer by number.
- The rules for contributors and agents ban links to AI sessions, and their IDs, in pull requests,
  commits and comments.
- The templates take nothing from outside without a checksum: Python packages come from a list with
  every checksum, collections from the full commit of a release, images by their digest. Molecule and
  the execution environment run on AlmaLinux 9. The chapter on pipelines says the same.
- The templates call BalrogsGate's workflows at an exact release, and no longer `get-sybers/.github`
  at `main`. The container template builds and scans, and publishes nothing.
- The merge rule is one ruleset for every repository, `protect main`: a pull request and a green
  `all_green`, no force-push, no deletion, nobody exempt and no approval required. The GitHub
  template holds it, and the chapters on pipelines and best practices describe it.
- Tags of the form `<folder>/vX.Y.Z` are immutable too in the GitHub template.
- Added Xcode best-practice, native-source and close-source references.
- Removed tracked Xcode user-state files and generated local state.
- Added a repository overview and layout guide.
- Added a baseline GitLab CI and merge-request template.
- Grouped supplemental Ansible workflow guides under `ansible/guides/`.
- Removed course-derived Ansible material and retained generic operational guidance.
- Standardised numbered Markdown paths and templates across root-level content folders, including cross-references.
- Removed the obsolete librarian audit snapshot and its stale conclusions.
- Removed vendor-specific Kubernetes and container-registry examples while retaining generic operational guidance.
