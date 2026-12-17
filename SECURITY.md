# Security

## Reporting a problem

Report security problems privately through a [GitHub security advisory](https://github.com/vali-mohammadi/kave-skills/security/advisories/new). If that is not available to you, open an issue that says you have a security report, without the details, and you will be contacted.

## Scope

These are instructions and scripts for coding agents, not a hardened service.

- `redaction-audit.sh` is a safety net. It checks `.md` files for the strings you pass it and for common patterns. A clean result does not prove a folder is safe to share.
- `grok-orchestrator` starts headless `grok` sessions with `--always-approve`. Read the plan before you approve it, and do not point it at a repository or an environment you cannot afford to change.
- Never put a real contract, fee or personal contact detail in an issue or a pull request. The fixtures under `tests/fixtures/` are invented.
