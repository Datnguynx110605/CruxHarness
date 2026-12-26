<div align="center">

<img src="images/banner.svg" width="100%" alt="The Crux bear logo and name, a coding tool for your terminal. Asks first. Checks its work. Can take it back.">

**The coding tool for your terminal that asks before risky actions, checks its own work, and can take its edits back.**

[![Release](https://img.shields.io/github/v/release/Datnguynx110605/CruxHarness?label=release)](https://github.com/Datnguynx110605/CruxHarness/releases/latest)
![macOS 14+ on Apple silicon](https://img.shields.io/badge/macOS_14%2B-Apple_silicon-black)
![Your API key or your own model](https://img.shields.io/badge/model-your_key_or_your_own-blue)

[Getting started](docs/getting-started.md) · [Models and pipeline](docs/models-and-pipeline.md) · [Safety and privacy](docs/safety-and-privacy.md) · [Evidence](docs/evidence.md) · [Commands and keys](docs/commands-and-keys.md)

</div>

```bash
curl -fsSL https://raw.githubusercontent.com/Datnguynx110605/CruxHarness/main/install.sh | bash
```

The installer checks the download against its checksum, and never uses `sudo` or edits your shell files ([read it first](install.sh)). Then open a project:

```bash
cd my-project
crux
```

<img src="images/first-start.png" width="100%" alt="The first start of Crux: no model key is saved yet, and a menu offers anthropic, openai, google or Later. Above the menu, panels show the context and the changes">

Describe a change in plain language. Crux reads the code, makes the edit, runs your project's own checks and reports what passed and what didn't.

## See it work

**It asks first.** Auto mode's check was unsure about this command, so Crux asks you and shows why.

<img src="images/approval.png" width="100%" alt="The Run command box: Crux wants to run git worktree add. The reason says that auto mode's check was unsure, because the request only asked for a summary file. The choices are Allow, Always allow and Refuse">

**It looks things up.** With your Brave Search key, Crux looks facts up on the web. The model is told to name its sources and to say what it could not check; that is an instruction, not a rule in code.

<img src="images/web-search.png" width="100%" alt="A request for information about post-quantum cryptography. Crux shows the web search it made, then an answer with the NIST standards, a list of sources, and a note that it read only search snippets, not the pages">

**It says what isn't proven.** No checks were listed for this project, so Crux reports the work as not checked, with the review's open findings.

<img src="images/result.png" width="100%" alt="The end of a request: Finished, not checked. Reviewed, 2 findings open, both minor. Crux could not confirm that the checks pass, because no checks are listed in CRUX.md">

## Why Crux

<table>
<tr>
<td width="50%" valign="top">

**Asks before risk**

Commands that need the internet or must leave the sandbox, secret files, and commands known to delete work, such as `rm -r` or `git clean -f`, need your yes. [Safety and privacy](docs/safety-and-privacy.md)

</td>
<td width="50%" valign="top">

**Checks its own work**

You list your checks in `CRUX.md`, and Crux runs them after it changes code. The result says whether they passed. [Getting started](docs/getting-started.md#let-crux-check-its-work)

</td>
</tr>
<tr>
<td valign="top">

**Takes its edits back**

`/undo` restores the files Crux edited, and stops if you changed one since. It can't take back what a command did. [Getting started](docs/getting-started.md#take-edits-back)

</td>
<td valign="top">

**Your choice of model**

Use your own API key for Anthropic, OpenAI or Google, or a model you run yourself. [Models and pipeline](docs/models-and-pipeline.md)

</td>
</tr>
</table>

## Your models, your way

<table>
<tr>
<td width="50%" valign="top">

<img src="images/models.png" width="100%" alt="The model menu for the planning model: Gemini and Claude models, claude-sonnet-5-5 marked as current, a choice to type another model, and a note that more models need a key">

Switch with `/model` at any time. Crux comes without a model or a key: you connect your own, and the provider bills you directly.

</td>
<td width="50%" valign="top">

<img src="images/pipeline.png" width="100%" alt="The pipeline menu, switched on: a model and an effort for planning, implementing and reviewing, review only at the end, one fix round">

With `/pipeline`, one model plans, one implements and, if you like, one reviews. It costs more model calls. Start with our [example instructions](docs/models-and-pipeline.md#example-instructions) for each role.

</td>
</tr>
</table>

Crux shows an estimated cost, and pauses to ask when a session reaches 5 US dollars, a limit you can [change](docs/models-and-pipeline.md#settings).

## Safe by design

The model can only ask. Ordinary code, not the model, applies the rules.

```mermaid
flowchart LR
    M[The model asks] --> R{"Crux's rules"}
    R --> A[Runs]
    R --> Q[Asks you]
    R --> N[Refused]
```

- Commands run in a macOS sandbox, without internet access unless you allow it.
- [Auto mode](docs/safety-and-privacy.md#auto-mode) is on by default: a separate model call can let an ordinary command run without asking. It can be wrong, and `/auto off` turns it off.
- There is no Crux server, no account and no usage tracking.

## Tested, and honest about it

On 26 December 2026: **5,454 tests passed, none failed, 13 known gaps** (unusual private-key layouts that Crux doesn't yet hide). In 14 scripted attacks the model obeys the hostile text, so only Crux's own rules can stop it.

In a small comparison on 27 December 2026, three tools built the same two programs, once each. That is too few runs to name a winner. [See the results and their limits](docs/evidence.md#compared-with-other-coding-tools).

<img src="images/benchmark-score.svg" width="100%" alt="Score out of 100. With planning and review: Crux 99, Claude Code 98, Antigravity CLI 94. With one prompt only: Crux 85, Claude Code 100, Antigravity CLI 97.">

Not proven yet: how often Crux finishes real work, long use with real models, and very large projects. [See the evidence](docs/evidence.md).

## Guides

| Guide | What it answers |
|---|---|
| [Getting started](docs/getting-started.md) | How do I install it and make a first change? |
| [Writing CRUX.md](docs/writing-crux-md.md) | What should Crux know about my project? With a template |
| [Models and pipeline](docs/models-and-pipeline.md) | Which models can I use, and what does it cost? |
| [Safety and privacy](docs/safety-and-privacy.md) | What can Crux do without asking, and where does my code go? |
| [Evidence](docs/evidence.md) | What has been tested, and what hasn't? |
| [Commands and keys](docs/commands-and-keys.md) | What can I type and press? |

## Known limits

- Use Crux on projects that are under version control.
- Apple silicon Macs only. A Mac app is planned.
- Files over 10 MB are not read or edited, and images are not supported.
- No MCP connections or editor extension, and no parallel agents: Crux never runs two models on a request at the same time.
- Undo covers Crux's file edits, not what a command did.
- The sandbox and approvals lower the risk; they can't remove it. Read what you approve.

## Feedback and security

Report a problem or an idea in [Issues](https://github.com/Datnguynx110605/CruxHarness/issues). Leave out keys and private code. Report a vulnerability privately, as described in [SECURITY.md](SECURITY.md).

This repository holds the installer, the documents and the releases. It doesn't hold the source code, so we can't take code contributions.

## Licence

Crux is closed source. You may download and use it free of charge under the terms in [LICENSE](LICENSE). © 2026 Datnguynx110605. All rights reserved.

The part that acts is compiled to native code. The interface, the part you type into, is inside the program as shortened but readable JavaScript. You can read it there; it is closed source all the same.
