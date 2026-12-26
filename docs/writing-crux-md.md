[← Crux](../README.md)

# Writing CRUX.md

What should Crux know about your project, and how does it check its work?

`CRUX.md` is a file in the main folder of your project. It holds two things: instructions that every model gets, and the checks that decide whether a change works.

**Start here:** copy the [template](../templates/CRUX.md) into your project as `CRUX.md`, fill in each `<...>`, and delete the lines you don't need. Or [let an agent write the first version](#let-an-agent-write-it).

## The checks

This is the most useful part. Crux runs these commands itself, so "it works" comes from your tools and not from the model's opinion.

```markdown
## Checks

- `.venv/bin/ruff check .`
- `.venv/bin/ruff format --check .`
- `.venv/bin/pytest -q`
```

Crux never guesses a check. If the form is wrong, it finds none:

| Write it like this | Not like this |
|---|---|
| The heading is exactly `## Checks` | `# Checks`, `## Tests` or `## checks` |
| Each check is a bullet that starts the line with `- ` or `* ` | An indented bullet, a numbered list or a code block |
| The command stands in backticks, one for each bullet | Two commands in one bullet: only the first one counts |

How they run:

- **In the sandbox, without internet.** Choose commands that use what is already installed. For example, `uv run` fails there, so call the tool in `.venv/bin/` instead.
- **In the order of the list.** Put quick checks first, and a build before the tests that need it.
- **Before the first edit too**, so that Crux can tell old failures from new ones. It skips this if they take longer than 2 minutes in total.
- **With a time limit** of 300 seconds each, which you can [change](models-and-pipeline.md#settings). Leave out slow tests, and commands that never end, such as a server or a watcher.
- **They must not change files.** Use the checking form of a tool, such as `--check`, and put the fixing form under your commands.

## The instructions

Crux sends this text with every call to a model, so each line costs a little every time. For each line, ask two questions:

1. **Could the model find this out by reading the project?** Then leave it out.
2. **Would a model do something wrong without it?** If not, leave it out.

| Worth writing | Leave out |
|---|---|
| The exact command for one test | A description of every folder |
| "Don't edit `src/api/generated/`. Run `make api` instead" | "Write clean code" |
| "Amounts are whole cents, because decimals caused rounding errors" | What the README already says |
| "Ask before you change the database schema" | Style rules that a formatter applies |
| A command that fails in the sandbox, and what to do | Passwords, keys and private addresses |

- **Be exact.** "Errors go to stderr and exit with 1" can be followed. "Handle errors well" can't.
- **Give the reason** when a rule looks strange, so that nobody "fixes" it.
- **Say what to do**, not only what to avoid.
- **Keep it true.** A wrong command is worse than none. Change the file in the same change that makes it outdated.
- **Keep it short.** One screen is enough for most projects. Add a line when the same mistake happens twice.
- **Don't repeat what Crux already tells every model:** read a file before changing it, follow the style nearby, fix the cause, add tests, never weaken a test, and commit only when you ask.

Rules for how you like to work in every project belong in the [pipeline instructions](models-and-pipeline.md#example-instructions).

## Example

A small Python project:

```markdown
# invoices

A command-line tool that turns time sheets into invoices for our accounting team.

## Project

- Python 3.13. Standard library only at runtime.
- Code in `src/invoices/`, tests in `tests/`.
- `src/invoices/rates.py` is generated. Change `rates.csv` and run `make rates` instead.

## Commands

- Install: `uv sync`. It fails in Crux's sandbox. Run it again outside the sandbox, which asks the developer.
- Run one test: `.venv/bin/pytest -q tests/test_tax.py::test_rounding`
- Fix formatting: `.venv/bin/ruff format .`

## Rules

- Amounts are whole cents, because decimals caused rounding errors.
- An invoice number is never used again, also after an invoice is deleted.
- Follow `src/invoices/export.py` for a new command.

## Ask first

- A new dependency, or a change to the format of saved invoices.

## Checks

- `.venv/bin/ruff check .`
- `.venv/bin/ruff format --check .`
- `.venv/bin/pytest -q`
```

## Let an agent write it

Paste this into Crux or another coding agent, in your project. Read the result before you use it. An agent easily writes too much, and only you know the reasons behind your rules.

```text
Write a CRUX.md file for this project, in its main folder. CRUX.md gives the coding tool Crux
its instructions and its checks. If the file exists, improve it and keep what is still true.

First look at the project: the README, the package and build files, the CI configuration, the
tests, and any instruction files for other tools. Take commands from these files. Don't invent any.

Then ask me, one question at a time, about what the files can't tell you: decisions and their
reasons, mistakes that keep happening, what needs my decision first, and what must never be done.

Write only what a model can't find out by reading the project and would get wrong without it.
Leave out folder descriptions, general advice, what the README says, and anything secret.
Use these sections, and leave out an empty one:
a title with one or two sentences, Project, Commands, Rules, Ask first, Never, Checks.
Aim for one screen of text.

The Checks section has a strict form:
- The heading is exactly "## Checks".
- Each check is one bullet that starts the line with "- ", with one command in backticks.
- No numbered list, no indented bullets, no code block.
- The commands run in a sandbox without internet, in this order, with 300 seconds each. They must
  end by themselves and must not change files. Use tools that are already installed in the project,
  such as .venv/bin/pytest and not "uv run pytest".
- Quick checks come first, and a build comes before the tests that need it.

Run each check once and tell me which ones pass. At the end, list what you were not sure about.
```

## When Crux reads it

- Crux asks before it uses the file the first time, and again when it has changed. It shows you what changed.
- Only the `CRUX.md` in the main folder counts, not one in a subfolder. It must be UTF-8 text.
- If Crux wants to change the file, it asks you first.
- To see whether your checks were found, look at that first question. It says how many there are.

## What this is based on

How Crux reads the file, our own projects, and these sources:

- [Best practices for Claude Code](https://code.claude.com/docs/en/best-practices): exact commands, and leaving out what the model can find itself
- [GitHub's look at over 2,500 instruction files](https://github.blog/ai-and-ml/github-copilot/how-to-write-a-great-agents-md-lessons-from-over-2500-repositories/): commands, and clear limits for "ask first" and "never"
- [A study of instruction files for coding agents](https://arxiv.org/abs/2602.11988): overviews of the project didn't help, files written by a model did worse on average than files written by developers, and both raised the cost

Next: [Models and pipeline](models-and-pipeline.md)
