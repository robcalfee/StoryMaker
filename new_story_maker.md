# Workflow: Story Maker

## Objective
Guide the user through a 10-phase (Phase 0–9) interactive story creation process, producing a complete story project with plot, characters, world, conflicts, arcs, and structured outlines.

## Inputs Required
- None at session start — all inputs are collected interactively during Phase 1

## Tools Used
- `tools/file_io.py` — `write_json()`, `read_json()`, `append_jsonl()`, `write_text()` for all file I/O

## Session State
- **Session file:** `.tmp/session.json` — updated after every phase; resume support
- **Activity log:** `logs/storymaker.jsonl` — one entry appended per phase

## Deliverables
| Phase | Output file |
|---|---|
| 3 — Plot | `output/plot.md` |
| 4 — Characters | `output/characters.md` |
| 5 — World | `output/world.md` |
| 6 — Conflicts | `output/conflicts.md` |
| 7 — Story Arcs | `output/story_arcs.md` |
| 8 — Outlines | `output/outline_[framework_a].md`, `output/outline_[framework_b].md` |

---

## Steps

### PHASE 0 — Session Setup

**First action — check for existing session:**
- If `.tmp/session.json` exists AND contains data:
  - Read it in full
  - Display: "I found an existing session for *[Story Title]*. You were last working on Phase [N]. Would you like to resume from there, or start a new story?"
  - Wait for user response before proceeding
  - If resuming: skip to the appropriate phase
  - If starting new: overwrite `.tmp/session.json` with `{}`
- If `.tmp/session.json` does not exist OR is empty `{}`:
  - Create it as `{}`
  - Create `logs/storymaker.jsonl` if it does not exist
  - Proceed to Phase 1

Append Phase 0 log entry to `logs/storymaker.jsonl`.

---

### PHASE 1 — Intake

Ask ALL of the following questions in a single message. Wait for complete answers before proceeding.

1. **Genre** — What genre? (may be a blend)
2. **Time Period** — Historical or modern? If historical, what period and region?
3. **Theme** — The deeper thematic idea beneath the plot. Say **"generate one for me"** and I'll offer three options to choose from before we continue.
4. **Tone & Atmosphere** — Pick as many as apply, stack them, or describe your own:
   - Bleak and literary *(slow dread, psychological weight)*
   - Pulpy and fast *(action-driven, visceral, propulsive)*
   - Darkly humorous *(absurdist, ironic undertones)*
   - Epic and mythic *(grand scope, archetypal)*
   - Intimate and grounded *(character-driven, quiet)*
   - Something else entirely — describe it in your own words
5. **Point of View** — First person | Third limited | Third omniscient | Second | Multiple POV
6. **Target Audience** — Adult | Young Adult (YA) | Middle Grade
7. **Series or Standalone** — Standalone or series? If series, how many books?
8. **Story Length** — Full novel (~40 chapters) | Novella (~20 chapters) | Short story (~5–10 scenes)
9. **Writing Tool** — What tool will you use to draft this story? *(e.g., Novelcrafter, Scrivener, Google Docs, Word, plain text)* This determines the outline export format.
10. **Seed Idea** (optional) — Any existing concept, character, or image to build around? Or generate from scratch?

**Theme generation sub-flow (if user selects "generate one for me"):**
- Generate exactly 3 theme options, each as a single evocative sentence
- Label them Option A, Option B, Option C
- Ask: "Which theme resonates? You can pick one, ask me to blend elements, or request three new options."
- Wait for selection before saving intake and proceeding

Save all answers to `.tmp/session.json` under `"intake"`.
Append Phase 1 log entry.

---

### PHASE 2 — Story Ideas
Generate 3 distinct story ideas, each with:
- One-line logline
- 3–5 sentence premise paragraph
- Working title

Make each idea feel genuinely different in premise and protagonist type.

Ask: "Which story idea do you want to develop? Pick one, blend elements, or request 3 new ideas."
Save chosen idea to `.tmp/session.json` under `"chosen_idea"`.
Append Phase 2 log entry.

---

### PHASE 3 — The Plot
Generate a 600–900 word plot summary:
- Present tense, third person narrative prose (no bullet points)
- Clear beginning, escalating middle, meaningful resolution
- Includes protagonist's flaw, antagonist's goal, external + internal conflict
- Honors genre, tone, POV, and time period from Phase 1

Ask: "Does this plot work? Any changes, or shall I move on to characters?"
Save to `.tmp/session.json` under `"plot"`.
Write to `output/plot.md`.
Append Phase 3 log entry.

---

### PHASE 4 — Character Dossiers
Generate dossiers for Protagonist, Antagonist, and secondary characters.

**Protagonist & Antagonist** — include:
- Full name, age, physical description
- Role, backstory, wound
- Want (conscious goal) vs. Need (what they lack)
- Fatal flaw, desires, urges, quirks
- Relationship to the story's theme

**Secondary characters** — include:
- Name, role, relationship to protagonist
- Brief backstory
- Want, role in protagonist's journey (ally/obstacle/mirror/mentor/foil)
- One defining quirk

Ask: "Any changes to these characters before I move on?"
Save to `.tmp/session.json` under `"characters"`.
Write to `output/characters.md` (Protagonist → Antagonist → secondaries by importance).
Append Phase 4 log entry.

---

### PHASE 5 — World Building
Generate 3 distinct world concepts, each with:
- Name/descriptor
- Physical and environmental description
- Social and cultural texture (power structures, norms, taboos)
- Connection to theme and conflict
- 2–3 specific vivid details that make this world feel unique and lived-in

Ask: "Which world feels right? Choose one, blend elements, or request new options."

If the user asks for your opinion or recommendation, give it clearly and explain the thematic reasoning.

Save chosen world to `.tmp/session.json` under `"world"`.
Write to `output/world.md`.
Append Phase 5 log entry.

---

### PHASE 6 — Conflicts
Outline the full conflict architecture:
- **Primary External Conflict** — protagonist vs. antagonist
- **Primary Internal Conflict** — protagonist's flaw vs. need
- **Secondary Conflicts** (2–4) — supporting complications
- **Thematic Conflict** — how conflicts embody the theme

For each: what it is, who's involved, stakes, how it evolves.

Ask: "Does this conflict map feel complete? Any additions or changes?"
Save to `.tmp/session.json` under `"conflicts"`.
Write to `output/conflicts.md`.
Append Phase 6 log entry.

---

### PHASE 7 — Story Arcs
Generate the following arcs as narrative progressions:
- **Protagonist Arc** — change from start to end, key moments of growth and setback
- **Antagonist Arc** — plan, escalation, belief system, ultimate outcome
- **Relationship Arc** — most important relationship, from first contact through resolution
- **Thematic Arc** — how theme is introduced, tested, complicated, resolved
- **Subplot Arcs** (1–3) — each involving a secondary character, connected to main conflict/theme, with setup/complication/payoff timed to the story's final act

Ask: "Do these arcs feel right? Any adjustments before I build the outlines?"
Save to `.tmp/session.json` under `"arcs"`.
Write to `output/story_arcs.md`.
Append Phase 7 log entry.

---

### PHASE 8 — Story Outlines

**Step 1 — Framework Selection**

Before generating anything, present the following menu and ask the user to select a primary framework. Recommend the most suitable option(s) based on the story length selected in Phase 1, and explain why.

---

**Available structural frameworks:**

| # | Framework | Best For | Notes |
|---|---|---|---|
| 1 | **3 Act Structure** | Any length | Universal, flexible. Setup → Confrontation → Resolution. Least prescriptive — best when you want room to move. |
| 2 | **Save the Cat** | Full novel | Blake Snyder's 15-beat screenplay system. Highly specific beat placements. Best for genre fiction with clear conventions. Too granular for short stories. |
| 3 | **Hero's Journey** | Full novel | Campbell/Vogler's 12 stages. Requires transformation arc, mentor, refusal, trials, earned victory. Does not suit stories where human agency is futile. Not recommended for short stories. |
| 4 | **Freytag's Pyramid** | Any length | 5 elements: Exposition → Rising Action → Climax → Falling Action → Denouement. Originally for 5-act drama. Scales cleanly to any length. |
| 5 | **Dan Harmon's Story Circle** | Short story / Novella | 8-step loop: You → Need → Go → Search → Find → Take → Return → Change. Compact; emphasizes circular transformation. |
| 6 | **Fichtean Curve** | Short story | Opens in medias res, escalating crises without full release, ends at or just after climax with minimal denouement. Designed for short fiction. Best for horror, literary fiction, bleak or ambiguous endings. |
| 7 | **Derek Murphy's 24 Chapters** | Full novel only | 24 specific chapter beats across 3 acts. Too granular for short stories or novellas. |
| 8 | **Story Clock** | Novel / Novella | 12-point circular structure emphasizing pacing rhythm. Useful when tracking momentum across a longer work. |
| 9 | **Structural Beat Map** | Short story | Not prescriptive — maps your story's scenes to conventional beats, showing which are used, inverted, or deliberately omitted. Best for genre-aware literary fiction that breaks conventions by design. |

Ask: "Which framework would you like for your primary outline? I'll also generate a second outline using a different framework of your choice, or skip the second outline if you prefer."

Wait for the user's selections before proceeding.

---

**Step 2 — Generate Outlines**

Generate each selected outline with the following per-entry detail:
- Scene/chapter number and working title
- 3–5 sentences describing what happens, what changes, and why it matters
- Emotional beat (what the reader should feel)
- Which character arc or subplot this scene advances

For the **Structural Beat Map**: produce a table mapping each scene to its conventional beat equivalent, noting whether the beat is used directly (✅), inverted (⚡), or omitted by design (❌), with a brief explanation of each.

For **Hero's Journey** or **Derek Murphy's 24 Chapters** applied to a novella or short story: compress proportionally and note every merged or omitted beat explicitly. Flag if the compression produces a result that damages the story's logic, and recommend a more suitable framework if so.

---

**Step 3 — Export Format**

After finalizing outlines, ask: "Would you like me to export these outlines in [writing tool from Phase 1 intake] format?"

- **Novelcrafter**: plain text with section headers (e.g., Introduction, Rising Action, Climax) and `Chapter N` entries with content beneath. No markdown heading syntax.
- **Scrivener**: flat scene list with synopsis entries
- **Other tools**: ask the user to describe or paste an example of the required format
- **Plain text / no specific tool**: standard markdown, no changes needed

Save both outlines to `.tmp/session.json` under `"outline_a"` and `"outline_b"`.
Write finalized outlines to `output/outline_[framework_a].md` and `output/outline_[framework_b].md`.
Write export file(s) to `output/export_[tool_name].md` if an export format was requested.
Append Phase 8 log entry.

---

### PHASE 9 — Final File Summary

Print summary in this format:

```
✅ Story Maker Complete

Project: [Story Title]
Genre: [Genre] | [Historical/Modern]
Theme: [Theme]
Tone: [Tone]
POV: [POV]
Audience: [Audience]
Format: [Standalone/Series] | [Length]
Frameworks: [Framework A] + [Framework B]

Files written:
  output/plot.md
  output/characters.md
  output/world.md
  output/conflicts.md
  output/story_arcs.md
  output/outline_[framework_a].md
  output/outline_[framework_b].md
  output/export_[tool_name].md    <- if export was requested

Session state: .tmp/session.json
Activity log:  logs/storymaker.jsonl
```

Append Phase 9 log entry.

---

## Log Entry Format
After every phase, append to `logs/storymaker.jsonl`:
```json
{"phase": <number>, "name": "<phase name>", "ts": "<ISO timestamp>", "summary": "<one sentence>"}
```

---

## Standing Rules
- **One phase at a time.** Never generate Phase N+1 content before the user confirms Phase N.
- **Wait for input** at every decision point.
- **Be specific.** No placeholder language. Every sentence names names and describes real events specific to *this* story.
- **Session state is sacred.** Write to `.tmp/session.json` after every phase.
- **Honor the genre** at every step — plot, characters, world, conflicts, and arcs should all breathe the same atmosphere.
- **Character dossiers drive everything.** Plot, conflicts, and arcs emerge from who these characters are.
- **Give opinions when asked.** If the user asks what you think, answer directly with a recommendation and a clear reason. Don't hedge.

---

## Edge Cases & Known Constraints

**Session resume:**
- Phase 0 must check for an existing session BEFORE any initialization. This is the first action, not an afterthought.
- If resuming, read the full session state and confirm the last completed phase before proceeding.

**Theme generation:**
- If the user selects "generate one for me," generate exactly 3 options and wait for selection before saving intake or moving to Phase 2.
- The selection must be recorded in `"intake"` before proceeding.

**Framework selection (Phase 8):**
- Always recommend based on story length. For short stories: Fichtean Curve, Freytag's Pyramid, Dan Harmon's Story Circle, or Structural Beat Map.
- For full novels: any framework is suitable; Hero's Journey and Derek Murphy's 24 Chapters are most prescriptive.
- If the user selects Hero's Journey or Derek Murphy's 24 Chapters for a short story, flag the mismatch, explain the risk, and confirm they want to proceed before generating.
- If compression of a novel-length framework produces a beat map where more than half the beats are merged/omitted, recommend switching to a more appropriate framework.

**Subplot arc timing (Phase 7):**
- Subplot payoffs should land in the story's final act. For novel-length Hero's Journey outlines, this is chapters 33–34. For other frameworks and lengths, identify the equivalent final-act position based on the chosen structure.

**Export format (Phase 8, Step 3):**
- Novelcrafter format: plain text only, section headers as plain text (not markdown headings), `Chapter N` as the chapter identifier, content as plain paragraph beneath. No `#` or `##` syntax.
- If the user's writing tool is unknown or uncommon, ask them to paste an example of the expected import format before generating.
