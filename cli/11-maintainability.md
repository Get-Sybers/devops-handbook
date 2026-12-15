# Maintainability

A CLI is a contract. Its callers — humans, scripts, pipelines, schedulers —
depend on that contract holding across releases. Maintainability is the
discipline of evolving a tool without breaking the callers that trust it.

## Flag and argument stability

A published flag is a promise. Renaming or removing it breaks every script
that uses it.

- **Add flags freely.** A new flag with a sensible default changes nothing for
  existing callers.
- **Deprecate before removing.** A deprecated flag continues to work for at
  least one major version. It prints a warning to stderr naming the
  replacement and the version it disappears. The warning is the migration
  guide.
- **Alias, don't rename.** When a flag's name ages badly, add the new name as
  the primary and keep the old name as a silent alias. Document the alias;
  remove it only after a deprecation cycle.
- **Positional arguments are ordered contracts.** Adding an optional positional
  at the end is safe. Inserting one in the middle shifts every argument after
  it and breaks callers silently.

## Output schema stability

A tool has two audiences: the human at the terminal and the script parsing its
output.

- **Human output is free to change.** Column widths, colours, wording, and
  layout improve without notice. No script should parse the default output.
- **Structured output is versioned.** The `--json` (or equivalent) schema is a
  contract. Fields are added, never removed or renamed. A breaking schema
  change increments the tool's major version. The schema is documented or
  discoverable.
- **Golden file tests pin the structured schema.** Each structured output
  format has a golden file that the test suite compares byte-for-byte. A
  schema change shows as a diff in the golden, forcing a deliberate review
  before the change lands.

## Exit codes

Exit codes are the return type of the contract.

- **0 is success. Non-zero is failure.** No exceptions, no "soft" non-zero.
- **Distinct codes for distinct failures.** A code for bad input, a code for a
  runtime error, a code for a missing dependency. The mapping is documented
  in `--help` or the man page and does not change between versions.
- **Scripts branch on exit codes.** Changing a code's meaning breaks those
  branches as silently as renaming a flag.

## Help text accuracy

Help text is the tool's API documentation. When it lies, callers break.

- **Help is generated from the spec.** Flag descriptions, defaults, and
  constraints come from the same source the parser reads. A flag that the
  parser accepts always appears in `--help`; a flag that `--help` names
  always works.
- **Examples are tested.** Every example in `--help` or the man page runs in
  CI. A broken example is a broken promise.

## Deprecation and removal

Removal is a breaking change. Deprecation is the warning that the break is
coming.

- **Warn, then remove.** A deprecated feature prints a stderr warning on every
  use, naming the replacement and the version of removal.
- **Deprecation is visible in `--help`.** The deprecated flag or subcommand
  appears with a `[deprecated]` marker, not silently hidden.
- **Changelog records every deprecation and removal.** A script author
  scanning the changelog for breakage finds it without reading every diff.

## Grammar predictability

As a tool grows subcommands, the grammar must stay learnable.

- **One pattern, all subcommands.** If the grammar is `noun verb`, every
  subcommand follows `noun verb`. Mixing `noun verb` and `verb noun` in the
  same tool splits the user's mental model.
- **New subcommands follow existing conventions.** A new command uses the same
  flag names for the same concepts (`--output`, `--quiet`, `--dry-run`) that
  sibling commands use. The user's knowledge of one command transfers to the
  next.
- **Global flags are global.** A flag that works on one subcommand and not
  another, without a clear reason, is a maintenance burden and a surprise.

## Testing for maintainability

- **Golden files for every output mode.** Human output has a golden for the
  shape (column count, header presence). Structured output has a golden for
  the exact schema. An `--update` flag rewrites the goldens when change is
  deliberate.
- **Exit code tests for every failure path.** A test asserts the code, not
  just that the tool failed.
- **Deprecation warning tests.** A test asserts that using a deprecated flag
  produces the warning and still works.
- **Round-trip tests.** Where the tool reads its own output (a config tool that
  writes and re-reads YAML, for example), a test proves the round trip is
  lossless.
