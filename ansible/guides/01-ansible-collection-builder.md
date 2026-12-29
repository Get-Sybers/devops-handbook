# Building Collections

## The sanctioned build loop
1. **Scaffold with ansible-creator.** Create the skeleton for a `namespace.collection` at an init path. From the terminal this is `ansible-creator init collection <namespace>.<name> <path>`; in VS Code it is the Ansible Creator "New collection project" form. Confirm system requirements are satisfied first.
2. **Import into `.ansible/`.** Import the pinned dependencies as [Importing Content](05-ansible-importing-content.md) describes, then the collection itself with `ansible-galaxy collection install --offline --force . -p .ansible/collections`. `ansible-galaxy collection list` shows both.
3. **Add the content.** Put modules under `plugins/modules/<name>.py`, each with `DOCUMENTATION`, `EXAMPLES`, `RETURN`, and the logic.
4. **Lint before running.** Let ansible-lint flag missing required options, bad values, and best-practice breaks. In VS Code it runs on save (red/yellow squiggles, Problems tab); from the terminal run `ansible-lint`. Deeper lint-in-CI is covered in [Content Standards](02-ansible-content-standards.md).
5. **Run with ansible-navigator.** Exercise the module from a small playbook under `playbooks/` with `ansible-navigator run <playbook>`, or from VS Code via "Run Ansible Playbook via → ansible-navigator run".
6. **Iterate.** Change module code, re-lint, repeat the import of the collection itself, re-run.
