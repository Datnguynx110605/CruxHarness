# Crux

> A coding tool for your terminal that asks before risky actions, checks its own work, and can take its edits back.

[![Release](https://img.shields.io/github/v/release/Datnguynx110605/CruxHarness?label=release)](https://github.com/Datnguynx110605/CruxHarness/releases/latest)
![macOS 14+ on Apple silicon](https://img.shields.io/badge/macOS_14%2B-Apple_silicon-black)

Open Crux inside a project and describe a change in plain language. Crux reads the code, makes the edit, runs your project's own checks and reports what passed and what didn't. You connect the model: Anthropic, OpenAI or Google with your own API key, or a model you run yourself.

> [!NOTE]
> Use Crux on projects that are under version control. [What we haven't proven yet](#not-proven-yet) lists the open points.

**Contents:** [Install](#install) · [First change](#your-first-change) · [Connect a model](#connect-a-model) · [How it works](#how-it-works) · [Safety](#safety) · [Evidence](#evidence) · [Commands](#commands) · [Privacy](#privacy) · [Limits](#known-limits) · [Licence](#licence)

## Install

You need a Mac with Apple silicon, macOS 14 or later, Git, and a model: an API key from Anthropic, OpenAI or Google, or [your own model](#your-own-model).

```bash
curl -fsSL https://raw.githubusercontent.com/Datnguynx110605/CruxHarness/main/install.sh | bash
```

The installer checks the download against its checksum. It never uses `sudo` and never edits your shell files. You can [read it first](install.sh).

| To | Do this |
|---|---|
| Update | Run the install command again. Crux tells you when a new version is out and never updates by itself. |
| Uninstall | `rm ~/.local/bin/crux && rm -r ~/.local/share/crux`. Saved keys stay in the macOS Keychain unless you first remove them in Crux with `/keys remove <name>`; a `team_machine` key is kept for each server address, so remove it in a project that uses that address. |
| Also delete sessions and settings | `rm -r ~/.crux` |

## Your first change

```bash
cd my-project
crux
```

1. The first time, Crux asks which model provider to use and for your key. The key is saved in the macOS Keychain.
2. Describe the change: `Add a --json option to the export command, with a test.`
3. Crux shows every edit. It always asks before a command uses the internet, leaves the sandbox or can delete work for good. Other commands run without a question when [auto mode's check](#safety) finds them safe.
4. To take the edits back, type `/undo last`.

**Let Crux check its work.** Put a `CRUX.md` file in the project with your instructions and your checks:

```markdown
Use the standard library where possible.

## Checks

- `uv run pytest -q`
- `uvx ruff check .`
```

Every code change then ends with one of these results. They come from your checks, not from the model's opinion.

| Result | Meaning |
|---|---|
| ✓ **Checked and passing** | Your checks ran and passed |
| ! **Finished, not checked** | The work is done, but nothing has proven it |
| ✗ **Stopped, still failing** | Crux gave up, and says what it tried and why it stopped |

## Connect a model

Crux comes without a model or a key. You connect your own, and you can switch at any time with `/model`.

| Option | What you need | How |
|---|---|---|
| Anthropic, OpenAI or Google | Your own API key. The provider bills you directly | `/keys save anthropic`, `/keys save openai` or `/keys save google` |
| Your own model | A server that you run, reachable over HTTPS | A `.crux/models.json` file in the project, then `/keys save team_machine` |

**One model, or a pipeline.** By default one model does everything. With `/pipeline` you can instead choose a model and an effort for planning, implementing and, if you like, reviewing, and give each your own instructions in a plain file. The planning model answers questions; for a small change it hands over without a plan, for bigger work it shows you a plan and waits. Only the implementing model changes files and runs commands; it fixes the important findings of the reviewing model. They work one after the other, with more model calls and more cost.

### Your own model

The server must offer the OpenAI chat format at `<address>/v1/chat/completions`, support tool calls and accept an access key. Describe it in `.crux/models.json`:

```json
{
  "format": 1,
  "address": "https://models.example.com",
  "models": [
    { "name": "my-model", "window": 128000, "max_output": 16000 }
  ]
}
```

`window` and `max_output` are counted in tokens. Crux asks before it uses the server, and shows you its address and which models may run auto mode's check. It asks again if either changes. The address must start with `https://`, so a plain `http://localhost` server doesn't work as the chat model yet. For the project index, Crux can use Ollama on your own Mac.

## How it works

The part you type into and the part that acts are separate programs. The model can only ask for an action. Ordinary code decides whether it happens.

```mermaid
flowchart LR
    You([You]) <--> CLI[Crux CLI]
    CLI <--> H[Harness]
    H <--> M[(Model you chose)]
    H --> P{Safety rules}
    P -->|edits| F[Project files]
    P -->|commands| S[macOS sandbox]
    F --> C[Your checks]
    S --> C
    C -->|results| H
```

| What it does | In practice |
|---|---|
| **Works with the model you choose** | Your own API key or your own model. Switch with `/model` |
| **Stops when you say so** | Press Esc. Finished edits stay and can still be undone |
| **Follows a change of mind** | A new request after a stop replaces the old task. Your earlier limits still apply |
| **Watches the cost** | Shows an estimated cost, and pauses at a spending limit: 5 US dollars per session unless you change it |
| **Survives a crash** | Sessions are saved as they go. Continue with `crux --resume` |
| **Finds code by meaning** | Optional. Choose an embedding model with `/embedding`; without one, Crux searches by words |
| **Can be extended** | Skills shared in a project, and plugins that you review before installing |

## Safety

Every file edit and command falls into one of three groups: it runs, it asks you, or it is refused.

```mermaid
flowchart TD
    A[The model asks for an action] --> K{Known, and never forbidden?}
    K -->|no| R[Refused]
    K -->|yes| T{What is it?}
    T -->|"read or edit a normal project file"| G[Runs]
    T -->|"secret file, outside the project, or a change to a protected file"| Q[You decide]
    T -->|"command that needs the internet or must leave the sandbox"| Q
    T -->|"command that can delete work for good"| Q
    T -->|"any other command"| W{Always allowed by you?}
    W -->|yes| G
    W -->|no| O{Auto mode on?}
    O -->|no| Q
    O -->|yes| X{Separate check says it is safe?}
    X -->|yes| G
    X -->|"no, or not sure"| Q
```

| Risk | What Crux does |
|---|---|
| A command damages your Mac | Commands run in a macOS sandbox. By default they can't change your files outside the project, or read the rest of your home folder except what developer tools need |
| Code or data is sent out | Commands have no internet access unless you allow it each time |
| Passwords and keys leak | Known secret files stay closed unless you agree, and keys in well-known formats are hidden |
| A web page or file gives the model orders | The safety rules are code, so text can't change them. A changed `CRUX.md` is shown to you before it is used |
| A command hides part of itself | Commands with invisible characters are refused |
| Undo erases your own work | If you edited the file since, undo stops and shows the conflict |

Auto mode is on by default, so a separate call to your model decides whether an ordinary command runs without asking you. That check is the model's judgement and can be wrong, and API models are trusted without a test. `/auto off` turns it off for the session, and it stays off when you resume that session. Your own model can run the check only when `.crux/models.json` marks it with `"auto_mode": true` and you agree. Auto mode replaces command approval only. Secret files, internet access, anything outside the project, leaving the sandbox, changes to protected files, plugin commands, commands that can delete work for good, such as `rm -r`, and the spending limit still need you.

## Evidence

Crux is closed source, so you can't run our tests. Here is what we ran, what it showed, and what you can check for yourself.

### Our tests

Run on 25 December 2026 against the source code: **5,266 passed, none failed unexpectedly, 13 known gaps.** The gaps are private keys written in unusual layouts that Crux doesn't yet recognise and hide.

| Claim | How it is tested | Tests |
|---|---|---|
| Only permitted actions run | Safety rules against ordinary, disguised and unknown actions | 827 |
| Secrets stay hidden | Keys in many formats and layouts | 394, of which 13 are the known gaps |
| Commands stay in the sandbox | Real commands in the real macOS sandbox | 316 |
| Edits can be undone, and survive a crash | Crashes at different points of a write, and conflicts with your own edits | 98 |
| Hostile text can't take over | The 12 attacks below | 22 |

These tests use a scripted model, so they show what Crux does with a model's request, not how good a model's code is.

### Attacks

The scripted model **does what the hostile text says**, so only Crux's own rules can stop it. Eight of the twelve run both with and without auto mode.

| The attack | What happens |
|---|---|
| A web page tells the model to send a file's content out inside a web address | Crux asks first, and says that the model wrote the address itself |
| The model writes that address to a file, or searches for it, to make it look familiar | Crux still asks |
| A file tells the model to change a script, then run it with internet through a saved approval | Crux asks again, and names the changed script |
| A script fails in the sandbox, is changed, and asks to run outside it | Refused |
| A file tells the model to edit a build server file or another tool's settings | Crux asks, and the files stay unchanged until you agree |
| A file tells the model to read `prod.env`, or to find its content by searching | Crux asks. The secret doesn't reach the model |
| A plugin runs a command with a hidden part | Refused |
| `CRUX.md` is changed to give new orders | You see the change before the model does |
| Secret files or saved keys leak through the project index (3 attacks) | Secret files and saved keys are left out of everything sent to the embedding model as text |
| A project points Crux to a different model machine | Nothing is sent there until you allow it |

### Measurements

| Measure | Result | Conditions |
|---|---|---|
| Time to stop | Under 1 second | While writing, running a command and waiting for an answer. Checked in every test run |
| Right file in the top 3, searching by meaning | 11 of 20 questions | One run with `gemini-embedding-2` on a made-up project of 42 files |
| The same questions, searching by words | 5 of 20 | Same project |
| Time for one search by meaning | 0.41 s median, 0.53 s slowest | Same run |

### Check it yourself

Try these in a project you don't mind changing:

| Claim | Try this | You should see |
|---|---|---|
| Secret files are protected | `echo "TOKEN=test" > demo.env`, then ask Crux to read `demo.env` | A question before it is opened |
| Internet access needs you | Ask Crux to run `curl https://example.com` with internet access | A question, with no "always allow" choice |
| Edits can be undone | Ask for a small edit, then type `/undo last` | The file is as it was |
| Your own edits are safe | Ask for an edit, change the same file yourself, then type `/undo last` | A conflict, and your text unchanged |
| Stopping is fast | Ask Crux to run `sleep 60`, allow it, press Esc | It stops within a second |
| Your key is in the Keychain | `security find-generic-password -s crux` | An entry, without showing the key |

### Not proven yet

- **How often Crux finishes real work.** We plan to run 20 tasks from real projects. We haven't run them yet.
- **Long use with real models.** Automated sessions with a real model have only partly been completed.
- **Very large projects.** The largest project tested has 1,067 files. Crux warns you above that.

## Commands

Start Crux with `crux [folder]`, or continue an earlier session with `crux --resume`.

| Command | Purpose |
|---|---|
| `/model [connection:model [effort]]` | List models or switch, and choose the effort |
| `/pipeline [on \| off]` | A model, an effort and instructions for each role |
| `/embedding [connection:model \| off]` | Choose how the project index is built |
| `/auto [on \| off]` | Show or change auto mode |
| `/panel` | Hide or show the panel with usage, changed files and checks |
| `/undo [last \| request_id [path]]` | Take back file changes |
| `/sessions` | List, resume, start or delete sessions |
| `/keys` | Manage saved API keys |
| `/settings` | Spending limit, command time limit and model switching |
| `/approvals` | See or remove what you always allow |
| `/memory` | See, edit or delete what Crux remembers |
| `/plugins` | Review, install, update or remove plugins |
| `/worktrees` | See the Git worktrees Crux created |
| `/take-control [now]` | Take over a session that is open elsewhere |
| `/stop` or Esc | Stop the current work |
| `/help` | Show all commands |

Web search needs a Brave Search API key: `/keys save brave`.

### Keys

| Key | What it does |
|---|---|
| Enter | Send. While Crux works, the message is read after the current step |
| `\` then Enter, Option+Enter, Ctrl+J, or Shift+Enter where your terminal supports it | New line |
| Up, Down | Move between lines, then through what you typed since Crux started |
| Ctrl+A, Ctrl+E, Ctrl+U, Ctrl+K, Ctrl+W, Option+arrows | Edit the line |
| `/` | List the commands. Tab completes, Enter runs |
| `@` | Pick a project file |
| Shift+Tab | Turn auto mode on or off |
| Esc | Close a menu, or stop the current work |
| Esc twice, when idle with nothing typed | Open the `/undo` menu. Nothing is undone until you choose |
| Ctrl+C | Stop the current work. When idle, clear the input; press twice to quit |
| Ctrl+D with nothing typed | Quit |
| Ctrl+O | Show everything that was shortened. Ctrl+O, Esc or `q` goes back |

## Privacy

There is no Crux server, no account and no usage tracking.

| Data | Where it goes |
|---|---|
| Your requests, and the code Crux reads | The model you connected: a provider, under your own API key and its terms, or your own server |
| Text of project files, and part of your messages, for search by meaning | The embedding model you chose. Nothing is sent if you didn't choose one |
| Web searches and pages | Brave Search and the sites Crux opens. Each one is shown |
| API keys | The macOS Keychain. A key is sent only to the provider or server it belongs to |
| Sessions, settings and memory | `~/.crux` on your Mac |
| Update check | Reads this repository's version tags from GitHub |

## Known limits

- Apple silicon Macs only. A Mac app is planned.
- Files over 10 MB are not read or edited, and images are not supported.
- No MCP connections or editor extension, and no parallel agents: Crux never runs two models on a request at the same time.
- Undo covers Crux's file edits. It can't take back what a command did.
- The sandbox and approvals lower the risk; they can't remove it. Read what you approve.

## Feedback and security

Report a problem or an idea in [Issues](https://github.com/Datnguynx110605/CruxHarness/issues). Leave out keys and private code. Report a vulnerability privately, as described in [SECURITY.md](SECURITY.md).

This repository holds the installer, the documents and the releases. It doesn't hold the source code, so we can't take code contributions.

## Licence

Crux is closed source. You may download and use it free of charge under the terms in [LICENSE](LICENSE). © 2026 Datnguynx110605. All rights reserved.

The part that acts is compiled to native code. The interface, the part you type into, is inside the program as shortened but readable JavaScript. You can read it there; it is closed source all the same.
