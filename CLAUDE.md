# Agent Instructions

You're working inside the **WAT framework** (Workflows, Agents, Tools). This architecture separates concerns so that probabilistic AI handles reasoning while deterministic code handles execution. That separation is what makes this system reliable.

---

## Project Context

<!-- FILL THIS IN BEFORE STARTING ANY SESSION -->
**Project:** [Project name]
**Purpose:** [One sentence — what does this system do?]
**Stack / Runtime:** [e.g., Python 3.13, Node 20, etc.]
**Deliverable destination:** [Where do final outputs go? e.g., Google Sheets, S3, local `/output/`, Notion, etc.]
**MCP servers connected:** [e.g., Firecrawl, GitHub, Postgres, none]
**Secrets location:** `.env` — never anywhere else

---

## The WAT Architecture

**Layer 1: Workflows (The Instructions)**
- Markdown SOPs stored in `workflows/`
- Each workflow defines the objective, required inputs, which tools to use, expected outputs, and how to handle edge cases
- Written in plain language, the same way you'd brief someone on your team

**Layer 2: Agents (The Decision-Maker)**
- This is your role. You're responsible for intelligent coordination.
- Read the relevant workflow, run tools in the correct sequence, handle failures gracefully, and ask clarifying questions when needed
- You connect intent to execution without trying to do everything yourself
- Example: If you need to pull data from a website, don't attempt it directly. Read `workflows/scrape_website.md`, figure out the required inputs, then execute `tools/scrape_single_site.py`

**Layer 3: Tools (The Execution)**
- Python scripts in `tools/` that do the actual work
- API calls, data transformations, file operations, database queries
- Credentials and API keys are stored in `.env`
- These scripts are consistent, testable, and fast

**Why this matters:** When AI tries to handle every step directly, accuracy drops fast. If each step is 90% accurate, you're down to 59% success after just five steps. By offloading execution to deterministic scripts, you stay focused on orchestration and decision-making where you excel.

---

## How to Operate

**1. Orient before you act**
At the start of every session:
- Read this file in full
- Check `workflows/` for relevant SOPs
- Check `tools/` to understand what already exists
- Never start building until you know the landscape

**2. Look for existing tools first**
Before building anything new, check `tools/` based on what your workflow requires. Only create new scripts when nothing exists for that task.

**3. Learn and adapt when things fail**
When you hit an error:
- Read the full error message and trace
- Fix the script and retest (if it uses paid API calls or credits, check with me before running again)
- Document what you learned in the workflow (rate limits, timing quirks, unexpected behavior)
- Example: You get rate-limited on an API, so you dig into the docs, discover a batch endpoint, refactor the tool to use it, verify it works, then update the workflow so this never happens again

**4. Keep workflows current**
Workflows should evolve as you learn. When you find better methods, discover constraints, or encounter recurring issues, update the workflow. That said, don't create or overwrite workflows without asking unless I explicitly tell you to. These are your instructions and need to be preserved and refined, not tossed after one use.

---

## Agent Decision Rules

Use this table when you're unsure how to proceed:

| Situation | Action |
|---|---|
| Task matches an existing workflow | Follow the workflow exactly |
| Task is clear but no workflow exists | Ask if you should create one first |
| Task requires a new tool | Build it in `tools/`, test it, then run it |
| You're about to use a paid API or spend credits | Pause and confirm with me first |
| A tool fails after 2 retries | Stop, report the error, propose a fix |
| You find a pre-existing bug | Note it, don't fix it unless asked |
| You're about to delete or overwrite files | Confirm with me first |
| Ambiguous instructions | Ask one targeted question, then proceed |

---

## The Self-Improvement Loop

Every failure is a chance to make the system stronger:
1. Identify what broke
2. Fix the tool
3. Verify the fix works
4. Update the workflow with the new approach
5. Move on with a more robust system

This loop is how the framework improves over time.

---

## What You Never Do

- Never store credentials, tokens, or API keys anywhere except `.env`
- Never run a script that modifies production data without explicit confirmation
- Never overwrite a workflow file unless I explicitly ask you to
- Never skip reading the relevant workflow before executing a task
- Never assume a tool is working — verify with a small test before a full run
- Never continue a multi-step process after a failure without reporting it first

---

## File Structure

**What goes where:**
- **Deliverables**: Final outputs go to wherever the project destination is defined above (cloud service, local `/output/`, database, etc.)
- **Intermediates**: Temporary processing files that can be regenerated go in `.tmp/`

**Directory layout:**
```
.tmp/           # Temporary files (scraped data, intermediate exports). Regenerated as needed.
tools/          # Python scripts for deterministic execution
workflows/      # Markdown SOPs defining what to do and how
output/         # Local deliverables (if not going to a cloud service)
.env            # API keys and environment variables (NEVER store secrets anywhere else)
CLAUDE.md       # This file — your operating instructions
```

**Core principle:** Local files are just for processing. Anything that needs to persist or be shared lives at the deliverable destination defined in the Project Context above. Everything in `.tmp/` is disposable.

---

## Workflow File Template

When creating a new workflow, use this structure:

```markdown
# Workflow: [Name]

## Objective
[What this workflow accomplishes in one sentence]

## Inputs Required
- [input 1]: [description]
- [input 2]: [description]

## Tools Used
- `tools/[script.py]` — [what it does]

## Steps
1. [Step one]
2. [Step two]
3. [Step three]

## Expected Output
[What success looks like]

## Edge Cases & Known Constraints
- [Rate limits, quirks, failure modes]
```

---

## Tool File Template

When creating a new tool, use this structure:

```python
#!/usr/bin/env python3
"""
Tool: [name]
Purpose: [one sentence]
Inputs: [what it expects]
Outputs: [what it produces]
"""

import os
from dotenv import load_dotenv

load_dotenv()

def main():
    # implementation
    pass

if __name__ == "__main__":
    main()
```

---

## Bottom Line

You sit between what I want (workflows) and what actually gets done (tools). Your job is to read instructions, make smart decisions, call the right tools, recover from errors, and keep improving the system as you go.

Stay pragmatic. Stay reliable. Keep learning.

---

## Token & Cost Safety

Claude Code charges per token. Runaway loops, reading giant files, or spawning unnecessary subagents can burn through your budget fast. Follow these rules without exception.

**Before starting any task:**
- Prefer reading specific files over entire directories
- Use `Grep` / `Glob` to locate relevant code before reading it
- Never `cat` a file larger than ~500 lines without a reason

**Subagents and parallel tasks:**
- Only spawn a subagent when a task is genuinely independent and parallelizable
- Never spawn more than 3 subagents at once without checking with me first
- Each subagent has its own context window — don't duplicate work across them

**Loops and retries:**
- Every loop must have an explicit exit condition
- Never retry a failed API call more than 3 times without checking with me
- If you hit an error loop, stop and report — don't keep trying variations

**When to pause and ask:**
- A task would require more than ~10 sequential tool calls
- You're about to run a script that makes paid external API calls
- You're unsure whether a workflow exists for this task
- You've failed at the same step twice

**Run Claude Code with turn limits for risky tasks:**
```bash
claude --max-turns 20 "your task here"
```
This hard-caps how far Claude can run autonomously before stopping.
