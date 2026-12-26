# Changelog

## [Unreleased]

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
