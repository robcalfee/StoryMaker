# Workflow: Story Maker v2

## Objective
Guide the user through an interactive story creation process, producing a complete story project with world, characters, plot, conflicts, arcs, voice, and structured outlines.

## Inputs Required
- None at session start — all inputs are collected interactively during Phase 1

## Tools Used
- `tools/file_io.py` — `write_json()`, `read_json()`, `append_jsonl()`, `write_text()` for all file I/O

## Session State
- **Session meta:** `.tmp/session.json` — phase tracker, intake data, chosen idea, framework selections. Updated after every phase. Stores references to output files, not full prose content.
- **Activity log:** `logs/storymaker.jsonl` — one entry appended per phase

## Deliverables
| Phase | Output file |
|---|---|
| 3 — World | `output/world.md` |
| 4 — Characters | `output/characters.md` |
| 5 — Plot | `output/plot.md` |
| 6 — Escalation Map | `output/escalation.md` |
| 7 — Story Arcs | `output/story_arcs.md` |
| 8 — Voice Sample | `output/voice.md` |
| 9 — Outlines | `output/outline_[framework_a].md`, `output/outline_[framework_b].md`, `output/export_[tool_name]_[framework].md` |

---

## Steps

### PHASE 0 — Session Setup

**First action — check for existing session:**
- If `.tmp/session.json` exists AND contains phase tracking data:
  - Read it in full
  - Display: "I found an existing session for *[Story Title]*. You were last working on Phase [N]. Would you like to resume from there, or start a new story?"
  - Wait for user response before proceeding
  - If resuming: read relevant output files to restore context, skip to the appropriate phase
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
8. **Story Length** — Approximate word count target. Examples for reference:
   - Short story: 2,000–10,000 words
   - Novella: 20,000–50,000 words
   - Full novel: 70,000–120,000 words
   - Epic: 120,000+ words
9. **Reader Promise** — What experience is the reader buying? A puzzle to solve? An emotional journey? A vicarious thrill? A world to inhabit? A question to sit with? This is the contract every scene must honor.
10. **Content Boundaries** — Any limits on violence, sexual content, language, or dark themes? Or no restrictions? *(This determines model and moderation settings.)*
11. **Writing Tool** — What tool will you use to draft this story? *(e.g., Novelcrafter, Scrivener, Google Docs, Word, plain text)* This determines the outline export format, which will be applied during outline generation — not retrofitted after.
12. **Seed Idea** (optional) — Any existing concept, character, image, or situation to build around? Or generate from scratch?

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

**If the user provided a seed idea in Phase 1:** All three ideas must incorporate that seed. Each idea should take the seed in a genuinely different direction — different protagonist types, different central questions, different plot trajectories. Do not generate ideas that ignore the seed.

**If no seed idea was provided:** Generate from the genre, theme, tone, and time period. Make each idea feel genuinely different in premise and protagonist type.

Ask: "Which story idea do you want to develop? Pick one, blend elements, or request 3 new ideas."
Save chosen idea to `.tmp/session.json` under `"chosen_idea"`.
Append Phase 2 log entry.

---

### PHASE 3 — World Building

**Why world comes first:** The world constrains what characters can exist, what they can want, and what stands in their way. A plot that ignores its world's rules feels false. Build the container before the people.

Generate 3 distinct world concepts, each with:
- Name/descriptor
- Physical and environmental description (geography, climate, architecture, infrastructure)
- Social and cultural texture (power structures, norms, taboos, class systems, economies)
- Connection to theme and conflict — how does this world embody or resist the theme?
- Constraints — what does this world make difficult, impossible, or dangerous? What does it make easy?
- 2–3 specific vivid details that make this world feel unique and lived-in — not set dressing, but details a character would notice because they matter

For **historical settings**: ground in documented reality. Name real places, real tensions, real material conditions. Do not romanticize or sanitize.

For **modern/contemporary settings**: be specific about place. A story set in "a small town" is weaker than a story set in a specific region with specific economic and cultural pressures.

Ask: "Which world feels right? Choose one, blend elements, or request new options."

If the user asks for your opinion or recommendation, give it clearly and explain the thematic reasoning.

Save chosen world to `.tmp/session.json` under `"world"`.
Write to `output/world.md`.
Append Phase 3 log entry.

---

### PHASE 4 — Character Dossiers

**Protagonist & Antagonist** — include:
- Full name, age, physical description
- Role, backstory, wound (the formative damage that shapes their worldview)
- Want (conscious goal) vs. Need (what they actually lack — they may not know this)
- Fatal flaw — the specific behavior pattern that will nearly destroy them
- Desires, urges, quirks — what makes them feel like a person, not a role
- Relationship to the story's theme — how do they embody the thematic question?
- Voice signature — how they speak: sentence length, vocabulary, verbal tics, what they avoid saying

**Antagonist stress-test (required):**
After generating the antagonist dossier, generate a 100–200 word paragraph written from the antagonist's perspective: their justified worldview, their logical plan, why they believe they are right. If this paragraph doesn't hold up — if the antagonist sounds like a villain instead of a person — flag it and revise the dossier until the antagonist is compelling from their own point of view.

**Secondary characters** — include:
- Name, role, relationship to protagonist
- Brief backstory
- Want, role in protagonist's journey (ally/obstacle/mirror/mentor/foil)
- One defining quirk
- How they challenge or complicate the protagonist's flaw

Ask: "Any changes to these characters before I move on?"
Save to `.tmp/session.json` under `"characters"` (reference pointer).
Write to `output/characters.md` (Protagonist → Antagonist → secondaries by importance).
Append Phase 4 log entry.

---

### PHASE 5 — The Plot

Generate a 600–900 word plot summary:
- Present tense, third person narrative prose (no bullet points)
- Clear beginning, escalating middle, meaningful resolution
- The plot must emerge from the characters' flaws, wants, and needs colliding with the world's constraints
- Protagonist's flaw must cause at least one major setback
- Antagonist's plan must be logical from the antagonist's perspective
- External conflict and internal conflict must be linked — the external problem is hard to solve BECAUSE of the internal flaw
- Honors genre, tone, POV, and time period from Phase 1

Ask: "Does this plot work? Any changes, or shall I move on to escalation?"
Save to `.tmp/session.json` under `"plot"` (reference pointer).
Write to `output/plot.md`.
Append Phase 5 log entry.

---

### PHASE 6 — Escalation Map

**This is not a conflict list. It's an escalation design.**

The conflicts were already established implicitly in the character dossiers (wants vs. needs, flaws) and the plot (external and internal conflict). This phase maps how they **compound, intersect, and escalate** across the story's timeline.

Generate:
- **Conflict inventory** — one-line summary of every active conflict (external, internal, relational, thematic). Pull these from existing plot and character work; do not invent new ones unless a gap is obvious.
- **Escalation ladder** — for the primary external conflict, map 4–6 escalation points where the stakes increase. Each rung should raise the cost of failure.
- **Intersection points** — identify 2–3 moments where separate conflicts collide: where the internal flaw makes the external problem worse, where a subplot complication triggers a main-plot crisis, where the relational conflict forces a choice that affects the external conflict.
- **Point of no return** — the specific moment where the protagonist can no longer go back to their old life/way of being. Where does this fall in the story?
- **Thematic pressure** — how the escalation forces the protagonist to confront the thematic question. By the climax, the theme should not be an abstraction — it should be a concrete, impossible choice.

Ask: "Does this escalation map feel complete? Any additions or changes?"
Save to `.tmp/session.json` under `"escalation"` (reference pointer).
Write to `output/escalation.md`.
Append Phase 6 log entry.

---

### PHASE 7 — Story Arcs

Generate the following arcs as narrative progressions:
- **Protagonist Arc** — change from start to end, key moments of growth and setback. The arc must pass through the flaw: the protagonist tries their old way, it fails, they resist change, change becomes necessary, they transform (or don't).
- **Antagonist Arc** — plan, escalation, belief system, ultimate outcome. The antagonist should be winning for most of the story.
- **Relationship Arc** — most important relationship, from first contact through resolution. Map the emotional trajectory: trust, tension, rupture, repair (or permanent break).
- **Thematic Arc** — how theme is introduced, tested, complicated, resolved. The theme should be questioned, not just affirmed.
- **Subplot Arcs** (1–3) — each involving a secondary character, connected to main conflict/theme, with setup/complication/payoff. Subplot payoffs should land in the story's final act.

Ask: "Do these arcs feel right? Any adjustments before I build the voice sample?"
Save to `.tmp/session.json` under `"arcs"` (reference pointer).
Write to `output/story_arcs.md`.
Append Phase 7 log entry.

---

### PHASE 8 — Voice Sample

**Purpose:** Establish what this story sounds like on the page before outlining or drafting begins. This is the prose north star.

Generate a 300–500 word sample passage — the opening page or a key early scene. This is not a draft to keep; it's a calibration exercise. The sample should demonstrate:
- Sentence rhythm and length variation appropriate to the tone
- Vocabulary register (literary, colloquial, spare, lush, technical)
- How the POV handles interiority — how deep do we go into the character's head?
- How dialogue sits in the prose — ratio of speech to action to thought
- How the world enters the narrative — through character perception, not description blocks
- The pace of information delivery — how much does the reader learn per paragraph?

Present the sample and ask: "Does this feel like the voice of this story? What would you adjust — shorter sentences, less interiority, more grit, different rhythm?"

Revise based on feedback. The finalized voice sample becomes a reference document.

Save to `.tmp/session.json` under `"voice"` (reference pointer).
Write to `output/voice.md`.
Append Phase 8 log entry.

---

### PHASE 9 — Story Outlines

**Step 1 — Framework Selection**

Before generating anything, present the following framework menu. Recommend the most suitable option(s) based on story length from Phase 1, and explain why.

---

**Available structural frameworks:**

| # | Framework | Best For | Notes |
|---|---|---|---|
| 1 | **Three-Act Structure** | Any length | Setup → Confrontation → Resolution. Universal, flexible, least prescriptive. Best when you want room to move. |
| 2 | **Save the Cat** (Blake Snyder) | Novel | 15 named beats with specific placement (Opening Image, Theme Stated, Catalyst, Fun and Games, All Is Lost, Dark Night, etc.). Highly prescriptive. Best for genre fiction with clear conventions. Too granular for short stories. |
| 3 | **The Hero's Journey** (Campbell/Vogler) | Novel | 12 stages: Call to Adventure, Crossing the Threshold, Ordeal, Return with the Elixir, etc. Requires transformation arc, mentor, trials. Does not suit stories where human agency is futile. |
| 4 | **Freytag's Pyramid** | Any length | 5 elements: Exposition → Rising Action → Climax → Falling Action → Dénouement. Classic academic model. Scales cleanly from short fiction to novels. |
| 5 | **The Story Circle** (Dan Harmon) | Short story / Novella | 8-step loop: You → Need → Go → Search → Find → Take → Return → Change. Compact; emphasizes circular transformation. Great for episodic and character-driven work. |
| 6 | **The Fichtean Curve** | Short story / Thriller | Opens in medias res, escalates through crises without full release, resolves quickly after climax. Minimal setup, minimal denouement. Best for horror, thrillers, literary fiction with bleak or ambiguous endings. |
| 7 | **Seven-Point Story Structure** (Dan Wells) | Novel / Novella | Hook → Plot Turn 1 → Pinch 1 → Midpoint → Pinch 2 → Plot Turn 2 → Resolution. Designed to be worked backwards from the ending. Good for mystery and thriller plotting. |
| 8 | **The Snowflake Method** (Randy Ingermanson) | Novel | Expand from a one-sentence premise outward in layers: sentence → paragraph → page → character sheets → scene list. Good for writers transitioning from discovery writing to plotting. |
| 9 | **Kishōtenketsu** | Short story / Literary | Japanese 4-act structure: Introduction → Development → Twist → Reconciliation. No conflict required. Popular for quieter literary fiction, slice-of-life, and stories built on revelation rather than confrontation. |
| 10 | **The W Plot** | Novel / Novella | Tracks emotional stakes as a W shape: two crisis valleys and a peak in the middle. Useful for visualizing tension rhythms across a manuscript. |
| 11 | **The Lester Dent Master Formula** | Short story (pulp) | Designed for ~6,000-word pulp stories. Four quarters, each ending in a disaster, with a twist solution at the end. Best for fast, action-driven short fiction. |
| 12 | **Derek Murphy's 24 Chapters** | Novel only | 24 specific chapter beats across 3 acts. Highly prescriptive. Too granular for short stories or novellas. |
| 13 | **Story Clock** | Novel / Novella | 12-point circular structure emphasizing pacing rhythm. Useful for tracking momentum and ensuring balanced act proportions. |
| 14 | **Single Scene / Slice of Life** | Flash / Short story | One scene with a before/after emotional shift. No named structure. The default shape of literary magazine fiction. |
| 15 | **The MICE Quotient** (Orson Scott Card) | Any length | Categorizes by core question type: Milieu, Idea, Character, or Event. Determines where to start and stop the story. Often used as a diagnostic alongside another framework. |
| 16 | **Structural Beat Map** | Short story | Not prescriptive — maps your story's scenes to conventional beats, showing which are used directly (✅), inverted (⚡), or deliberately omitted (❌). Best for genre-aware literary fiction that breaks conventions by design. |

Ask: "Which framework would you like for your primary outline? I'll also generate a second outline using a different framework of your choice, or skip the second if you prefer."

Wait for the user's selections before proceeding.

---

**Step 2 — Generate Outlines**

Generate each selected outline in the **export format for the writing tool specified in Phase 1 intake.** Do not generate in a generic format and retrofit later.

Per-entry detail:
- Scene/chapter number and working title
- 3–5 sentences describing what happens, what changes, and why it matters
- Emotional beat (what the reader should feel)
- Which character arc or subplot this scene advances
- Information management note: what does the reader learn? What is withheld? What is planted for later?

**Framework-specific rules:**

For the **Structural Beat Map**: produce a table mapping each scene to its conventional beat equivalent, noting whether the beat is used directly (✅), inverted (⚡), or omitted by design (❌), with a brief explanation.

For the **MICE Quotient**: identify the primary question type, then generate the outline opening at the moment the question is raised and closing at the moment it is answered. Note any nested MICE threads.

For the **Snowflake Method**: generate the progressive expansion layers (one sentence → one paragraph → one page → scene list) rather than a flat outline.

For the **Kishōtenketsu**: clearly label each of the four acts and explain how the twist recontextualizes what came before without relying on conflict escalation.

For the **Lester Dent Master Formula**: divide into four quarters with the mandated disaster at each quarter break.

For any novel-length framework (Hero's Journey, Save the Cat, Derek Murphy's 24 Chapters, Seven-Point) applied to a short story or novella: compress proportionally and note every merged or omitted beat. If compression damages story logic (more than half the beats merged/omitted), flag it and recommend a more suitable framework.

---

**Step 3 — Export**

Generate outline files in the correct format for the user's writing tool:

- **Novelcrafter**: plain text with section headers (e.g., Introduction, Rising Action, Climax) and `Chapter N` or `Scene N` entries with content beneath. No markdown heading syntax (`#` or `##`). Ready for direct import.
- **Scrivener**: flat scene list with synopsis entries
- **Other tools**: ask the user to describe or paste an example of the expected import format before generating
- **Plain text / no specific tool**: standard markdown

Save outline data to `.tmp/session.json` under `"outline_a"` and `"outline_b"` (reference pointers).
Write finalized outlines to `output/outline_[framework_a].md` and `output/outline_[framework_b].md`.
Write export file(s) to `output/export_[tool_name]_[framework].md`.
Append Phase 9 log entry.

---

### PHASE 10 — Final File Summary

Print summary in this format:

```
✅ Story Maker Complete

Project: [Story Title]
Genre: [Genre] | [Time Period]
Theme: [Theme]
Tone: [Tone]
POV: [POV]
Audience: [Audience]
Content: [Content boundaries]
Reader Promise: [Reader promise]
Format: [Standalone/Series] | [Word count target]
Frameworks: [Framework A] + [Framework B]

Files written:
  output/world.md
  output/characters.md
  output/plot.md
  output/escalation.md
  output/story_arcs.md
  output/voice.md
  output/outline_[framework_a].md
  output/outline_[framework_b].md
  output/export_[tool_name]_[framework].md

Session state: .tmp/session.json
Activity log:  logs/storymaker.jsonl
```

Append Phase 10 log entry.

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
- **Session state is lean.** `.tmp/session.json` stores intake data, phase tracking, and file references — not full prose content. Full content lives in `output/` files.
- **Honor the genre** at every step — world, characters, plot, conflicts, arcs, and voice should all breathe the same atmosphere.
- **Characters drive plot.** Plot emerges from character flaws and wants colliding with the world's constraints. If a plot event doesn't connect to a character's internal reality, it's a set piece, not a story beat.
- **Give opinions when asked.** If the user asks what you think, answer directly with a recommendation and a clear reason. Don't hedge.
- **Revision is welcome.** If work in any phase reveals a problem in a previous phase, flag it explicitly: "This arc work suggests the plot may need [specific change] in Phase 5. Want to revise before continuing?" Offer to go back. Story development is iterative, not linear.
- **The antagonist must be right.** From their own perspective, their plan is logical and their worldview is justified. If you can't write a convincing paragraph from their point of view, the antagonist needs more work.
- **The reader promise governs everything.** Every scene in the outline should be testable against the reader promise from Phase 1. If a scene doesn't serve the promise, it needs justification or cutting.

---

## Edge Cases & Known Constraints

**Session resume:**
- Phase 0 must check for an existing session BEFORE any initialization. This is the first action, not an afterthought.
- If resuming, read the full session state and relevant output files, then confirm the last completed phase before proceeding.

**Theme generation:**
- If the user selects "generate one for me," generate exactly 3 options and wait for selection before saving intake or moving to Phase 2.
- The selection must be recorded in `"intake"` before proceeding.

**Seed idea handling:**
- If the user provides a seed idea, all Phase 2 story ideas must incorporate it. Each idea takes the seed in a different direction.
- If no seed is provided, generate from genre, theme, tone, and time period.

**Framework selection (Phase 9):**
- Always recommend based on story length. For short stories: Fichtean Curve, Freytag's Pyramid, Dan Harmon's Story Circle, Kishōtenketsu, Lester Dent, Single Scene, or Structural Beat Map.
- For novellas: Story Circle, W Plot, Seven-Point, Freytag's Pyramid, Story Clock.
- For full novels: any framework is suitable; Hero's Journey, Save the Cat, Derek Murphy's 24 Chapters, and Seven-Point are most prescriptive.
- If the user selects a novel-length framework for a short story, flag the mismatch, explain the risk, and confirm they want to proceed.
- If compression produces a result where more than half the beats are merged/omitted, recommend switching.
- The MICE Quotient can be used alongside any other framework as a diagnostic layer.

**Subplot arc timing (Phase 7):**
- Subplot payoffs should land in the story's final act. For novel-length outlines, identify the equivalent final-act position based on the chosen framework.

**Export format (Phase 9):**
- The writing tool is captured in Phase 1. Outlines are generated in the correct export format from the start — not converted afterward.
- Novelcrafter format: plain text only, section headers as plain text (not markdown headings), `Chapter N` or `Scene N` as identifier, content as plain paragraph beneath. No `#` or `##` syntax.
- If the user's writing tool is unknown or uncommon, ask them to paste an example of the expected import format before generating.

**Revision loops:**
- At any phase, if the current work reveals a flaw in a previous phase's output, flag it with a specific description of the problem and the affected phase. Offer to revise before continuing. Do not silently paper over inconsistencies.

**Content boundaries:**
- Content limits from Phase 1 apply to ALL generated content: plot summaries, character dossiers, voice samples, and outline descriptions. If the user specified no restrictions, generate without self-censorship. If limits were set, respect them consistently.
