[← Crux](../README.md)

# Getting started

How do I install Crux, make a first change and keep it under control?

## Requirements

- A Mac with Apple silicon, macOS 14 or later.
- Git.
- A model: an API key from Anthropic, OpenAI or Google, or [your own model](models-and-pipeline.md#your-own-model).

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/Datnguynx110605/CruxHarness/main/install.sh | bash
```

The installer checks the download against its checksum. It never uses `sudo` and never edits your shell files. You can [read it first](../install.sh). It puts `crux` in `~/.local/bin`; if that folder isn't in your `PATH`, the installer prints the line to add.

## Your first change

```bash
cd my-project
crux
```

1. The first time, Crux asks which model provider to use and for your key. The key is saved in the macOS Keychain.
2. Describe the change: `Add a --json option to the export command, with a test.`
3. If the request is unclear, the model is told to ask one question at a time and to wait for your OK before it changes anything. A question can offer up to three options, and you can always type your own answer. This is an instruction to the model, not a rule in code, so a model can ignore it.

   <img src="../images/question.png" width="100%" alt="The Question from Crux box asks where to write a summary file. It offers three answers, the first marked as recommended, each with why to choose it and its trade-off, and a fourth choice to type your own answer">

4. Crux shows every edit. It asks before a command uses the internet, leaves the sandbox or is known to delete work, such as `rm -r` or `git clean -f`. Another command runs without a question if you always allowed it, or if [auto mode's check](safety-and-privacy.md#auto-mode) finds it safe.

Press Esc to stop. Finished edits stay and can still be undone. A new request after a stop replaces the old task, and your earlier limits still apply.

## Take edits back

Type `/undo last`, or `/undo` to choose what to undo. If you edited a file since, undo stops and shows the conflict instead of erasing your work. Undo covers Crux's file edits, not what a command did.

## Let Crux check its work

Put a `CRUX.md` file in the project with your instructions and your checks:

```markdown
Use the standard library where possible.

## Checks

- `.venv/bin/ruff check .`
- `.venv/bin/pytest -q`
```

- The heading must be exactly `## Checks`, with each command in backticks in a bullet.
- Checks run in the sandbox, without internet. `uv run` fails there, so call the tools in `.venv/bin/`.
- Checks run in the order of the list, so put a build before the tests that need it.
- A pass that still holds isn't run again.
- After a check fails twice, the model is told to try another approach. At the fourth failure without a pass in between, the request stops. A check that already failed before the first edit counts only after it has passed once.

There is a [template](../templates/CRUX.md), and a guide to [writing a good `CRUX.md`](writing-crux-md.md).

## The results

A request that changed code ends with one of these. They come from your checks, not from the model's opinion.

| Result | Meaning |
|---|---|
| ✓ **Checked and passing** | Your checks ran and passed |
| ! **Finished, not checked** | The work is done, but nothing has proven it. You also see this when the only failing checks were already failing before the request |
| ✗ **Stopped, still failing** | The request ended while a check failed or was left unfinished. Crux says why |
| ✗ **Stopped before checking** | The request ended before your checks ran on the change |

<img src="../images/result.png" width="100%" alt="A result that reads Finished, not checked, then Reviewed, 2 findings open, both minor, and the reason: no checks are listed in CRUX.md">

## Resume

Sessions are saved as they go, so they survive a crash. Continue with `crux --resume`, or use `/sessions`.

## Update and uninstall

| To | Do this |
|---|---|
| Update | Run the install command again. Crux tells you when a new version is out and never updates by itself. |
| Uninstall | `rm ~/.local/bin/crux && rm -r ~/.local/share/crux`. Saved keys stay in the macOS Keychain unless you first remove them in Crux with `/keys remove <name>`; a `team_machine` key is kept for each server address, so remove it in a project that uses that address. |
| Also delete sessions and settings | `rm -r ~/.crux` |

Next: [Models and pipeline](models-and-pipeline.md)
