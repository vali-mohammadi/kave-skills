# kave-skills

Practical agent workflows, deterministic delivery guardrails, and layered execution tooling used in real client and engineering work.

```bash
npx skills add vali-mohammadi/kave-skills
```

## Included skills

| Skill | Purpose | Companion tools |
|-------|---------|-----------------|
| [`client-project-kickoff`](skills/client-project-kickoff/SKILL.md) | Turns a signed scope of work into internal delivery artifacts: drive structure, redacted bilingual briefs, an LLM context file, a decision log, and thinly seeded tracker boards. | [`redaction-audit.sh`](skills/client-project-kickoff/redaction-audit.sh), [`ltr-runs.lua`](skills/client-project-kickoff/ltr-runs.lua), [`pdf-header.tex`](skills/client-project-kickoff/pdf-header.tex), [`MECHANICS.md`](skills/client-project-kickoff/MECHANICS.md) |
| [`graph-notation`](skills/graph-notation/SKILL.md) | Compiles compact numbered step plans (`@Ns`, `!`, `~`, `*N`, `&`, `\|`, `>>`) into a Mermaid decision tree and strict `EXEC_PLAN` JSON contract for approval before anything runs. | [`NOTATION.md`](skills/graph-notation/NOTATION.md), [`EXAMPLES.md`](skills/graph-notation/EXAMPLES.md) |
| [`grok-orchestrator`](skills/grok-orchestrator/SKILL.md) | Executes an approved `EXEC_PLAN` layer by layer across headless CLI sessions with deterministic session IDs, strict first-token `PASS`/`FAIL` verifiers, and safe-default branch routing. | [`EXECUTION.md`](skills/grok-orchestrator/EXECUTION.md) |
| [`chart-thinking`](skills/chart-thinking/SKILL.md) | Maps recurring engineering and product tradeoffs onto explicit mathematical and systems diagram forms. | [`JANOSH-CATALOG.md`](skills/chart-thinking/JANOSH-CATALOG.md) |

---

## Highlights

### 1. Delivery guardrails & RTL PDF pipeline (`client-project-kickoff`)

Internal delivery teams need confirmed functional scope and explicit exclusions—never commercial fees, payment terms, or signatory contact details.

- **`redaction-audit.sh`** — POSIX/BSD-portable shell scanner that checks generated markdown files against both explicit contract literals and built-in patterns (currency figures, commercial terms, emails, contract IDs). Always prints an explicit `CLEAN` or `FAIL` verdict with non-zero exit on findings.
- **`ltr-runs.lua`** — Pandoc Lua filter for XeLaTeX + `babel` right-to-left documents (Persian, Arabic, Hebrew). Under XeLaTeX's `bidi=default`, single English words render fine inside RTL paragraphs while multi-word runs reverse (`Meridian Labs` → `Labs Meridian`), and Latin tokens fused to Persian punctuation (`Studio،`) break naive word wrappers. The filter splits mixed ASCII/UTF-8 tokens on byte boundaries, wraps maximal Latin runs in `\babelsublr{}`, and no-ops safely on LTR documents so a single build command handles bilingual pairs.
- **`pdf-header.tex` & rasterized verification** — Widens URL break points after `hyperref` loads, suppresses spurious Persian ZWNJ hyphenation, and pairs with `pdftoppm` visual checks (`MECHANICS.md`) because `pdftotext` returns RTL glyphs in visual order rather than logical reading order.

### 2. Contract-first agent orchestration (`graph-notation` + `grok-orchestrator`)

| Operator | Meaning | Example |
|----------|---------|---------|
| `@Ns` | Step timeout | `analyze @60s` |
| `!` | Hard gate — halt plan on failure | `staging deploy !` |
| `~ condition` | Loop until condition (bounded) | `fix ~ pass` |
| `*N` | Independent repeat | `draft *3` |
| `&` | Parallel fan-out | `test & lint` |
| `\|` | Conditional branch | `complexity > 5? \| direct` |
| `>>` | Converge and synthesize | `report >>` |

Nothing executes until the user approves the rendered Mermaid graph. During execution, verifier prompts enforce first-token `PASS`/`FAIL` outputs (defaulting to `FAIL` on empty or truncated responses), and routers default to the conservative `NO` branch when evidence is ambiguous.

### 3. Iterative skill evaluation (`program.md`)

Inspired by [`karpathy/autoresearch`](https://github.com/karpathy/autoresearch), [`program.md`](program.md) defines a repeatable `0–10` rubric loop (trigger clarity, completion criteria, operator coverage, concision, and cold-read execution) for iterating on compact prompt skills on isolated `autoresearch/<tag>` branches while logging keep/discard outcomes to an untracked `results.tsv`.

## License

MIT
