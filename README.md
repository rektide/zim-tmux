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

```
$ tmuxLsd name
name       wins  created             activity
0          1     2025-06-20T09:12    2025-06-25T14:02
dev        3     2025-06-19T08:30    2025-06-25T14:28
main       4     2025-06-22T18:44    2025-06-25T14:31
scratch    2     2025-06-24T11:05    2025-06-25T13:50  ^
```

## How it works

One `tmux ls -F` call emits five fields per session — last activity, creation
time, name, window count, and attach state — tab-separated. The stream is piped
through `sort`, reformatted into local time via GNU `date -d @<epoch>`, and
aligned with `column -t`.

### miller variant

For richer table ops (filtering, joins, re-sorting), swap the trailing
`column -t` for miller — see the note at the bottom of
[`functions/tmuxLsd`](functions/tmuxLsd):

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

On load, [`init.zsh`](init.zsh) is a no-op unless `tmux` is on `PATH`; the
`tmuxLsd` function itself is autoloaded on first call from
[`functions/`](functions).
