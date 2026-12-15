---
description: Generate or update AGENTS.md for this repository
argument-hint: "[focus]"
---
Create or update the repository instruction file, normally `AGENTS.md`.

Goal: a compact file that stops future pi sessions from guessing wrong and helps them ramp up fast. Every line must answer: "Would an agent likely miss this without help?" If not, leave it out.

User focus or constraints: ${ARGUMENTS:-No extra focus.}
Honor the focus unless repo evidence contradicts it. Then follow the evidence and say so.

## Investigate (read-only)

Work from the repository root: the git root, or the current directory when there is no git repository.

Read the highest-value sources first:
- `README*`, root manifests, workspace config, lockfiles
- task runner (`justfile`, `Makefile`), build, test, lint, formatter, typecheck, and codegen config
- CI workflows and pre-commit hooks
- existing instruction files: `AGENTS.override.md`, `AGENTS.md`, `AGENTS.MD`, `CLAUDE.md`, `CLAUDE.MD`, `.cursorrules`, `.github/copilot-instructions.md`

Do not copy rules that exist only in the user's global agent instructions. They are not repo-specific and other users do not have them.

Stop once config and CI explain the commands and layout. Read at most about 5 code files, and only to find entrypoints, package boundaries, or execution flow that config cannot show.

Trust executable sources over prose. If docs conflict with config or scripts, keep only what you can verify.

Never run build, test, lint, or task commands. Confirm command names against manifests, the task runner, or CI.

## Extract

Keep only facts an agent would otherwise get wrong:
- exact commands, including single test, single package, and focused verification
- command order when it matters, for example `just lint` then `just test`
- entrypoints, package boundaries, and ownership of major directories
- toolchain quirks: generated code, migrations, codegen, special env loading, dev servers
- test prerequisites: fixtures, required services, expensive suites
- constraints from existing instruction files that still hold

Never invent commands or write example placeholders such as `TestName`. Omit a category when the repo does not document it, including single-test commands.

## Ask

Ask at most one batch of short questions in chat, and only for important facts the repo cannot answer: undocumented team conventions, branch or PR or release expectations, missing setup prerequisites.

Put non-blocking unknowns in an "Assumptions" list next to the proposal instead of asking. When the user cannot reply, for example in print mode, do not ask questions. Put open points in the Assumptions list and omit any Questions section.

## Propose before writing

Show the result and wait for approval. Write nothing without approval. If approval is not possible, for example in print mode, stop after the proposal. Write only the instruction file and an optional skill. Do not touch other files.

- If the repo root has no instruction file, show the full proposed `AGENTS.md`.
- If an instruction file exists, improve that exact file. Show a diff. Preserve verified useful lines. List every removed line with its reason.
- Pi loads only the first file it finds in this order: `AGENTS.override.md`, `AGENTS.md`, `AGENTS.MD`, `CLAUDE.md`, `CLAUDE.MD`. Never create a file that shadows an existing one.
- If the existing file is `CLAUDE.md`, update it in place and offer a rename to `AGENTS.md` in the proposal. `AGENTS.md` is the portable name. Do not create both files without approval. Fold in content from a shadowed instruction file only when it still holds, and report that in the proposal, not inside the instruction file. Never add meta-commentary about other instruction files to the output file.

## Self-check before proposing

Delete every bullet or sentence that is not a command, path, constraint, or gotcha, or that you did not verify. Keep headings. Then check:
- no generic advice, tutorials, exhaustive file trees, or speculation
- no secret values or credential material; variable names only
- no restated `README*` prose; exact commands and caveats are fine
- length is 150 lines or fewer; move a long procedure into a skill
- short sections and bullets, sized to the repo

## Skills

Default: create no skill. Write `.pi/skills/<name>/SKILL.md` only when all are true:
- the workflow has 3 or more ordered steps or commands
- it triggers for a distinct task, not every task
- it is too long for `AGENTS.md`, more than about 15 lines
- its commands are verified from repo config

Use at most 1 skill per run. Write it to `.pi/skills/<name>/SKILL.md` at the repo root. The directory name and frontmatter `name` must match and use only lowercase letters, numbers, and hyphens, at most 64 characters. The `description` states what the skill does and when to use it, at most 1024 characters. Do not create a skill for build or test commands. Note that `.pi/skills/` is pi-only while `AGENTS.md` is portable.

## After writing

Report:
- files written
- assumptions made
- anything left unverified
- an active session needs `/reload` to load new or changed instruction files and skills
- if a skill was written: the project must be trusted
