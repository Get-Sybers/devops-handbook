# Ansible standards

**Premise:** These rules govern every collection, role, and playbook in the ecosystem.

1. Layout & Style
  a. Namespace
  b. naming convention
  b. Repo layout
  c. fact prefixes

2. Variables
3. Constants
4. Secrets (vault)
5. Become (Privlidge Escalation)
6. Idempotence
7. Reuse
  a. pinning [versional control | dependency tracking] 
  b. Importting
  c. Exporting
8. Linting
9. Documentation
10. CI enforced conformance.

Appendix:
- Allowed mechanisms for linting
- Allowed mechanism for importing



One sentence governs the rest: **a role performs actions and a playbook decides which run; every
value arrives through the native variable system; every task is idempotent and honest about
change.**

## 1. Namespace, naming, and layout

The galaxy namespace follows the organisation name (underscore — the one place it cannot take a
hyphen). A collection uses the native `ansible_collections/<namespace>/<name>/` layout, and the
directory name, the declared `name`, and the prefix every role is named with all agree — one
fully-qualified name, no second spelling.

## 2. Collection must-haves

| File | Rule |
|---|---|
| `galaxy.yml` | each dependency bounded `>=x.y.z,<next-major`; `license` matches the repo `LICENSE` |
| `meta/runtime.yml` | one `requires_ansible` floor, agreeing with every role's `min_ansible_version` |
| `requirements.yml` | the single source of pinned versions — every dependency an exact `X.Y.Z`, never a range, `:latest`, or a branch |
| `README.md` · `CHANGELOG.md` | how it is consumed; Keep a Changelog |
| `.ansible-lint` | `profile: production` |

Every pinned version lives in `requirements.yml` and nowhere else; scripts and bootstrappers read
it rather than carrying their own copy. `molecule/` is `build_ignore`d from the artifact.

## 3. Role must-haves

Every role, without exception, ships: `meta/main.yml` (with `galaxy_info` and an explicit
`dependencies:` list), `meta/argument_specs.yml` (every input typed and described),
`defaults/main.yml` (a self-contained default for each input), `tasks/` (split by stage),
`molecule/default/` (a scenario with a committed real fixture, plus `converge`/`verify`/`prepare`),
and a `README.md`. A role resolves and tests in isolation from its own metadata — a dependency on
another role is **declared**, never left for `roles_path` to satisfy.

## 4. Variables — the native system only

Every variable enters through native precedence and nothing else:

- **`defaults/main.yml`** — overridable inputs, each mirrored in `argument_specs.yml`.
- **`vars/main.yml`** — true constants only.
- **`group_vars/`** — shared identities, defined once and referenced by the roles that need them.
- **`host_vars/`** — per-host values.
- **`-e` / vault** — run-time overrides, which win over all of the above.

Two prohibitions make this concrete:

- **No inline `vars:`** on a play, a role invocation, or a task.
- **`set_fact` is only for values genuinely computed from runtime facts** — never to declare,
  default, or assemble configuration the precedence layers should own.

Static reference data is a declaration in these layers, or a data file loaded with `vars_files` /
`include_vars` / a `lookup` — never assembled inside a task.

## 5. The role acts; the playbook decides

A task performs one action and carries no branching logic. Which actions run is decided in the
playbook — a thin, single-purpose wrapper. Orchestration stays out of roles; actions stay out of
playbooks.

## 6. Don't repeat roles

A task sequence needed by more than one role is factored into one role the others delegate to and
declare as a dependency. Copying tasks between roles is a defect. Parameterise the shared role;
do not fork it.

## 7. Idempotence and honest change

Every task is idempotent: re-running a play changes nothing when nothing needs changing. Prefer a
module's own idempotence; otherwise gate with `creates`/`removes` or a `changed_when`/`failed_when`
tied to a real result. A blanket `changed_when: false` used to hide noise is not allowed. Molecule
proves this — a second `converge` reports zero changed.

## 8. Native modules over shell

Use a module wherever one exists (`ansible.builtin.*` and the collection's declared dependencies).
`command:`/`shell:` is a last resort — a liveness probe, or an operation with no module — always in
argv form, with `changed_when` set and a lint waiver naming the reason. Where a raw invocation is
unavoidable it is confined and identical everywhere it appears, never scattered ad hoc.

## 9. Inventory and secrets

The controlled host set is static inventory; what varies is discovered at run time, not hard-coded.
Secrets are generated once and read back thereafter, overridable, and never committed: a gitignored
per-host store, every secret-bearing task `no_log`, and the store excluded from inventory parsing.

## 10. Validate inputs and contracts natively

Assert a role's required inputs at its entry with a clear `fail_msg`. Validate external or
structured data against a schema with a native module (`ansible.utils.validate`), not a shelled-out
script. Bad input is a clean diagnostic, never a crash midway through a run.

## 11. Task conventions

- One naming form everywhere: `<role>-<stage> | lowercase description`, entry files and shared
  roles included.
- `block`/`rescue` around a fallible sequence surfaces one diagnostic; `block`/`always` cleans up on
  every exit path.
- `no_log` on anything secret-bearing.

## 12. Testing and assertions

Every role has a molecule scenario whose `verify.yml` asserts with `ansible.builtin.assert`, each
assertion an explicit `that:` with a `fail_msg`. Every scenario asserts idempotence (a second
`converge` reports zero changed), that the expected outputs exist, and that any produced
summary or interface carries its required keys. Every role has a negative scenario — a missing
input or a failing step resolves to a controlled skip or a clean error, never an uncaught crash.
Fixtures are committed and real.

## 13. The two scripted mechanisms

**`conform` — the gate.** One command, exit non-zero on any failure, run by CI and locally:
`ansible-lint --profile production`, `molecule test` for every scenario, schema validation of any
data contracts, the structure/naming/must-have checks of §1–§3 and §11, and the pin check (every
`galaxy.yml` dependency has an exact `requirements.yml` pin, and no version literal lives outside
it).

**`upgrade` — raise to the ceiling.** One command that raises every collection pin to the highest
release within its `galaxy.yml` bound and `ansible-core` to the highest within `requires_ansible`,
then runs `conform`; changes land only if `conform` passes. Those bounds are the only thing that
holds a version back.

## 14. Repository hygiene

`LICENSE` matching `galaxy.yml`, `.ansible-lint`, `README.md`, and `CHANGELOG.md`.

## 15. Enforcement

`conform` runs in CI on every collection; nothing merges red. A rule `conform` cannot yet check is
a gap to close, not an exemption.

---

# Part II: extended standards

Everything above holds. Part II adds the mechanics that keep content robust, secure, and reusable,
drawn from Red Hat's *RHEL Automation with Ansible* (RH294) and mapped so that nothing here costs a
subscription. One sentence governs this part: **the controller is the source of truth, the managed
host is never trusted to volunteer its own configuration, and every tool named below is free.**

Sections flag which §1–§15 rule they extend, so this reads as one standard rather than a second
one. Where Part II names a checkable rule, it is a gap for `conform` to grow into (§15), not an
exemption.

## 16. YAML and playbook style (standards)

The lint profile is the law; this section is what it enforces, stated once so reviews do not
relitigate it.

- Two spaces per level, spaces only, never a tab. A file starts with `---`. The trailing `...` is
  optional and omitted.
- Module arguments are a YAML mapping, one `key: value` per line, never the inline `k=v` form.
- Every play and every task carries a `name:`. An unnamed task is a defect, not a shortcut: the
  name is the line a reader and a failing run both read first.
- Booleans are `true`/`false`, lower case. Pick one spelling for the repo and let yamllint's
  `truthy` rule hold it; do not mix `yes`/`no` into the same tree.
- Quote any scalar that starts with a character YAML reads as syntax: `{`, `[`, `*`, `!`, `&`, `%`,
  `@`, or a leading `#`, and quote a bare `:` inside a value. A host pattern with `*`, `!`, `&`, or
  `:` is single-quoted for the same reason.
- One blank line separates tasks; arguments stack vertically under the module. Comment the
  non-obvious with `#`. No trailing whitespace, no run of blank lines (both are lint failures and
  both are noise in a diff).
- A line that must run long (a compound `when:`, a templated string) is folded with `>` or split
  across lines, not left to wrap.

## 17. Fully-qualified names, everywhere (extends §1, §8)

Every module and action reference is its FQCN: `ansible.builtin.copy`, not `copy`;
`ansible.posix.firewalld`, not `firewalld`. Short names still sometimes resolve, which is exactly
the problem: the same short name can resolve to two different modules in two collections, and the
one that wins depends on what is installed. FQCN removes the ambiguity and makes the dependency in
`galaxy.yml`/`requirements.yml` (§2) legible at the call site. The `fqcn` lint rule enforces this;
there is no waiver for a builtin.

## 18. Variable naming and the fact namespace (extends §4)

§4 fixes where a variable lives. This fixes what it is called and how facts are read.

- A name starts with a letter and contains only lowercase letters, digits, and underscores. No
  dots, hyphens, or leading digit (those are not valid identifiers and break templating). `web_port`,
  not `web.port` or `1st_port`.
- **Every variable a role exposes or sets is prefixed with the role name**: the `apache` role owns
  `apache_listen_port`, not `port`. This is the single most effective guard against collisions,
  because a plain `port` set by one role silently reshapes another. The prefix is the namespace that
  precedence (§4) cannot give you.
- Read facts through the `ansible_facts.*` namespace (`ansible_facts['default_ipv4']['address']`),
  never the legacy injected `ansible_*` variables. Set `inject_facts_as_vars = false` in
  `ansible.cfg` so the legacy names are gone, not merely discouraged. The reason is precedence: an
  injected fact outranks play and inventory variables, so a stray `ansible_<thing>` is a collision
  waiting to fire.
- The magic variables (`inventory_hostname`, `hostvars`, `groups`, `group_names`, `ansible_play_hosts`,
  `ansible_facts`) are read-only context. Never shadow them with a variable of your own.

## 19. Privilege, connection, and transport security (extends §9)

The controller reaches the managed host over SSH, and escalates only where a task needs it.

- Escalate narrowly. `become: true` belongs on the task or block that needs root, not blanket on the
  play. A play that installs one package and reads three files should not run every task, including
  fact gathering, as root. Set `become_user` when the target is not root. State the privilege a role
  needs in its README.
- Key-based SSH only; password auth (`ask_pass`) is a fallback for first contact, not a standing
  mode. Deploy keys with `ansible.posix.authorized_key` reading the public key through a
  `lookup('ansible.builtin.file', ...)`, and manage `known_hosts` rather than disabling host-key
  checking. `host_key_checking = false` is a lab-bootstrap exception, named and time-boxed, never a
  default.
- No secret ever reaches a command line. Arguments to `command`/`shell` are visible in the managed
  host's process table, so a password passed that way is a disclosure even with `no_log`. Pass
  secrets as module parameters from a vaulted variable (§20), and keep the secret-bearing task
  `no_log` (§9, §11).
- Connection settings (`remote_user`, `become`, `become_method`) live in the project `ansible.cfg`,
  which is the nearest config Ansible reads (project `./ansible.cfg` outranks `~/.ansible.cfg` and
  `/etc/ansible/ansible.cfg`). `ansible-config dump --only-changed` prints what you have actually
  overridden, so the effective config is auditable, not assumed.

## 20. The vault layout (extends §9)

§9 says secrets are never committed in the clear. This is the shape that keeps them readable in
review while still encrypted at rest.

- Split every secret-bearing scope into two files: a plaintext `vars` and an encrypted `vault`. The
  `vars` file holds normal variables plus pointers such as `web_db_password: "{{ vault_web_db_password }}"`;
  the `vault` file holds only the `vault_`-prefixed secrets and is encrypted with `ansible-vault`.
  A reviewer sees which secrets exist and where they are used without the ciphertext, and a diff on
  the `vars` file stays meaningful. This is the native "keep vaulted variables safely visible"
  pattern.
- Encrypt with `ansible-vault` and AES256. Prefer encrypting whole files over scattering
  `encrypt_string` output through the tree; a file is easier to rotate. Rotate with
  `ansible-vault rekey`. `ansible-vault edit` rewrites the file every time, so use `view` to read
  and only `edit` to change, or the diff churns for nothing.
- Give each vault a `--vault-id` label when more than one password is in play, so the right password
  is tried first instead of Ansible trying each in turn. The vault password itself is supplied at
  run time by `--vault-id @prompt`, a `--vault-password-file` (itself gitignored and permission-locked),
  or `ANSIBLE_VAULT_PASSWORD_FILE`. The password file is never committed.
- A role never carries a secret or site-specific value in its own `vars`/`defaults`. It declares a
  non-sensitive default and expects the play to supply the real value from a vaulted variable (§5,
  §9). Secrets are the playbook's job, not the role's.

## 21. File and template deployment (secure, robust)

Every file the automation writes declares its identity and its permissions, and a config that can
reject bad input is checked before it lands.

- `copy`, `template`, and `file` always set `owner`, `group`, and `mode` explicitly. An unset mode
  inherits whatever the umask gives, which is not a decision. Write the mode as a quoted string
  (`mode: "0644"`) so YAML does not read it as a surprising integer.
- Prefer `template` over `lineinfile`/`blockinfile` for anything with more than a line of structure.
  A template is the whole desired file, which is idempotent by construction and reviewable as a
  unit; line-editing a file the automation does not own is fragile and order-dependent. Keep
  templates in `templates/` with a `.j2` suffix.
- Template logic (`{% ... %}`, filters, `loop.index`) belongs in the template, never in the
  playbook. Open every generated config with a managed-file banner: `# {{ ansible_managed }}` plus a
  "do not edit by hand" line, and set `ansible_managed` in `ansible.cfg` so the banner is
  meaningful.
- For a config whose own tool can validate syntax, use the module's `validate:` option so a broken
  file is rejected before it replaces the live one: `visudo -cf %s` for sudoers, `sshd -t -f %s` for
  sshd_config, `nginx -t` style checks for nginx. `%s` is the temp file Ansible checks; the file only
  moves into place if validation passes. Set `backup: true` where a rollback copy is worth keeping.

## 22. Execution control and failure semantics (robust, extends §11)

§11 covers `block`/`rescue`/`always` inside a role. This is the play-level control that makes a run
safe across a fleet.

- **Dry run before apply.** `--check` reports what would change without changing it, and `--diff`
  shows the content delta for templated and line-edited files. Treat the pair as a release step. The
  caveat: a task with `check_mode: false` runs for real even under `--check`, so never set it on a
  task that mutates state, or `--check` stops being trustworthy. The modern spelling is `check_mode`,
  not the retired `always_run`.
- **Honest status drives everything downstream.** `changed_when` and `failed_when` tie a task's
  reported result to a real condition, not to the module's default (§7). A handler fires only on a
  genuine `changed` (§11), so a dishonest `changed` silently triggers restarts, and a dishonest `ok`
  silently suppresses them. `ansible.builtin.fail` with a `msg`, or `ansible.builtin.assert` with
  `that` and `fail_msg`, turns a bad state into a clean, labelled stop.
- **Fleet-level failure control.** `serial:` rolls a change through the inventory in batches so a bad
  release stops after the first batch instead of taking every host at once. `max_fail_percentage`
  and `any_errors_fatal` set the threshold at which the whole play aborts. `run_once: true` runs a
  one-time step (a migration, a notification) on a single host.
- **Transient failure, not logic failure.** `until:` with `retries:` and `delay:` is for an
  operation that is expected to converge (a service coming up, an endpoint answering), checked with a
  real condition. A long task gets `async:`/`poll:` so the connection does not block. Neither is a
  substitute for fixing a task that fails deterministically.
- **Handlers survive a mid-play failure only on purpose.** A handler notified before a later task
  fails does not run unless `force_handlers: true` is set on the play, or `meta: flush_handlers` has
  already fired it at a chosen point. Decide this deliberately for anything that must restart to
  leave the host consistent.

## 23. Fact gathering and run efficiency (robust)

A play pays for facts it gathers and for work it repeats; spend both deliberately.

- Set `gather_facts: false` on a play that uses no facts, and gather a subset
  (`gather_subset: ["!all", "min"]`, or just `hardware`, or `network`) when you need a few. On a
  large fleet, enable fact caching: `gathering = smart` plus a `jsonfile` cache plugin, so facts are
  gathered once and reused across plays rather than re-collected every run. A managed host with
  SELinux enabled needs `python3-libselinux` present before copy/file/template modules work;
  install it first rather than letting the run fail on it.
- Give the whole list to the module in one call; do not `loop` a package module one name at a time.
  `ansible.builtin.dnf: name: "{{ package_list }}"` is one transaction; a loop is one transaction
  per package and far slower. Use `loop` only where the module takes a single item per call (users,
  for instance).
- Pin state for reproducibility. `state: present` installs and holds a version; `state: latest`
  changes under you on every run and makes "changed" non-deterministic. Reserve `latest` for a
  deliberate, tested upgrade path, not as the default verb.
- `forks` in `ansible.cfg` sets how many hosts run in parallel; raise it for a large static
  inventory rather than accepting the default of five.

## 24. Reuse mechanics: import, include, tags, order (extends §5, §6)

§5 and §6 say roles are the unit of reuse. These are the native joints that compose them, and the
one rule that governs the joints: **static unless you need dynamic.**

- `import_*` is static (parsed before the run); `include_*` is dynamic (evaluated when reached).
  Default to `import_role`/`import_tasks` and `import_playbook`, because static content is visible to
  `--list-tasks`, reachable by `--start-at-task`, and can be notified by name. Reach for
  `include_role`/`include_tasks` only when the thing you are pulling in is chosen at run time: a loop
  over a list, or a path that depends on a fact. The trade is real, so make it on purpose.
- A `when:` behaves differently across the two: on an `import_*` the condition is copied onto every
  imported task; on an `include_*` it gates the single include. A loop works on `include_*`, not on
  `import_*`. These are the usual surprises; knowing which you used tells you which behaviour you
  get.
- Compose the site playbook with `import_playbook`, and keep shared task files generic by
  parameterising them (`name: "{{ package }}"`), so one task file serves many callers (§6). A task
  file is a flat list of tasks and nothing else.
- Keep play structure in one order and do not mix idioms. Prefer a `roles:` list, or run roles as
  tasks with `import_role`/`include_role`, but not both a `roles:` section and a `tasks:` section in
  the same play; the execution order (`pre_tasks` → `roles` → `tasks` → `post_tasks`, with handlers
  flushed between stages) is then obvious instead of something a reader has to reconstruct.
- Tag plays and tasks (`tags:`) so a run can be scoped with `--tags`/`--skip-tags`, and confirm the
  map with `--list-tags`. Tags are for selecting work within a correct playbook, never for smuggling
  branching logic a role should not contain (§5).

## 25. Content sourcing and supply chain (extends §2)

§2 pins versions. This says where content may come from and how its integrity is checked, which is
the other half of a trustworthy dependency.

- Install only from sources the project declares: Ansible Galaxy, a named git ref, or a local/remote
  tarball, each pinned in `requirements.yml` to an exact version, tag, or commit (§2). A `galaxy.yml`
  or `MANIFEST.json` in the source is what makes a git repo installable as a collection.
- Verify what you installed. `ansible-galaxy collection verify` checks installed files against the
  collection's manifest; where a collection is GPG-signed on Galaxy, verify the signature on install.
  A pin fixes the version; verification fixes the bytes.
- Credentials for a Galaxy/hub source never sit in `ansible.cfg`, because that file is committed.
  Put the token in an environment variable (`ANSIBLE_GALAXY_SERVER_<ID>_TOKEN`) and leave only the
  URL in the file. The `server_list` in `ansible.cfg` sets source order when more than one is
  configured.
- Prefer the free upstream of any "certified" content. The RHEL system roles ship certified as
  `redhat.rhel_system_roles` (subscription) and as the `rhel-system-roles` RPM; the identical
  upstream is `fedora.linux_system_roles` on Galaxy, free and pinnable like any other dependency
  (§2). Use it, and pin it. Full mapping in Appendix B.

## 26. The free toolchain (assistive tools and mechanisms, extends §13)

Everything the standard needs is free and installs with `pip` or a distro package. `conform` (§13)
already runs yamllint, ansible-lint, and molecule; the rest below are the tools that close the
remaining gaps, plus the built-in flags that cost nothing and catch the most.

| Tool | What it does for the standard | Install (all free) |
|---|---|---|
| `ansible-core` | the runtime, and `ansible-playbook`, `ansible-vault`, `ansible-galaxy`, `ansible-doc`, `ansible-config`, `ansible-inventory`, `ansible-test` | `pip install ansible-core` |
| `ansible-lint` | rule-based static analysis at `profile: production`; enforces §16–§18 (FQCN, YAML, naming) | `pip install ansible-lint` |
| `yamllint` | YAML style the lint profile leans on (§16) | `pip install yamllint` |
| `molecule` + `molecule-plugins[podman]` | the per-role scenarios of §12, run rootless on podman | `pip install molecule molecule-plugins[podman]` |
| `ansible-test` | collection sanity / unit / integration tests; the sanity suite is a free addition to `conform` | ships in `ansible-core` |
| `ansible-navigator` | run and inspect inside an execution environment; replaces `ansible-playbook`/`-inventory`/`-config`/`-doc` | `pip install ansible-navigator` |
| `ansible-builder` | build your own execution-environment image from an `execution-environment.yml`, so EEs cost nothing (Appendix B) | `pip install ansible-builder` |
| `podman` | rootless engine for EEs and molecule | distro package |
| `pre-commit` | runs lint/yamllint/secret-scan as a git hook, so the gate fails on your laptop before CI (Appendix C) | `pip install pre-commit` |
| `gitleaks` or `detect-secrets` | scans the tree and history for committed secrets; the check §9 implies but `conform` does not yet make | gitleaks binary / `pip install detect-secrets` |
| `antsibull-changelog` | changelog fragments assembled into the `CHANGELOG` of §2 | `pip install antsibull-changelog` |

The built-in flags are mechanisms in their own right, and free: `--syntax-check` (fast parse before
anything else), `--check` and `--diff` (§22), `--list-tasks` / `--list-hosts` / `--list-tags`,
`--step` and `--start-at-task` (§24), `-v` through `-vvvv` for graded verbosity, and `log_path` in
`ansible.cfg` (or `ANSIBLE_LOG_PATH`) to persist run output, with `logrotate` managing it if it
lands under `/var/log`. `ansible-doc <fqcn>` is the authoritative argument reference for any module,
offline.

Execution environments without a subscription: the default Red Hat EEs pull from `registry.redhat.io`
and need an entitlement, so either run `ansible-playbook` directly (the controller is the execution
environment, no image needed) or build your own EE with `ansible-builder` on a free base image and
run it under `ansible-navigator`/podman. Both paths are first-class; neither costs anything.

---

# Part III: upstream good practices

Parts I and II are the house standard. Part III folds in the one external reference RH294 itself
cites, the Red Hat Communities of Practice *Good Practices for Ansible* (GPA,
redhat-cop.github.io/automation-good-practices), which is free and goes further than an intro course
on structure, role interfaces, inventory, release, and pipeline security. These are, in the authors'
own words, "good, not best" practices: opinionated, rationale-backed, and meant to be adopted with
judgement rather than blindly. Only the deltas Parts I and II do not already cover appear here, each
flagged with the section it extends. Where GPA tensions with a decision already made above, the
tension is named, not resolved silently; that call stays yours. Where GPA assumes Ansible Automation
Platform, the cost-free equivalent is given (Appendix B).

## 27. Automation structure: landscape, type, function, component (extends §5, §6)

GPA names the layering that §5 and §6 imply. Four levels, largest to smallest:

- **Landscape**: everything deployed at once (a three-tier app, a cluster). A playbook of imported
  playbooks, one per type. This is the cost-free analog of a Controller workflow.
- **Type**: each managed host has exactly one type, applied by exactly one playbook ("web server",
  "database server"). No numbered playbooks run in sequence by hand.
- **Function**: a role, the reusable unit. A function reused across types is written once (this is
  §6).
- **Component**: a `tasks/<component>.yml` file imported from the function role's `tasks/main.yml`. A
  component that outgrows one task file is promoted to its own component role, included by the
  function role.

The payoff is recombination: a new type is a new playbook that re-shuffles existing function roles,
with no code copied (§5, §6). Functions exist for reuse, components for maintainability. Break the
layering only for a reason stated openly to the team, never by accident. The guidepost behind it is
the Zen of Ansible (declarative over imperative, focus avoids complexity, if it is hard to explain it
is a bad idea); worth reading once.

## 28. The role as a functionality interface (extends §3, §5)

A role is a contract for an outcome, not a wrapper around one tool's commands.

- **Design for the outcome, hide the implementation.** A "time sync" role decides internally between
  chronyd and ntpd; the caller asks for synchronised time, not for a daemon. When implementations
  diverge too far to hide honestly (postfix versus sendmail), split into separate roles rather than
  forcing one.
- **Give a collection one entry point.** Present a collection as an automation application: a single
  dispatcher role that takes a list of actions and orchestrates the internal roles, so a consumer
  never names internal roles or `tasks_from` files and the internals can change without breaking the
  caller. This is the GPA preference, and it sits in tension with §3 and §6, which have a role
  declare its role dependencies in `meta/main.yml`. The trade is real: §3 buys explicit resolution
  and isolated per-role testing; GPA buys loose coupling and freedom to refactor internals. Decide
  per collection, and where you do use meta dependencies keep them few, because deep dependency trees
  are exactly what GPA warns against.
- **Providers.** A role supporting more than one implementation takes a `<role>_provider` input.
  Unset, it detects the running provider and keeps it rather than surprising the operator by
  switching; with none running it picks by OS. Export `<role>_provider_os_default` so a caller can
  pin `<role>_provider: "{{ <role>_provider_os_default }}"` and get a consistent choice across OS
  versions without naming the value (lazy evaluation makes this work).
- **Platform and version data in `vars/`, not in `when:`.** Do not branch on distribution inside
  tasks (§8). Put per-distribution values in `vars/<os>.yml` and load them at the top of
  `tasks/main.yml` with `include_vars` over a least-to-most-specific list (`<os_family>.yml` →
  `<distribution>.yml` → `<distribution>_<major>.yml` → `<distribution>_<version>.yml`), guarded by
  `when: <file> is file`. Gather only the facts the role needs first (`gather_subset: min`, §23).
  Always give the include an absolute `{{ role_path }}/vars/...` path so an including role cannot
  shadow the file. For a one-time platform task, use `lookup('first_found')` most-specific-first with
  a `default.yml` or `skip: true`.
- **Two prefixes, not one (refines §18).** User-facing inputs carry the role-name prefix
  (`foo_packages`, §18). Internal variables a user should never set, including anything from
  `register` or `set_fact`, get a double-underscore `__foo_` prefix, because those persist in the
  global namespace after the role ends. Modules shipped inside a role take the role prefix too.
- **`defaults/` is the single list of inputs (refines §4).** Every input gets an entry in
  `defaults/main.yml`, documented in the README. Where there is no safe default, leave the entry
  present but commented out and let the role fail fast rather than default to something dangerous, so
  `defaults/main.yml` stays the one place a consumer reads to learn the inputs. Required internal
  data and "magic" lists live in `vars/main.yml` (high precedence, not meant to be overridden), split
  as `foo_packages` (required, in `vars/`) versus `foo_extra_packages` (optional, defaults to `[]`).
  Do not paper over a missing default with a `default()` filter at the call site.
- **Never hardcode an inventory group name in a role.** A group name inside role code mingles data
  with code and limits you to one cluster per inventory. Take the host set as a variable, or make the
  group name a documented parameter, and let the inventory supply it; you can then describe many
  clusters in one inventory, which a fixed group name forbids.
- The role README states the contract: inputs and their argument specs, user-facing capabilities, the
  outcome, idempotent yes/no, and any rollback behaviour (extends §3).

## 29. Inventory and the As-Is / To-Be split (extends §4, §9)

GPA treats the inventory as a model of desired state, which sharpens §4 and §9.

- **Single Source of Truth.** Each piece of data has one authoritative home. Pull technical data
  (addresses, OS) from the system that owns it through a dynamic inventory plugin, pull organisational
  data from a CMDB, and keep in the static inventory only what lives nowhere else. Combine the sources
  into one inventory rather than maintaining copies.
- **As-Is is a fact; To-Be is a variable.** Discovered state (facts) and desired state (variables)
  must never share a name, or a run mistakes "what is" for "what should be" and does nothing where it
  should act. This is the deeper reason behind §18's rule to read facts only through `ansible_facts.*`
  and never let a variable collide with a fact. Automation is the act of making As-Is match To-Be.
- **Inventory is a directory, not a file.** Use `group_vars/` and `host_vars/` as directories of
  files, one file per topic, named after the role they steer; reserve `ansible.yml` for connection
  variables (user, become). A role's `defaults/main.yml` then drops straight into the structure. The
  payoff is fewer merge conflicts across maintainers and a layout that documents itself under `tree`.
- **Loop over the inventory; do not build lists of hosts.** A variable holding a list of hosts
  duplicates the inventory, forfeits group inheritance, forfeits `--limit`, and forfeits the
  parallelism, throttling, and batching (§22) Ansible gives you for free across inventory hosts. Put
  the hosts in groups and target the groups.
- **Restrict variable types (reinforces §4).** There are twenty-two precedence levels and no one
  holds them in their head. Keep to a small set: role `defaults/` (overridable by anything), inventory
  group then host vars (desired state), facts (current state, distinct names per above), role `vars/`
  (constants), and scoped block/task vars for loops and runtime temporaries. Avoid play and playbook
  vars and play-level `include_vars` for defining desired state, because they blur code and data; this
  is §4's "no inline vars" with the precedence rationale attached. Loading platform or provider data
  with `include_vars` inside a role (§28) is the sanctioned use and is not what this forbids.
- **Inventory vars over extra-vars.** The inventory, tracked in Git, is the non-ambiguous record of
  desired state; `-e` is bound to one run and vanishes with it. Reserve extra-vars for
  troubleshooting, validation, a guard like `are_you_really_sure: false` on a destructive play, or
  forcing a fact value in a test. This is why §4 puts `-e` at the top of precedence but not in the
  normal path.

## 30. Collections at type or landscape scope (extends §2)

- Gather roles into a collection at the type or landscape level (§27), not one collection per role.
  One cohesive unit distributes more simply, shares plugins across its roles instead of duplicating
  them per role `library/`, and gives every role a namespace that removes collisions. This is the
  structural reason behind §1's single namespace.
- For a value shared across a collection's roles, define an implicit collection variable and reference
  it from each role's `defaults/` (`alpha_db_user: "{{ mycollection_db_user }}"`), documented in the
  collection README. Each role keeps its own default, stays reusable outside the collection, and the
  shared value is set once. This complements §4's precedence rules without adding an inline var.

## 31. Git, versioning, release, and promotion (extends §2, §13, §14, §15)

The pipeline layer the house standard assumes but does not spell out. All of it is free with Git plus
CI (GitLab CI or GitHub Actions); where GPA says "Controller", read "CI job".

- **Trunk-based, short-lived branches.** One long-lived `main`; feature branches live days, not
  weeks, and merge behind required review and green CI (this is §15). Protect `main` with both.
- **Immutable tags, promoted unchanged.** Releases are semantic-versioned (`0.y.z` until the interface
  is stable, strict `X.Y.Z` for Galaxy), cut as immutable Git tags. Promote the *same* tag through
  dev, test, and prod; never rebuild per environment, and never point a production reference at
  `latest` or a branch. This is §2's pin discipline carried from dependencies up to your own releases,
  and the thing §13's `upgrade` raises against.
- **Synchronise versions across components** that ship together (extends §2, §13), and document every
  breaking change prominently where a consumer sees it before upgrading.
- **Naming (new).** Repositories `{purpose}-{type}` in lowercase with hyphens; playbook files
  verb-noun (`deploy-webapp.yml`); branches `{type}/{description}` (`fix/inventory-validation`);
  commits in conventional-commit form (`feat:`, `fix:`, `docs:`, `chore:`, `test:`). Structured
  commits and branches are what let changelog and release tooling run themselves (antsibull-changelog,
  §26).
- **Separate CI from CD.** CI tests on every push (Appendix A); CD builds and releases, gated
  separately. Put a quality gate at each promotion stage, keep a release manifest recording which tag
  is deployed where, and write the rollback step down before you need it. `conform` (§13) is the CI
  gate; promotion and rollback are the CD half the house standard had not yet named.

## 32. Security across the pipeline (extends §9, §19, §20, §25)

GPA's security section maps cleanly onto a cost-free, self-hosted pipeline, and matters most here
because the registry and pipelines are the point.

- **Secrets never enter Git, and the host enforces it.** Beyond §9 and §20: turn on the Git
  platform's push protection and secret scanning so a secret is blocked at push, not merely caught
  later, and run `gitleaks` in both pre-commit and CI (§26, Appendix C) so detection never rests on a
  single hook.
- **Rotate on a schedule (extends §9).** §9 generates a secret once and reads it back; add a rotation
  cadence and a `rekey` path (§20) so a leaked credential has a short life.
- **Least privilege, as objects not literals (extends §19).** The run holds only the access it needs.
  Keep credentials in a secret store (Vault, the CI secret store, or env-var lookups) referenced by
  name, never pasted into a playbook; this is the cost-free reading of GPA's "AAP credential objects"
  (Appendix B). Review access and run a security audit on a cadence.
- **Scan and attest every image (new, and central to this project).** For each container image the
  pipeline builds, scan it for known vulnerabilities and generate an SBOM as a release artifact, both
  free: `trivy` or `grype` for the scan, `syft` for the SBOM, `cosign` to sign the image and its
  attestations. This is the registry-side complement to `ansible-galaxy collection verify` (§25): one
  proves the collection's bytes, the other proves the image's contents and provenance.
- **Git as the audit trail.** Every configuration change lands through a reviewed, signed commit, so
  history is the record of who changed what and when (extends §15). Segment environments on the
  network so dev cannot reach prod.

## 33. Coding-style refinements (extends §16)

Smaller rules from GPA's coding-style section that §16 did not already state:

- Boolean names are positive: `webserver_enabled: true`, never `webserver_disabled: false`, so
  conditions do not become double negatives (`when: not webserver_disabled`).
- Read dictionary values with bracket notation, `item['name']`, not `item.name`: dot notation breaks
  on hyphenated keys and silently collides with Python dict methods (`count`, `copy`, `title`).
- Task names are imperative ("Ensure the service is running"). A variable in a task name goes at the
  *end* of the string only, so a reader can still grep the static part; play names take no variable at
  all, because they do not expand.
- Do not use `meta: end_play`; it aborts the run for every host. Use `meta: end_host` if you must stop
  one.
- Mark a string that must reach the target with literal braces (a regex, a config snippet, a
  Prometheus query) as `!unsafe`, so Jinja2 does not try to evaluate `{{ ... }}` inside it.

---

# Appendix A: free tool reference, as a gate

The order below is cheapest-first, which is also roughly most-failures-first. Wire it into
`conform` (§13) and `pre-commit` (Appendix C).

| Stage | Command | Catches |
|---|---|---|
| Parse | `ansible-playbook --syntax-check site.yml` | malformed YAML, unknown play keys |
| YAML style | `yamllint .` | indentation, truthy spelling, trailing space, blank-line runs (§16) |
| Lint | `ansible-lint --profile production` | FQCN, naming, risky patterns, deprecations (§16–§18) |
| Secrets | `gitleaks detect --no-banner` or `detect-secrets scan` | anything secret-bearing committed in the clear (§9) |
| Collection sanity | `ansible-test sanity --docker` (or `--venv`) | import, doc, and metadata defects in a collection |
| Role tests | `molecule test` per scenario | converge, idempotence, verify, negative (§12) |
| Supply chain | `ansible-galaxy collection verify <ns.coll>` | installed bytes vs manifest / signature (§25) |
| Dry run | `ansible-playbook --check --diff site.yml` | what a real run would change, before it does (§22) |

## Appendix B: Red Hat subscription features and their cost-free equivalents

Every row keeps the capability RH294 teaches without the subscription it assumes.

| Red Hat (subscription) | Cost-free equivalent |
|---|---|
| Ansible Automation Platform (AAP) | `ansible-core` plus the Appendix A toolchain |
| Automation Controller (web UI, RBAC, scheduling) | AWX (free upstream; needs Kubernetes) or CI-driven runs (GitLab CI / GitHub Actions) with cron / systemd timers for scheduling |
| Automation Hub (certified collections) | Ansible Galaxy plus community collections, pinned (§2) and verified (§25) |
| Private Automation Hub | `galaxy_ng` / `pulp_ansible` self-hosted, or simply a git + tarball source in `requirements.yml` |
| `redhat.rhel_system_roles` / `rhel-system-roles` RPM | `fedora.linux_system_roles` on Galaxy, the same roles, upstream and free |
| Supported EE images (`ee-minimal` / `ee-supported` from `registry.redhat.io`) | build your own with `ansible-builder` on a free base (CentOS Stream, Fedora, a Quay community image), run under `ansible-navigator`/podman |
| `ansible-navigator` default EE (entitled) | a self-built EE, or `ansible-playbook` with no EE at all |
| Red Hat Insights / `insights_client` | no drop-in; use OpenSCAP (`openscap`/`scap-security-guide`, free) for compliance scanning and your own reporting |
| `subscription-manager` / RHSM tasks | on cost-free hosts, use the distro's native repos (CentOS Stream, Rocky, Alma, Fedora); no RHSM needed |

## Appendix C: wiring it together

Local `pre-commit` so the gate fails before a push, running the same free tools `conform` uses:

```yaml
# .pre-commit-config.yaml
repos:
  - repo: https://github.com/adrienverge/yamllint
    rev: v1.35.1
    hooks:
      - id: yamllint
  - repo: https://github.com/ansible/ansible-lint
    rev: v24.9.2
    hooks:
      - id: ansible-lint
  - repo: https://github.com/gitleaks/gitleaks
    rev: v8.18.4
    hooks:
      - id: gitleaks
```

Pin each `rev:` like any other dependency (§2), and let `upgrade` (§13) raise it. CI runs `conform`
on every push and merge; nothing merges red (§15). `upgrade` runs on a schedule, lands its pin
bumps only if `conform` passes, and opens the change for review rather than committing straight to
the default branch.

## Appendix D: sources (all free)

- *Good Practices for Ansible* (GPA), redhat-cop.github.io/automation-good-practices, source
  github.com/redhat-cop/automation-good-practices. The field-practice guide RH294 cites, and the
  source for Part III; it in turn draws its role standards from the OASIS metastandards repository,
  github.com/oasis-roles/meta_standards.
- Ansible documentation, docs.ansible.com: user guide, the collection index, and `ansible-doc` for
  per-module argument specs.
- `ansible-lint` documentation and rule list, ansible.readthedocs.io/projects/lint.
- Molecule documentation, ansible.readthedocs.io/projects/molecule.
- `ansible-builder` documentation, ansible.readthedocs.io/projects/builder, and `ansible-creator`
  for scaffolding collections and roles.
- `fedora.linux_system_roles` on Ansible Galaxy, and the Linux System Roles project upstream.
- Pipeline security tools, all free: `trivy` and `grype` (image vulnerability scanning), `syft`
  (SBOM generation), `cosign` (image and attestation signing), `gitleaks` and `detect-secrets`
  (secret scanning).
- Semantic Versioning (semver.org) and the Conventional Commits specification
  (conventionalcommits.org), the schemes §31 assumes.
- RH294, *Red Hat Enterprise Linux Automation with Ansible* (RHEL 9.0, Edition 5), the source for
  Part II's mechanics.
