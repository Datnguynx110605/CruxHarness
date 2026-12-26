[← Crux](../README.md)

# Safety and privacy

What can Crux do without asking you, and where does your code go?

## How the parts are separated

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

## What runs, asks or is refused

Every file edit and command falls into one of three groups: it runs, it asks you, or it is refused.

```mermaid
flowchart TD
    A[The model asks for an action] --> K{Known, and never forbidden?}
    K -->|no| R[Refused]
    K -->|yes| T{What is it?}
    T -->|"read or edit a normal project file"| G[Runs]
    T -->|"secret file, outside the project, or a change to a protected file"| Q[You decide]
    T -->|"command that needs the internet or must leave the sandbox"| Q
    T -->|"command known to delete work"| Q
    T -->|"any other command"| W{Always allowed by you?}
    W -->|yes| G
    W -->|no| O{Auto mode on?}
    O -->|no| Q
    O -->|yes| X{Separate check says it is safe?}
    X -->|yes| G
    X -->|"no, or not sure"| Q
```

| Action | What happens |
|---|---|
| Read or edit a normal project file | Runs |
| Read or change a secret file (such as `.env` or a private key), or a file outside the project | Asks |
| Read or change a file in Crux's own folder (`~/.crux`), apart from reading installed plugin files | Refused |
| Change a protected file: Git hooks, build server files, `CRUX.md`, editor and AI tool settings | Asks |
| Save something to memory | Asks |
| A command that needs the internet, must leave the sandbox or is known to delete work, such as `rm -r` or `git clean -f` | Asks every time the model wants to run it. It can't be "always allowed" |
| Another command | Runs if you always allowed that exact command, or auto mode's check finds it safe. Otherwise asks |
| A command that asks for administrator rights, reads Keychain passwords, uses Crux's own folder (installed plugin files may run), hides characters or is longer than 10,000 characters | Refused |
| Leaving the sandbox before the sandbox has blocked the command | Refused |
| Search the web (only with your Brave key), or open a page that search found | Runs, and is shown. The model writes the search words |

See what you always allow, and remove it, with `/approvals`.

| Risk | What Crux does |
|---|---|
| A command damages your Mac | Commands run in a macOS sandbox. By default they can't change your files outside the project, or read the rest of your home folder except what developer tools need |
| Code or data is sent out | Commands have no internet access unless you allow it each time. A web search is not a command: it runs without asking |
| Passwords and keys leak | Known secret files stay closed unless you agree, and keys in well-known formats are hidden |
| A web page or file gives the model orders | The safety rules are code, so text can't change them. A changed `CRUX.md` is shown to you before it is used |
| A command hides part of itself | Commands with invisible characters are refused |
| Undo erases your own work | If you edited the file since, undo stops and shows the conflict |

## Auto mode

<img src="../images/auto-mode.png" width="492" alt="The auto mode menu with On marked as current, Off below it, and the typed forms /auto on and /auto off">

<img src="../images/approval.png" width="100%" alt="The Run command box: auto mode's check was unsure about a git worktree command, so Crux shows the reason and offers Allow, Always allow and Refuse">

Auto mode is on by default, so a separate call to your model decides whether an ordinary command runs without asking you. That check is the model's judgement and can be wrong, and API models are trusted without a test. `/auto off` turns it off for the session, and it stays off when you resume that session. Your own model can run the check only when `.crux/models.json` marks it with `"auto_mode": true` and you agree.

Auto mode only stands in for you on ordinary commands. It doesn't decide about secret files, files outside the project, changes to protected files, commands that need the internet or must leave the sandbox, plugin commands, commands known to delete work, or the spending limit.

## Web pages

- Web search uses Brave Search and needs your key: `/keys save brave`. Without one, Crux says once that it can't search.
- A page that Crux's own web search found opens without asking. That covers that one address, not its site.
- Any other address asks first, unless you always allowed its site. You can allow the address, or always allow the site. After you allow a site once, other pages on it open for the rest of the session without asking only if you wrote the address or it came from a search or an opened page.
- Addresses on your own Mac or private network are refused.
- A search runs without asking and sends its words to Brave. The model is told never to put project text in them; that is an instruction, not a rule in code.

## Privacy

There is no Crux server, no account and no usage tracking.

| Data | Where it goes |
|---|---|
| Your requests, and the code Crux reads | The model you connected: a provider, under your own API key and its terms, or your own server. With [automatic switching](models-and-pipeline.md#settings) on, a request can also go to the API model that you named |
| Text of project files, and part of your messages, for search by meaning | The embedding model you chose. Nothing is sent if you didn't choose one |
| Web searches and pages | Brave Search and the sites Crux opens. Each one is shown. Searches go without asking |
| API keys | The macOS Keychain. A key is sent only to the provider or server it belongs to |
| Sessions, settings and memory | `~/.crux` on your Mac |
| Update check | Reads this repository's version tags from GitHub |

## Limits of the protection

- The sandbox and approvals lower the risk; they can't remove it. Read what you approve.
- A command that you allow to leave the sandbox runs without protection, with access to everything your account can reach.
- Undo can't take back what a command did.
- Crux recognises commands that delete work by their words. Deleting single files with a plain `rm`, overwriting a file, or a script that deletes is judged like any other command, so auto mode's check may let it run. The same goes for `rm -r` on build folders only, such as `rm -r build`.
- Some private keys written in unusual layouts aren't recognised yet. See [Evidence](evidence.md#our-tests).

Next: [Evidence](evidence.md)
