[← Crux](../README.md)

# Models and pipeline

Which models can Crux use, how do several work together, and what does it cost?

Crux comes without a model or a key. You connect your own, and you can switch at any time with `/model`.

<img src="../images/models.png" width="492" alt="The model menu for the planning model: Gemini and Claude models, claude-sonnet-5-5 marked as current, a choice to type another model, and a note that four more need a key">

## Keys and API models

| Option | What you need | How |
|---|---|---|
| Anthropic, OpenAI or Google | Your own API key. The provider bills you directly | `/keys save anthropic`, `/keys save openai` or `/keys save google` |
| Your own model | A server that you run, reachable over HTTPS | A `.crux/models.json` file in the project, then `/keys save team_machine` |

The key is asked for separately, hidden as you type, and saved in the macOS Keychain.

## Your own model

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

`window` and `max_output` are counted in tokens. Crux asks before it uses the server, and shows you its address and which models may run auto mode's check. It asks again if either changes. The address must start with `https://`, so a plain `http://localhost` server doesn't work as the chat model. For search by meaning, Crux can use Ollama on your own Mac.

If your server can't be reached, Crux can send the request to an API model instead: see [automatic switching](#settings).

## Effort

`/model` also lets you choose an effort, which says how hard the model should think. The levels depend on the model.

## The pipeline

By default one model does everything. With `/pipeline` you choose a model and an effort for planning, implementing and, if you like, reviewing, and can give each your own instructions in a plain file.

<img src="../images/pipeline.png" width="492" alt="The pipeline menu, switched on: planning, implementing and reviewing with claude-sonnet-5-5 at high, medium and high effort, review only at the end, one fix round">

| Role | What it does |
|---|---|
| Planning | Answers questions. For a small change it hands over without a plan; for bigger work it shows you a plan and waits. It only reads |
| Implementing | The only one that changes files and runs commands. It gets the important findings of the review to fix |
| Reviewing | Reads the finished change and reports findings. It only reads. You can leave it off |

The roles work one after the other, with more model calls and more cost. You choose how often the review runs and how many fix rounds there are.

### Example instructions

Each role reads its own file in `~/.crux/pipeline/`. The files start empty, and then the model uses its own judgement. These three are a starting point, in plain language and for any programming language. Change them to fit how you work.

| File | What it adds |
|---|---|
| [planning.md](../pipeline/planning.md) | Deciding what happens to unusual input and failures, the smallest design, and what a plan must hold |
| [implementing.md](../pipeline/implementing.md) | Simple code, errors that are handled, and tests that can really fail |
| [reviewing.md](../pipeline/reviewing.md) | How to read a change, what counts as important, and how to write a finding |

Open `/pipeline` once, so that Crux creates the files. Then run this in your terminal. It fills only files that are missing or empty, so it never replaces your own text:

```bash
mkdir -p ~/.crux/pipeline
for role in planning implementing reviewing; do
  file=~/.crux/pipeline/$role.md
  [ -s "$file" ] || curl -fsSL "https://raw.githubusercontent.com/Datnguynx110605/CruxHarness/main/pipeline/$role.md" -o "$file"
done
```

`/pipeline` then shows the length of each file. A change counts from your next request.

**Make them yours:**

- **Keep them short.** The text goes with every call of its role, so you pay for it each time. The limit is 20,000 characters.
- **Put project facts in [`CRUX.md`](writing-crux-md.md)**, such as commands and folder names. These files apply to all your projects.
- **Add a rule when the same mistake happens twice**, and delete rules that change nothing.
- **Leave out what Crux already tells every model**, such as reading a file before changing it, fixing the cause, and committing only when you ask.
- They can't approve an action, give a role a new tool or raise a limit.

**What they are based on:** the mistakes we saw in [our comparison](evidence.md#compared-with-other-coding-tools), such as a space before a quoted value and tests with data that was already sorted, and these sources:

- [Google's code review guide](https://google.github.io/eng-practices/review/reviewer/looking-for.html): what to look for, and asking whether a test would fail if the code broke
- [Best practices for Claude Code](https://code.claude.com/docs/en/best-practices) and [OpenAI's Codex prompting guide](https://developers.openai.com/cookbook/examples/gpt-5/codex_prompting_guide): checks that can pass or fail, and the smallest complete change
- [A study of models that check code against requirements](https://arxiv.org/abs/2508.12358): they often reject correct code, and in many cases more often when they must also explain and fix it. So the reviewer compares point by point and doesn't have to propose a fix
- [A study of instruction files for coding agents](https://arxiv.org/abs/2602.11988): such files raised the cost by over 20% on average and didn't generally improve results. So these are short

We haven't measured yet whether these three files improve Crux's results.

## Search by meaning

Optional. Choose an embedding model with `/embedding`; without one, Crux searches by words.

<img src="../images/search-by-meaning.png" width="100%" alt="The embedding model menu: it says that with an API model, project files except secret files and part of each message go to that provider and are charged to your key; it lists Google, OpenAI and Ollama models, Another model and Off">

With an API model, the text of your project files, except secret files, and part of each message go to that provider, in every project you open. It is charged to your key and isn't part of the session's cost. With Google, use a paid key: Google may use content sent with a free key to improve its products. With Ollama, the model runs on your Mac.

## Cost and spending limit

<img src="../images/cost.png" width="621" alt="The context panel: 7k of 698k tokens used, 0%, and usage with an estimated cost of 0.02 US dollars out of a limit of 5.00, 10k tokens in and 869 out">

Crux shows the tokens used and an estimated cost. A model on your own server is counted as free. For an API model that Crux doesn't know, the estimate is deliberately high.

## Settings

`/settings` opens a menu of three settings. You can also type each change.

<img src="../images/settings.png" width="492" alt="The settings menu: spending limit 5.00 US dollars, command time limit 300 seconds, automatic switching off">

| Setting | What it does | Change it |
|---|---|---|
| Spending limit | When a session's estimated cost reaches it, 5 US dollars at first, Crux pauses and asks whether to continue. If you do, it asks again after the same amount | `/settings spend <usd>` |
| Command time limit | A command or check that runs longer is ended and counts as failed. 300 seconds at first, set for each project | `/settings timeout <sec>` |
| Automatic switching | If a model on your own server can't be reached, the request goes to the API model you name. Off at first | `/settings switch on <connection>:<model>` or `/settings switch off` |

Next: [Safety and privacy](safety-and-privacy.md)
