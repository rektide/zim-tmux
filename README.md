# zim-tmux

> [Zimfw](https://zimfw.sh/) module providing `tmuxLsd` — `tmux ls`, but useful.

`tmux ls` dumps raw session lines in creation order. `tmuxLsd` renders them as
an aligned table that's actually scannable, sortable by what you usually care
about (last activity, age, size, name), with a clear marker for sessions you've
wandered away from.

## Usage

```
tmuxLsd [activity|created|name|wins]
```

| Argument         | Sorts by                  |
| ---------------- | ------------------------- |
| `activity` (default) | most-recently-active first |
| `created`        | oldest session first       |
| `name`           | session name (lexical)     |
| `wins`           | window count               |

A trailing caret (`^`) marks a session with **no client attached**.

```
$ tmuxLsd
name       wins  created             activity
0          1     2025-06-20T09:12    2025-06-25T14:02
main       4     2025-06-22T18:44    2025-06-25T14:31
dev        3     2025-06-19T08:30    2025-06-25T14:28
scratch    2     2025-06-24T11:05    2025-06-25T13:50  ^
```

`scratch` is detached (no one's looking at it); the rest have a client.

## How it works

One `tmux ls -F` call emits five fields per session — last activity, creation
time, name, window count, and attach state — tab-separated. The stream is piped
through `sort`, reformatted into local time via GNU `date -d @<epoch>`, and
aligned with `column -t`.

### Dual-mode file

[`tmuxLsd`](tmuxLsd) is both the function definition and a runnable script. It
tells the two apart via `$ZSH_EVAL_CONTEXT`, which is `toplevel` only when the
file is executed and gains a `file` segment on every `source`:

- **sourced** by [`init.zsh`](init.zsh) at module load → defines `tmuxLsd`,
  runs nothing;
- **executed** directly (`path/to/tmuxLsd name`) → defines then runs it.

So the module never touches `PATH`, and loading has no side effects.

### miller variant

For richer table ops (filtering, joins, re-sorting), swap the trailing
`column -t` for miller — see the note at the bottom of [`tmuxLsd`](tmuxLsd):

```
| mlr --itsv --opprint cat
```

## Requirements

- `tmux`
- GNU `date` (`date -d @<epoch>` — the stock Linux coreutils build)
- `column(1)` (`util-linux`)

## Install

Add to your `~/.zimrc`:

```
zmodule rektide/zim-tmux
```

On load, [`init.zsh`](init.zsh) bails out unless `tmux` is on `PATH`, then
sources [`tmuxLsd`](tmuxLsd) — which *defines* the function (see
[dual-mode](#dual-mode-file)) without running anything. The same file is also
executable directly for use outside a zsh that has the module loaded.
