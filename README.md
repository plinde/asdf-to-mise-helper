# asdf-to-mise-helper

A helper function that translates asdf commands to mise equivalents, making it easier to migrate from asdf to mise.

## Features

- **POSIX-compliant**: Works with sh, bash, zsh, dash, and other POSIX shells
- **Drop-in replacement**: Intercept asdf commands and translate to mise
- **Gradual migration**: Use both asdf and mise during transition period

## Prerequisites

- [mise](https://mise.jdx.dev/) installed and in your PATH
- Optionally, asdf installed (for fall-through commands)

## Installation

Clone the repo and source in your `.zshrc`, `.bashrc`, or `.profile`:

```bash
CLONE_PATH="${CLONE_PATH:-$HOME/asdf-to-mise-helper}"
git clone https://github.com/plinde/asdf-to-mise-helper.git "$CLONE_PATH"
echo "source $CLONE_PATH/asdf-to-mise.sh" >> ~/.zshrc
```

Choose any location you prefer by setting `CLONE_PATH` before running, or use the default `~/asdf-to-mise-helper`.

## Uninstall

Remove the `source` line from your shell config and delete the cloned repo:

```bash
rm -rf ~/asdf-to-mise-helper  # or your custom CLONE_PATH
```

## Usage

Once sourced, the `asdf()` function will intercept asdf commands and translate them to mise equivalents:

| asdf command | mise translation |
|--------------|------------------|
| `asdf list` | `mise ls` |
| `asdf list <tool>` | `mise ls <tool>` |
| `asdf install <tool> <version>` | `mise install <tool>@<version>` |
| `asdf set <tool> <version>` | `mise use <tool>@<version>` |
| `asdf set -u <tool> <version>` | `mise use -g <tool>@<version>` |
| `asdf set --home <tool> <version>` | `mise use -g <tool>@<version>` |
| `asdf global <tool> <version>` | `mise use -g <tool>@<version>` |
| Any other command | Falls through to real `asdf` |

### Examples

```bash
# List all tools
asdf list

# List a specific tool
asdf list nodejs

# Install a specific version
asdf install nodejs 20.10.0

# Set local version
asdf set nodejs 20.10.0

# Set global version (with -u flag)
asdf set -u nodejs 20.10.0

# Set global version (with --home flag)
asdf set --home nodejs 20.10.0

# Set global version (legacy global command)
asdf global nodejs 20.10.0

# Unhandled commands pass through to asdf
asdf plugin list
asdf current
```

## How It Works

This helper defines an `asdf()` function that:
1. Parses the first argument (the asdf command)
2. Translates supported commands to mise equivalents
3. Falls through to the real `command asdf` for unsupported commands

This allows you to gradually migrate scripts and muscle memory from asdf to mise without changing every command at once.

## Quiet Mode

By default, the helper prints the mise equivalent command for learning purposes. To suppress this output (useful in scripts), set:

```bash
export ASDF_TO_MISE_QUIET=1
```

## Limitations

- Only covers a subset of common asdf commands
- Some asdf commands have no direct mise equivalent (these fall through to asdf)
- Version syntax differs slightly (mise uses `@` separator)

## Why?

[Mise](https://mise.jdx.dev/) is a modern, fast alternative to asdf. This helper smooths the migration path by:
- Allowing existing scripts to work without modification
- Reducing muscle memory friction during the transition
- Supporting both asdf and mise during the migration period
