# example

Writes `hello, <example_name>` to `example_path`. Idempotent: a second run
reports no change. Needs root on the target to set the file owner.

## Inputs

| Variable       | Type | Default                      | Description               |
| -------------- | ---- | ---------------------------- | ------------------------- |
| `example_name` | str  | `world`                      | Name to greet.            |
| `example_path` | path | `/tmp/example-greeting.txt`  | Destination file.         |

The authoritative list is `meta/argument_specs.yml`.
