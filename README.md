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

```bash
git clone https://github.com/plinde/asdf-to-mise-helper.git
cd asdf-to-mise-helper
make install
```

Then add to your shell config (`.zshrc`, `.bashrc`, or `.profile`):

```bash
source ~/bin/asdf-to-mise.sh
```

### Check Status

```bash
make check
```

## Uninstall

```bash
make uninstall
```

Then remove the `source` line from your shell config.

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
