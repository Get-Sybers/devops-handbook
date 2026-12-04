# CLI Best Practices

Standards for designing command-line tools that are consistent, discoverable,
and usable by both humans and machines.

## Grammar

A CLI follows noun-verb grammar: `tool NOUN VERB [selectors] [--params] [positional]`.

- **Nouns** name the resource: `node`, `user`, `service`, `file`.
- **Verbs** name the action: `list`, `get`, `create`, `delete`, `edit`.
- Plural aliases are accepted (`nodes ls` = `node list`).

### Global and class-specific verbs

Global verbs apply to every noun and mean the same thing everywhere. Spell and
alias them once so muscle memory carries across nouns.

| Verb | Alias | Meaning |
|---|---|---|
| `list` | `ls` | enumerate the collection |
| `get` | `show` | one item by id |
| `create` | — | make one |
| `delete` | `rm` | remove one |
| `edit` | — | change one |

Class-specific verbs live on one noun because they only make sense there
(e.g., `node select`, `file cp`). They are defined on that noun, not globally.

## The two flag kinds

Flags split into two kinds by prefix. The wrong prefix is a specific error,
not a guess.

| Kind | Form | Meaning | Takes a value | Example |
|---|---|---|---|---|
| Selector | `-name` (single dash) | names one member of a closed set | no | `-auth`, `-verbose` |
| Param | `--name value` (double dash) | a typed parameter | yes | `--node pve1`, `--limit 50` |

Selectors combine freely (`-auth -sysmon`). `--name=value` is accepted for
params.

### Selectors are data-driven

Selectors live in one dictionary per noun. Every key becomes a `-selector`
flag automatically, appears in `-h`, and is validated at parse time. Add a key
to the dictionary and the flag exists with no other change.

## The list wildcard

`list` treats an omitted selector as a wildcard: show everything. What
"everything" means depends on the noun.

Mutating verbs (delete, clear, edit) do not get the wildcard default. They
require an explicit scope so destructive operations never fire cluster-wide by
accident. An explicit `--scope all` overrides when you mean it.

## Context and selection

A `select` verb sets persistent client-side context (e.g., current node,
current namespace). Subsequent commands scope to the selection. An explicit
flag overrides it for one call. `--scope all` opts back out to the full set.

## Output schema

### Views

| View | Purpose | When |
|---|---|---|
| Default | 4–6 columns, scannable at terminal width | interactive use |
| `-o wide` | every column including secondary timestamps, hashes, full IDs | investigation |
| `-o json\|yaml` | full fidelity, raw values, no truncation | scripts, pipes, machines |
| `-q` | identifiers only, one per line | piping into other commands |
| `--no-headers` | strip the header row | scripts that parse columns |

### Column rules

1. **Column 1 is always the selector.** The exact string you hand back to the
   tool for another command.
2. **Default view stays lean.** Secondary timestamps, hashes, and verbose
   detail live in `-o wide`, not the default.
3. **Contextual columns appear and hide.** A `NODE` column appears when output
   spans multiple nodes and hides when a single node is selected. No column
   repeats a value you already pinned.
4. **Headers are UPPERCASE**, space-padded, no borders or pipes.

### Time

- All times are ISO 8601, UTC, to seconds: `2026-10-04T09:14:02Z`.
- Logs carry milliseconds where the source provides them.
- `--tz local` shifts display to the host timezone. UTC is the default so
  cross-host correlation needs no mental math.
- Durations become instants: uptime is shown as the boot timestamp, not `6d`.
  The absolute instant is what correlates across hosts.

### Values

- **Sizes humanized** in the default view (`1.2 KiB`, `54 MiB`). Raw bytes in
  `-o wide`.
- **Long values truncated** in the default view. Full value in `-o wide`.
- **States are one lowercase word** (`running`, `failed`, `up`, `enabled`),
  colourised only on a TTY, never when piped.
- **Sentinels are consistent.** `-` for not-applicable, `never` for an event
  that has not happened.

### Counts

Two different quantities, two different headers:

- **Total count** keeps a plain noun: `count`.
- **Distinct count** takes the prefix `n-<field>`, lowercase: `n-members`,
  `n-src`. The lowercase deliberately breaks the UPPERCASE header rule — a
  count should not read as a field.

## Error messages specify the fix

An error names what went wrong and what to do instead:

- Wrong prefix: `--auth takes no value; "auth" is a selector, use -auth`
- Missing value: `--node needs a value <node>|all`
- Unknown noun: `unknown noun "bogus"`
- Wrong arity: `file cp expects 2 positional arg(s), got 1`

Never just "invalid argument."

## Help is generated from the spec

Each verb declares a spec (its selectors, params, and positional count). `-h`
renders that spec. The help text, the validation, and the flag parsing all
derive from one declaration. There is no separately maintained usage string.
