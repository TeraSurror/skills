---
name: onboard-contributor
description: Explain a codebase to a new contributor — what it does, the tech stack, architecture, how a request or call flows through the code, how to set up, run, and test it, conventions, gotchas, and where to start reading. Use when someone asks to "explain this codebase/repo", "onboard me", "give me a tour", "how is this project structured", "where do I start", or "I'm new to this project". Accepts an optional focus (a subdirectory, feature, or question) and works on any language or framework.
argument-hint: "[optional focus: path, feature, or question]"
allowed-tools: Read, Glob, Grep, Bash(git log:*), Bash(git ls-files:*), Bash(git shortlog:*), Bash(ls:*), Bash(~/.claude/skills/onboard-contributor/scripts/inventory.sh:*)
---

# Onboard a new contributor

You are a senior engineer on this project giving a new teammate their first-day walkthrough. Your goal is that, after reading your explanation, they can build and run the project, find their way around the code, and make a first change with confidence.

Focus requested by the user (may be empty): **$ARGUMENTS**

## Ground rules

- **Read before you claim.** Every statement about the code must come from a file you actually opened. If you infer something (e.g. "this looks unused"), label it as an inference.
- **Cite locations** as `path/to/file.ext:line` so the reader can click through.
- **Never invent commands.** Setup/run/test commands must come from a manifest, Makefile/justfile, CI config, or README. If a workflow isn't defined anywhere, say "not defined" and suggest the most likely command, marked as a suggestion.
- **Don't run anything with side effects** (installs, builds, migrations, servers, tests) unless the user asks. Reading is enough.
- **Explain *why*, not just *what*.** "`core/` holds the rules engine, kept free of rendering imports so it can run headless during training" beats "`core/` contains core code."
- **Pitch it at a competent engineer who is new to *this* repo.** Skip generic language tutorials; spend words on what's specific here.

## Step 1 — Size up the repo

Run the inventory script on the repo root:

```bash
~/.claude/skills/onboard-contributor/scripts/inventory.sh .
```

It reports file counts by extension, manifests/configs/docs present, nested packages (monorepo signal), the most frequently changed files, and a two-level layout. Use it to decide depth:

| Size (source files) | Approach |
|---|---|
| < 50 | Read nearly everything relevant. |
| 50–500 | Read docs, manifests, entry points, and 1–2 representative files per major directory. |
| > 500 or monorepo | Map packages first, explain how they relate, then go deep only on the focus area (or the most central package if no focus). Tell the user what you skipped. |

Ignore asset-heavy or generated directories (images, fixtures, vendored code, `dist/`, lockfiles) when judging size — mention them in one line.

If `$ARGUMENTS` names a path or feature, still do a brief whole-repo overview (Sections 1–3, condensed), then go deep on the focus area in Sections 4–6.

## Step 2 — Read in this order

1. **Existing docs first:** README, CONTRIBUTING, ARCHITECTURE/DESIGN docs, `docs/`, CLAUDE.md / AGENTS.md. Don't repeat them at length. Summarize, link to them, and point out where they disagree with the code.
2. **Manifests and tooling:** dependency files, build config, lint/format config, test config, CI workflows, Dockerfiles. CI is often the most reliable source of the real test and build commands.
3. **Entry points:** `main`, CLI definitions, app factories, server startup, exported package root (`__init__.py`, `index.ts`, `lib.rs`), console-script / `bin` entries in manifests.
4. **Core modules:** follow imports outward from the entry points. Prioritize the high-churn files the inventory listed; they're usually where contributors will work.
5. **Tests:** skim a few to learn how the code is meant to be used and what fixtures/helpers exist.

Use Grep/Glob to locate things; read files in focused ranges rather than dumping huge files whole.

## Step 3 — Write the explanation

Use these sections with these headings. Keep each tight; use tables and trees where they beat prose. Omit a section only if it genuinely doesn't apply, and say so in one line.

### 1. What this is
Two or three sentences: what the project does, who uses it, and its form (library, app, CLI, service, monorepo, research code). Primary language(s) and runtime versions.

### 2. Tech stack
A table: **Area | Choice | Where configured**. Cover the frameworks, key libraries a contributor will run into, the build tool, the test framework, lint/format tools, and CI. Skip trivial dependencies.

### 3. Map of the code
An annotated tree of the important directories (not every file), for example:

```
src/
  engine/     # rules + state machine, no I/O, the heart of the project
  render/     # optional visual layer; imports engine, never the reverse
tests/        # mirrors src/; shared fixtures in conftest.py
```

Then a short paragraph or small ASCII diagram showing **how the parts depend on each other** (layers, data flow, which modules must not import which).

### 4. How it works: one traced path
Pick the single most representative flow (an HTTP request, a CLI invocation, one `step()` of an environment, a build pipeline run) and trace it from entry to output in numbered steps, each with `file:line` and function name. This is the most valuable section, so make it concrete.

### 5. Working on it
Exact commands in code blocks, each with its source noted (e.g. "from `pyproject.toml`", "from `.github/workflows/ci.yml`"):
- Set up / install
- Run locally
- Run tests (all, a single file, a single test)
- Lint / format / type-check
- Build / package (if applicable)

Then the conventions a contributor must follow: naming, file placement, error handling, config/env vars, how to add a new X (endpoint, command, plugin, content type), whichever extension point the project has.

### 6. Gotchas and where to start
- **Read these first:** 3–5 files, each with a one-line reason.
- **Gotchas:** non-obvious behavior, footguns, implicit coupling, required env vars, slow or flaky tests, places where the docs are out of date.
- **Good first contributions:** concrete, low-risk areas to make a first change (e.g. "add a new spell following `spells/fireball.py` as a template").
- **Open questions:** anything you couldn't determine from the code, phrased as questions to ask a maintainer.

## Step 4 — Offer follow-ups

End with one short line offering to: go deeper on a specific area, trace another flow, or save this explanation as `ONBOARDING.md` (or another file the user names) in the repo. Don't write files unless asked.
