[← Crux](../README.md)

# Commands and keys

What can you type and press in Crux?

Start Crux with `crux [folder]`, or continue an earlier session with `crux --resume`. `crux --help` and `crux --version` print and exit.

## Commands

| Command | Purpose |
|---|---|
| `/model [connection:model [effort]]` | List models or switch, and choose the effort |
| `/pipeline [on \| off]` | A model, an effort and instructions for each role |
| `/embedding [connection:model \| off]` | Choose how the project index is built |
| `/auto [on \| off]` | Show or change auto mode |
| `/undo [last \| request_id [path]]` | Take back file changes |
| `/sessions [resume <id> \| new \| delete <id>]` | List, resume, start or delete sessions |
| `/keys [save <name> \| remove <name>]` | Manage saved API keys |
| `/settings` | [Spending limit, command time limit and automatic switching](models-and-pipeline.md#settings) |
| `/approvals [remove <id>]` | See or remove what you always allow |
| `/memory [edit <id> \| delete <id>]` | See, edit or delete what Crux remembers |
| `/plugins [install <src> \| update <name> \| remove <name>]` | Review, install, update or remove plugins |
| `/worktrees` | See the Git worktrees Crux created |
| `/take-control [now]` | Take over a session that is open elsewhere |
| `/stop` | Stop the current work |
| `/clear` | Clear the terminal screen |
| `/panel` | Hide or show the panel with context, usage, changed files and checks |
| `/help` | Show all commands |
| `/exit`, `/quit` | Quit Crux |

Key names for `/keys` are `anthropic`, `openai`, `google`, `team_machine` and `brave` (web search). A project can also share skills, one folder each with a `SKILL.md` under `.crux/skills/`.

## Keys

| Key | What it does |
|---|---|
| Enter | Send. While Crux works, the message is read after the current step |
| `\` then Enter, Option+Enter, Ctrl+J, or Shift+Enter where your terminal supports it | New line |
| Up, Down | Move between lines, then through what you typed since Crux started |
| Ctrl+A, Ctrl+E, Ctrl+U, Ctrl+K, Ctrl+W, Option+arrows | Edit the line |
| `/` | List the commands. Tab completes, Enter runs |
| `@` | Pick a project file |
| Up, Down and Enter, or 1 to 9 | Choose from a menu or answer a question |
| Shift+Tab | Turn auto mode on or off |
| Esc | Close a menu, or stop the current work |
| Esc twice, when idle with nothing typed | Open the `/undo` menu. Nothing is undone until you choose |
| Ctrl+C | Stop the current work. When idle, clear the input; press twice to quit |
| Ctrl+D with nothing typed | Quit |
| Ctrl+O | Show everything that was shortened. Ctrl+O, Esc or `q` goes back |

Back to [Crux](../README.md) or [Getting started](getting-started.md)
