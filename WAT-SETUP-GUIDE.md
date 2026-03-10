# WAT Project Setup Guide

Complete setup flow for any new WAT (Workflow · Agent · Tools) project.

---

## What You Need First

Two files from this session — keep them somewhere permanent so you can reuse them on every project:

- `CLAUDE.md` — the agent's operating instructions
- `wat-init.sh` — the init script that builds everything

---

## Step 1 — Create Your Project Folder

Open Terminal and run:

```bash
mkdir storymaker_project
cd storymaker_project
```

> You are now in the project root. Every command from here runs from this location.

---

## Step 2 — Copy In Your Two Files

Drop `CLAUDE.md` and `wat-init.sh` into `my-project/`. Nothing else needs to be there yet.

```
my-project/
├── CLAUDE.md
└── wat-init.sh
```

---

## Step 3 — Run the Init Script

```bash
bash wat-init.sh
```

When it finishes you'll see a summary printout confirming everything that was created. Your folder now looks like this:

```
my-project/
├── CLAUDE.md
├── wat-init.sh
├── .env                        ← fill in your API keys
├── .env.example
├── .gitignore
├── tools/
│   ├── check_env.py            → validate required .env vars
│   ├── http_client.py          → GET/POST with retries + backoff
│   ├── file_io.py              → read/write JSON, CSV, text
│   ├── run_log.py              → structured run logger
│   └── rate_limiter.py         → API rate limit protection
├── workflows/                  ← Claude builds SOPs here
├── output/                     ← deliverables land here
├── .tmp/                       ← scratch space (gitignored)
├── logs/                       ← audit trail (gitignored)
├── .claude/
│   ├── settings.json           ← hooks config
│   └── hooks/
│       ├── block_dangerous_bash.py
│       ├── block_sensitive_files.py
│       ├── format_on_save.py
│       ├── log_tool_usage.py
│       ├── auto_commit.py
│       └── notify.py
└── .github/
    ├── dependabot.yml
    └── workflows/
        ├── ci.yml
        └── security.yml
```

---

## Step 4 — Fill In CLAUDE.md

Open VSCode:

```bash
code .
```

Edit the Project Context block at the top of `CLAUDE.md`:

```markdown
**Project:** My Project Name
**Purpose:** One sentence describing what this does
**Stack / Runtime:** Python 3.13
**Deliverable destination:** Google Sheets / local output/ / etc.
**MCP servers connected:** none (or Firecrawl, GitHub, etc.)
**Secrets location:** .env — never anywhere else
```

---

## Step 5 — Fill In .env

Add your actual API keys:

```bash
ANTHROPIC_API_KEY=sk-ant-...
```

Add any other keys your project needs below that.

> `.env` is gitignored. Never commit it. Use `.env.example` as the committed template.

---

## Step 6 — Push to GitHub

Create a new **empty** repo on GitHub (no README, no license), then:

```bash
git remote add origin https://github.com/yourname/my-project.git
git push -u origin main
```

GitHub Actions activates automatically on your next push. Three workflows are now live:

- **ci.yml** — lint, type-check, and test on every push/PR
- **security.yml** — secrets scan, dependency audit, SAST on every PR to main
- **dependabot.yml** — weekly dependency update PRs

---

## Step 7 — Launch Claude Code

In the VSCode terminal, from your project root:

```bash
claude
```

**Use this exact first prompt every session:**

```
Read CLAUDE.md, then tell me what you understand about this project
and ask me what the first workflow should be.
```

This forces Claude to orient itself using the WAT framework before doing anything.
It will confirm its understanding and ask what to build — that's your cue to describe the first task.

---

## How the WAT Loop Works From Here

1. You describe a task in plain English
2. Claude checks `workflows/` for an existing SOP
3. Claude checks `tools/` for reusable scripts
4. Claude creates `workflows/your-task.md` if none exists
5. Claude builds `tools/your-script.py` if needed
6. Claude executes and reports back
7. On failure, Claude fixes the tool and updates the workflow

Every session starts with `claude`. Every task gets a workflow. The system improves itself over time.

---

## Reusing This Setup on a New Project

The only files you need to copy are:

- `CLAUDE.md` ← reuse as-is, just update the Project Context block
- `wat-init.sh` ← reuse completely unchanged

Everything else gets generated fresh by the init script.

**Total setup time: ~5 minutes.**
