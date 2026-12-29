# Ansible Best Practices

Read this first. The full standards are in [ansible-standards.md](20-ansible-standards.md); this
distils the rules that matter most.

## The three laws

1. **A role acts; a playbook decides.** A role performs one concern. A playbook
   maps roles to hosts and sets execution order. Neither crosses the boundary.
2. **Every task is idempotent.** A second run reports zero changed. Molecule
   proves this — a second converge is the test. `changed_when: false` to hide
   noise is not allowed.
3. **Native modules over shell.** Use `ansible.builtin.*` and declared
   collection modules. `command` and `shell` are a last resort, always with
   `changed_when` set and a lint waiver naming the reason.

## Variables

- Values enter through native precedence only: `defaults/` → `group_vars/` →
  `host_vars/` → `-e`.
- No inline `vars:` on a play, role invocation, or task.
- `set_fact` is for values computed from runtime facts, never for configuration
  the precedence layers own.
- Every variable a role exposes is prefixed with the role name: `apache_listen_port`,
  not `port`.
- Read facts through `ansible_facts.*`, never legacy `ansible_*` variables.

## Naming

- Fully-qualified collection names everywhere: `ansible.builtin.copy`, not `copy`.
- Task names follow one form: `<role>-<stage> | lowercase description`.
- File names are lowercase-kebab-case. No spaces.
- Boolean names are positive: `webserver_enabled`, never `webserver_disabled`.

## Secrets

- Never committed in the clear. `ansible-vault` with AES256.
- Split each scope into plaintext `vars` and encrypted `vault` files.
- Every secret-bearing task carries `no_log: true`.
- No secret reaches a command line — pass through module parameters, not
  `command` arguments.
- Vault passwords supplied at runtime, never stored in the repo.

## Privilege escalation

- Enable privilege escalation only for the play or task that needs it.
- Use the narrowest account and privilege level that completes the task.
- Keep credentials out of playbook literals and command arguments.

## Execution and scale

- Gather only the facts used by the play; set a suitable `gather_subset` when the default set is
  broader than required.
- Bound concurrent changes with `serial` or `throttle` when a failure could affect many hosts.
- Tune `forks` to the controller and managed hosts, then test with a representative inventory.
- Cache facts only when repeated gathering is costly; configure expiry and protect the cache.
- Treat check mode and diff output as a preview, not a substitute for tests.

## File changes

- Use `copy` or `template` for managed files rather than shell commands.
- Set owner, group, and permissions explicitly when deploying files.
- Validate rendered configuration before activating it when the application supports validation.
- Use a staged rollout and health check for changes that can interrupt service.

## Testing

- Every role ships a Molecule scenario: converge, idempotence, verify.
- Every role ships a negative scenario — bad input resolves to a clean error,
  not an uncaught crash.
- Assertions use `ansible.builtin.assert` with explicit `that:` and `fail_msg`.
- Fixtures are committed and real.

## Dependencies

- One pin file: `requirements.yml`. Every dependency is its `https://github.com`
  repository at the full commit of a release. The pin is the verification.
- Import through `ansible-galaxy`, never a manual `git clone` or a submodule.
- Imports land in `.ansible/` at the repository root, cached there between runs
  and gitignored.
- `galaxy.yml` dependencies bounded `>=x.y.z,<next-major`.
- Versions move only through `make upgrade`, which raises to the ceiling then
  runs `make conform`. Changes land only if conform passes.

## Repository hygiene

- `LICENSE` matching `galaxy.yml`, `.ansible-lint` with `profile: production`,
  `README.md`, and `CHANGELOG.md` (Keep a Changelog).
- `conform` runs in CI on every push. Nothing merges red.
- Pre-commit hooks run the same tools locally.

## Reuse

- A task sequence used by more than one role is factored into one shared role.
  Copying tasks between roles is a defect.
- Parameterise the shared role; do not fork it.
- Static import by default (`import_role`, `import_tasks`). Dynamic include
  only when the target is chosen at runtime.
- Imported roles and playbooks are named by their fully-qualified collection
  name, never by a path into `.ansible/`.

## Event-triggered automation

- Treat each event as untrusted input. Validate its fields before using them to
  select hosts, variables, or actions.
- Keep event matching separate from the playbook that performs the change.
- Make triggered actions idempotent and safe to retry; prevent duplicate events
  from repeating non-idempotent operations.
- Limit the credentials and host scope available to an event-triggered run.
- Test event matching, invalid input, retries, and failure handling without
  requiring a live event source.
