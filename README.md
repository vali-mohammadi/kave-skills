# kave-skills

Agent skills I use in my own client and engineering work. They run in Claude Code and other agents that read `SKILL.md` files.

```bash
npx skills add vali-mohammadi/kave-skills
```

## What is in here

| Skill | What it does |
|-------|--------------|
| [`client-project-kickoff`](skills/client-project-kickoff/SKILL.md) | Turns a signed scope of work into the files a delivery team needs: folder structure, a brief in two languages with the commercial terms removed, a context file for the agent, a decision log and starter tracker boards. |
| [`graph-notation`](skills/graph-notation/SKILL.md) | A short notation for step plans. It compiles to a Mermaid graph and a JSON plan that I approve before anything runs. |
| [`grok-orchestrator`](skills/grok-orchestrator/SKILL.md) | Runs an approved plan layer by layer across headless CLI sessions, with a pass or fail check after each step. |
| [`chart-thinking`](skills/chart-thinking/SKILL.md) | Draws a tradeoff or a mechanism as a chart while we work, so I learn the model behind it. |

## Parts I would point you to

### Keeping commercial terms out of team documents

A delivery team needs the scope and the exclusions. It should not see fees, payment terms or the signatory's contact details.

[`redaction-audit.sh`](skills/client-project-kickoff/redaction-audit.sh) scans the generated markdown for the exact strings from the contract and for common patterns such as currency amounts, emails and contract ids. It prints `CLEAN` or `FAIL` and exits non-zero when it finds something. It runs on both GNU and BSD tools.

### Right-to-left PDFs that keep English in order

I write briefs in Persian and English. With XeLaTeX and `babel`, a single English word inside a Persian paragraph renders fine, but two words in a row come out reversed (`Meridian Labs` becomes `Labs Meridian`).

[`ltr-runs.lua`](skills/client-project-kickoff/ltr-runs.lua) is a Pandoc filter that finds each run of Latin text, also when it is glued to Persian punctuation, and wraps it so it keeps its order. On a left-to-right document it does nothing, so one build command handles both languages. [`MECHANICS.md`](skills/client-project-kickoff/MECHANICS.md) explains why I check the result as an image: `pdftotext` returns right-to-left text in visual order, so a text check cannot catch this bug.

### Plans I approve before they run

| Operator | Meaning | Example |
|----------|---------|---------|
| `@Ns` | Step timeout | `analyze @60s` |
| `!` | Hard gate, stop the plan on failure | `staging deploy !` |
| `~ condition` | Loop until the condition holds, with a limit | `fix ~ pass` |
| `*N` | Repeat independently | `draft *3` |
| `&` | Run in parallel | `test & lint` |
| `\|` | Branch on a condition | `complexity > 5? \| direct` |
| `>>` | Merge the results | `report >>` |

Nothing runs until I approve the graph. During the run, each check must answer `PASS` or `FAIL` as its first word. An empty or cut-off answer counts as `FAIL`, and an unclear branch takes the safe side.

### Improving a skill by scoring it

[`program.md`](program.md) is a loop for improving one skill at a time, based on the idea in [`karpathy/autoresearch`](https://github.com/karpathy/autoresearch). An agent changes the skill on its own branch, scores it from 0 to 10 on a fixed rubric, and logs whether the change is kept or thrown away.

## License

MIT
