# Contributing

Issues and pull requests are welcome.

## Before you start

- For anything larger than a small fix, open an issue first so we can agree on the change.
- A skill is a folder under `skills/` with a `SKILL.md`. Its front matter needs `name` and a `description` that says when to use it. A new skill must also be listed in `.claude-plugin/plugin.json`.
- Shell scripts must work on GNU and BSD tools (Linux and stock macOS). Use `grep -E` and `grep -F`, never `grep -P`.

## Run the checks

```bash
shellcheck skills/*/*.sh tests/*.sh
bash tests/redaction-audit.test.sh   # leaky fixture must FAIL, clean fixture must be CLEAN
```

CI runs the same two checks. The audit test runs on Ubuntu and macOS.

## Changing the audit

If you add a pattern to `redaction-audit.sh`, add a line to `tests/fixtures/leaky/brief.md` that it should catch, and keep `tests/fixtures/clean/brief.md` clean.

## Improving a skill

[`program.md`](program.md) describes the loop I use: change one skill on its own branch, score it from 0 to 10 on the fixed rubric, and log whether the change is kept or thrown away.
