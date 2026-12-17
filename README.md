# shell-prompt-modules

A bash prompt I put together while learning how prompts actually get built.
The idea was to keep every piece small: one function per segment, a toml file
for the things I keep tweaking, and a PROMPT_COMMAND hook that stitches the
segments together.

## What it does

- Reads segment order, separator, and colors from `prompt.toml`
- Shows `user@host`, the current directory (with `~` shorthand), the git branch,
  and the exit status of the last command
- Adds a `*` after the branch name when the working tree has changes
- Shortens long branch names instead of letting the line wrap
- Falls back to built-in defaults when a key is missing

## Edge cases I hit

- Not every directory is a git repo, so the git segment prints nothing there
- `$?` has to be captured first thing in the hook, otherwise you end up
  reporting the status of the prompt itself
- The exit segment stays quiet on success, which keeps the line short
- Colors are wrapped in `\[` and `\]` so bash measures the prompt width right

## Usage

```sh
git clone https://github.com/ilddfoxx5/shell-prompt-modules.git
cp shell-prompt-modules/prompt.toml ~/.config/prompt.toml
```

Source the entry point near the end of `~/.bashrc`:

```sh
source ~/shell-prompt-modules/bashrc-snippet.bash
```

Set `PROMPT_CONFIG` before sourcing if the config lives somewhere else.

## Testing

```sh
bash test/run_tests.sh
```

The script checks shell syntax, parses the toml with Python, and runs every
file in `test/cases/`.

## Caveats

- Needs bash 4 or newer; the loader uses arrays
- No plugin manager, no downloads, no network calls
- Tried on Linux and macOS only
