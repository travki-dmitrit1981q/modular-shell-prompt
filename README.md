# modular-shell-prompt

A small modular bash prompt. Clone it, link the entry file, and keep the segments you want.

```sh
git clone https://github.com/travki-dmitrit1981q/modular-shell-prompt ~/.bash_prompt
ln -sf ~/.bash_prompt/.bashrc ~/.bashrc
exec bash
```

After a failed command in a dirty git branch:

```text
err:1 git:feature/prompt* src >
```

A clean command from your home directory:

```text
ok ~ >
```

## How it works

`.bashrc` loads three sourced modules and installs one `PROMPT_COMMAND` hook.

- `prompt.d/core.sh` reads `config/prompt.yml` and renders the path and layout.
- `prompt.d/git.sh` prints the current branch and appends `*` when tracked files are dirty.
- `prompt.d/exit.sh` captures the last exit code before the prompt is drawn.

The config is a flat YAML subset: top-level `key: value` lines, optional quotes, and `#` comments.

## Configuration

Edit `~/.bash_prompt/config/prompt.yml`, then open a new shell or run `source ~/.bashrc`.

| Key | Default | Notes |
| --- | --- | --- |
| `symbol` | `>` | Prompt suffix |
| `separator` | space | Joins segments |
| `show_path` | `true` | Toggle the path segment |
| `path_style` | `basename` | Use `basename` or `full` |
| `show_git` | `true` | Toggle the git segment |
| `git_dirty_marker` | `*` | Appended when tracked files change |
| `show_exit` | `true` | Toggle the exit segment |
| `show_exit_ok` | `true` | Show `ok` when status is zero |
| `exit_fail_label` | `err` | Prefix for non-zero status |

Set `PROMPT_ROOT` before sourcing if the checkout lives somewhere other than `~/.bash_prompt`:

```sh
export PROMPT_ROOT="$HOME/code/bash-prompt"
source "$PROMPT_ROOT/.bashrc"
```

## Layout

```text
.bashrc              entry point and PROMPT_COMMAND hook
prompt.d/core.sh     config parser, colors, path segment
prompt.d/git.sh      branch and dirty marker
prompt.d/exit.sh     last exit code segment
config/prompt.yml    prompt layout
tests/test_prompt.sh smoke tests
```

## Development

Run the tests with bash. They do not need a network connection.

```sh
bash tests/test_prompt.sh
```

The test script creates a temporary git repository and checks the branch, dirty marker, path, and exit segments. Keep the modules POSIX-friendly bash; the prompt is sourced, not executed.

## Limits

The config parser intentionally supports only flat top-level keys. Nested YAML, anchors, and multi-line values are out of scope. Git status is limited to tracked files so large untracked trees do not slow the prompt.

MIT licensed. See `LICENSE`.
