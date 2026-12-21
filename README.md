# amber-docs-action

Writes the public API of an [Amber](https://amber-lang.com) library into its README,
from the `///` doc comments that `amber docs` reads, and checks in CI that it stays up to date.

`amber docs` also lists private functions, so only the sections of `pub fun` functions are kept.
They go between two marker lines in the README, with their headings one level down:

```markdown
## API

<!-- api start -->
<!-- api end -->
```

Use at your own risk.

## In CI

Amber has to be on `PATH`, for example through
[setup-amber](https://github.com/lens0021/setup-amber):

```yaml
- uses: lens0021/setup-amber@8d238a8b042c54dc73f555fa5f25948311f5a126  # v2.3.0
- uses: chaotic-ground/amber-docs-action@<sha>  # v1.0.0
```

| Input | Default | |
| --- | --- | --- |
| `path` | `.` | Directory of the library |
| `entry` | the one `.ab` file in `path` | The file users import, relative to `path` |
| `readme` | `README.md` | The README, relative to `path` |
| `check` | `true` | `true` fails when the README is out of date; `false` rewrites it |

## Locally

`amber-docs.sh` is the whole action. It rewrites the README, or with `--check` only compares:

```sh
amber-docs.sh [--check] [--readme FILE] [ENTRY]
```

To run the version pinned in your workflow, for example from a lefthook hook:

```sh
ref=$(grep -o 'amber-docs-action@[0-9a-f]*' .github/workflows/test.yml | cut -d@ -f2)
curl -fsSL "https://raw.githubusercontent.com/chaotic-ground/amber-docs-action/$ref/amber-docs.sh" | sh -s
```

## Development

`tests/run.sh` runs the script on copies of `tests/fixture`; CI also runs the action on it.
