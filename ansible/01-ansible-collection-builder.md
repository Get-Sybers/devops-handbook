# Building Collections

## The sanctioned build loop
1. **Scaffold with ansible-creator.** Create the skeleton for a `namespace.collection` at an init path. From the terminal this is `ansible-creator init collection <namespace>.<name> <path>`; in VS Code it is the Ansible Creator "New collection project" form. Confirm system requirements are satisfied first.
2. **Install editable with ade.** From the collection directory run `ade install -e .`. This puts the collection on Ansible's paths and makes module code changes take effect live, the way `pip install -e` does. Verify with `ansible-galaxy collection list` — the new collection should appear.
3. **Add the content.** Put modules under `plugins/modules/<name>.py`, each with `DOCUMENTATION`, `EXAMPLES`, `RETURN`, and the logic. Because the install is editable, you can edit and re-run without reinstalling.
4. **Lint before running.** Let ansible-lint flag missing required options, bad values, and best-practice breaks. In VS Code it runs on save (red/yellow squiggles, Problems tab); from the terminal run `ansible-lint`. Deeper lint-in-CI belongs to Standard 02.
5. **Run with ansible-navigator.** Exercise the module from a small playbook under `playbooks/` with `ansible-navigator run <playbook>`, or from VS Code via "Run Ansible Playbook via → ansible-navigator run".
6. **Iterate.** Change module code, re-lint, re-run. The editable install picks up changes with no reinstall step.
