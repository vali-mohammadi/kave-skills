<h1 align="center">kave-skills</h1>

<p align="center">
  <b>Agent skills for client delivery and engineering work.<br>
  Commercial terms stay out of team documents, and a person approves every plan before it runs.</b><br>
  <sub>On a fixture brief with a fee, a contract id and an email in it, the audit fails with 4 groups of hits and exits 1.</sub>
</p>

<p align="center">
  <a href="https://github.com/vali-mohammadi/kave-skills/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/vali-mohammadi/kave-skills/actions/workflows/ci.yml/badge.svg"></a>
  <img alt="Bash, GNU and BSD" src="https://img.shields.io/badge/bash-GNU%20%2B%20BSD-4EAA25?logo=gnubash&logoColor=white">
  <img alt="Agent Skills (SKILL.md)" src="https://img.shields.io/badge/Agent%20Skills-SKILL.md-111111">
  <img alt="Mermaid" src="https://img.shields.io/badge/Mermaid-plans-FF3670?logo=mermaid&logoColor=white">
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-blue"></a>
</p>

https://github.com/user-attachments/assets/85878581-5e52-45f9-95c7-ecfaff7a9297

## Install

```bash
npx skills add vali-mohammadi/kave-skills
```

The skills run in Claude Code and other agents that read `SKILL.md` files.

## Try it with your coding agent

Clone the repo, open it in Claude Code or any coding agent, and paste:

```text
Walk me through this repo in 10 minutes. Show real output, not summaries.
1. Read README.md and skills/client-project-kickoff/redaction-audit.sh. In 5 sentences:
   what it scans, and why a contract id needs to be passed in by hand.
2. Run `bash tests/redaction-audit.test.sh`. Show me the leaky and the clean verdict.
3. Read skills/graph-notation/SKILL.md. Draw the plan "analyze @60s, test & lint, staging deploy !".
4. Tell me what grok-orchestrator would do on each step. Do not run it.
Don't commit, push, or touch files outside this folder.
```

<details>
<summary>A prompt for product managers</summary>

```text
Explain this repository to me like a product manager, no code, under 300 words: what each of
the four skills does, which one protects a client's commercial terms, where a person still
has to approve, and what the audit cannot catch. End with three questions to ask a team that
wants to give coding agents access to contracts.
```
</details>

## What it catches

The audit takes a folder and the exact strings from the contract. It scans every `.md` file for those strings and for common patterns. Run on 18 December 2026 on two one-file fixtures in [`tests/fixtures/`](tests/fixtures/):

| Fixture | What is in it | Command | Verdict | Exit |
|---|---|---|:-:|:-:|
| [`leaky/brief.md`](tests/fixtures/leaky/brief.md) | Scope and exclusions, plus a "Commercial" section | `redaction-audit.sh tests/fixtures/leaky "AC-2026-014"` | FAIL, 4 groups of hits | 1 |
| [`clean/brief.md`](tests/fixtures/clean/brief.md) | The same brief without the "Commercial" section | `redaction-audit.sh tests/fixtures/clean "AC-2026-014"` | CLEAN | 0 |

- **The four groups of hits are the contract term, the currency amount, the payment language and the email address.**
- **The contract id is found only because it was passed in.** The built-in patterns did not match `AC-2026-014`; without the term, the same brief fails with 3 groups.
- **It prints a verdict either way.** Silence never reads as success.

<sub>Two tiny invented documents, one run each. This shows what the script does, not how often it is right on real contracts. CI runs the same check on Ubuntu and macOS.</sub>

<details>
<summary>The real output on the leaky fixture</summary>

```text
Contract term "AC-2026-014":
  ./brief.md:10:Fixed fee EUR 48,000, invoiced Net 30 under contract AC-2026-014.

Currency amounts:
  ./brief.md:10:Fixed fee EUR 48,000, invoiced Net 30 under contract AC-2026-014.

Payment / commercial terms:
  ./brief.md:10:Fixed fee EUR 48,000, invoiced Net 30 under contract AC-2026-014.

Email addresses:
  ./brief.md:11:Signatory: jane.doe@acme.example

FAIL — review each hit above. Some may be legitimate (an asset link
containing an address, a deliberately public contact); the rest must be
removed before this folder is shared.
```

On the clean fixture: `CLEAN — no fees, payment terms, contact details, or contract IDs found.`
</details>

## What happened

| Step | |
|---|---|
| **1. The brief** | A project brief has a scope, an exclusion and a "Commercial" section with a fee, a contract id and the signatory's email. |
| **2. The audit** | `redaction-audit.sh` prints `FAIL` with the file and line of each hit and exits 1. |
| **3. The clean copy** | The same brief without the "Commercial" section prints `CLEAN` and exits 0. |
| **4. The plan** | `analyze @60s`, then `test & lint`, then `staging deploy !`. Nothing runs until the graph is approved. Each check then answers `PASS` or `FAIL` as its first word. |

## How it works

```mermaid
flowchart LR
    P["Plan in notation<br>analyze @60s<br>test & lint<br>staging deploy !"] --> G[graph-notation<br>Mermaid graph + JSON plan]
    G --> A{Person approves?}
    A -- yes --> O[grok-orchestrator<br>one layer at a time]
    O --> C{First word of<br>each check}
    C -- PASS --> O
    C -- "FAIL, empty or cut off" --> H[Stop]
```

- **client-project-kickoff** turns a signed scope of work into a folder structure, a brief in two languages with the commercial terms removed, a context file for the agent, a decision log and starter tracker boards. Then it runs the audit.
- **graph-notation** compiles a short plan to a Mermaid graph and a JSON plan. I approve the graph before anything runs.
- **grok-orchestrator** runs the approved plan layer by layer across headless CLI sessions, with a pass or fail check after each step. An unclear branch takes the safe side.
- **chart-thinking** draws a tradeoff or a mechanism as a chart while we work, so I learn the model behind it.

<details>
<summary>Right-to-left PDFs that keep English in order</summary>

I write briefs in Persian and English. With XeLaTeX and `babel`, a single English word inside a Persian paragraph renders fine, but two words in a row come out reversed (`Meridian Labs` becomes `Labs Meridian`).

[`ltr-runs.lua`](skills/client-project-kickoff/ltr-runs.lua) is a Pandoc filter that finds each run of Latin text, also when it is glued to Persian punctuation, and wraps it so it keeps its order. On a left-to-right document it does nothing, so one build command handles both languages. [`MECHANICS.md`](skills/client-project-kickoff/MECHANICS.md) explains why I check the result as an image: `pdftotext` returns right-to-left text in visual order, so a text check cannot catch this bug.
</details>

<details>
<summary>Plan notation</summary>

| Operator | Meaning | Example |
|----------|---------|---------|
| `@Ns` | Step timeout | `analyze @60s` |
| `!` | Hard gate, stop the plan on failure | `staging deploy !` |
| `~ condition` | Loop until the condition holds, with a limit | `fix ~ pass` |
| `*N` | Repeat independently | `draft *3` |
| `&` | Run in parallel | `test & lint` |
| `\|` | Branch on a condition | `complexity > 5? \| direct` |
| `>>` | Merge the results | `report >>` |

See [NOTATION.md](skills/graph-notation/NOTATION.md) and [EXAMPLES.md](skills/graph-notation/EXAMPLES.md).
</details>

<details>
<summary>Improving a skill by scoring it</summary>

[`program.md`](program.md) is a loop for improving one skill at a time, based on the idea in [`karpathy/autoresearch`](https://github.com/karpathy/autoresearch). An agent changes the skill on its own branch, scores it from 0 to 10 on a fixed rubric, and logs whether the change is kept or thrown away. The score is a self-assessment by the agent, and [`results.tsv.example`](results.tsv.example) only shows the format.
</details>

## Run it

```bash
npx skills add vali-mohammadi/kave-skills                      # install all four skills
bash tests/redaction-audit.test.sh                             # leaky must FAIL, clean must be CLEAN
bash skills/client-project-kickoff/redaction-audit.sh <folder> "<fee>" "<contract id>" "<signatory email>"
```

The audit works on both GNU and BSD tools. It exits 0 when clean, 1 on findings and 2 on a usage error.

## Known gaps

- **The audit is a safety net.** It scans `.md` files only, because generated PDFs mirror their markdown source. Some hits are legitimate and the rest must be removed by hand. Pass the exact strings from the contract.
- **Contract ids are not matched by the built-in patterns** unless they follow a label such as "engagement id" or "reference no.". Pass the id as a term.
- **There are no eval numbers.** The score in `program.md` is a self-assessment, not a benchmark of how well agents follow the skills.
- **`grok-orchestrator` needs the `grok` CLI** and runs it with `--always-approve`, so read the graph before you approve it.

Using these skills on your own documents or plans? [Open an issue](https://github.com/vali-mohammadi/kave-skills/issues/new/choose).

## Follow Agent Deployed

Agent Deployed simulates one piece of a real company, then solves its problem with AI agents.

<p>
  <a href="https://www.youtube.com/@AgentDeployed"><img alt="YouTube" src="https://img.shields.io/badge/YouTube-Agent%20Deployed-FF0000?logo=youtube&logoColor=white"></a>
  <a href="https://www.instagram.com/agentdeployed/"><img alt="Instagram" src="https://img.shields.io/badge/Instagram-Agent%20Deployed-E4405F?logo=instagram&logoColor=white"></a>
  <a href="https://www.linkedin.com/in/vali-mohammadi/"><img alt="LinkedIn" src="https://img.shields.io/badge/LinkedIn-Vali%20Mohammadi-0A66C2?logo=data:image/svg%2bxml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCI%2BPHBhdGggZmlsbD0id2hpdGUiIGQ9Ik0yMC40NDcgMjAuNDUyaC0zLjU1NHYtNS41NjljMC0xLjMyOC0uMDI3LTMuMDM3LTEuODUyLTMuMDM3LTEuODUzIDAtMi4xMzYgMS40NDUtMi4xMzYgMi45Mzl2NS42NjdIOS4zNTFWOWgzLjQxNHYxLjU2MWguMDQ2Yy40NzctLjkgMS42MzctMS44NSAzLjM3LTEuODUgMy42MDEgMCA0LjI2NyAyLjM3IDQuMjY3IDUuNDU1djYuMjg2ek01LjMzNyA3LjQzM2MtMS4xNDQgMC0yLjA2My0uOTI2LTIuMDYzLTIuMDY1IDAtMS4xMzguOTItMi4wNjMgMi4wNjMtMi4wNjMgMS4xNCAwIDIuMDY0LjkyNSAyLjA2NCAyLjA2MyAwIDEuMTM5LS45MjUgMi4wNjUtMi4wNjQgMi4wNjV6bTEuNzgyIDEzLjAxOUgzLjU1NVY5aDMuNTY0djExLjQ1MnpNMjIuMjI1IDBIMS43NzFDLjc5MiAwIDAgLjc3NCAwIDEuNzI5djIwLjU0MkMwIDIzLjIyNy43OTIgMjQgMS43NzEgMjRoMjAuNDUxQzIzLjIgMjQgMjQgMjMuMjI3IDI0IDIyLjI3MVYxLjcyOUMyNCAuNzc0IDIzLjIgMCAyMi4yMjIgMGguMDAzeiIvPjwvc3ZnPg%3D%3D"></a>
</p>

## Licence

MIT. See [LICENSE](LICENSE). To cite this work, use [CITATION.cff](CITATION.cff).
