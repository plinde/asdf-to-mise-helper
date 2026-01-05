# AGENTS.md

## Project Overview

A minimal POSIX-compliant shell helper that translates asdf commands to mise equivalents. Single shell script (`asdf-to-mise.sh`) that can be sourced in shell configs to provide a drop-in compatibility layer during migration from asdf to mise.

**Repository structure:**
```
asdf-to-mise-helper/
├── .gitignore          # Git ignore patterns
├── AGENTS.md           # This file - agent instructions
├── asdf-to-mise.sh     # The translation layer script
├── LICENSE             # MIT license
├── Makefile            # Install/uninstall/test targets
├── README.md           # User documentation
└── test.sh             # Functional tests
```

**Key characteristics:**
- Single-file shell script (POSIX sh compatible)
- Function-based command interception pattern
- Simple case statement for command routing

## Build/Lint/Test Commands

```bash
make test    # Run functional tests
make lint    # Run shellcheck on all scripts
make help    # Show all available targets
```

### Manual Testing

```bash
# Source the script in a new shell
source asdf-to-mise.sh

# Test individual command translations
asdf list                           # → mise ls
asdf list nodejs                    # → mise ls nodejs
asdf install nodejs 20.10.0         # → mise install nodejs@20.10.0
asdf set nodejs 20.10.0             # → mise use nodejs@20.10.0
asdf set -u nodejs 20.10.0          # → mise use -g nodejs@20.10.0
asdf set --home nodejs 20.10.0      # → mise use -g nodejs@20.10.0
asdf global nodejs 20.10.0          # → mise use -g nodejs@20.10.0

# Verify fall-through to real asdf
asdf plugin list
asdf current
```

### Linting (Optional)

If adding linting in future, use shellcheck:
```bash
shellcheck asdf-to-mise.sh
```

## Code Style Guidelines

### Shell Compatibility

- **Shebang**: `#!/usr/bin/env sh` (POSIX compatibility)
- **Portable shell**: POSIX-compliant features only (no bashisms)
- **Target shells**: sh, bash, zsh, dash

### Naming Conventions

| Type | Convention | Examples |
|------|------------|----------|
| Variables | `lowercase_with_underscores` | `cmd`, `tool`, `version` |
| Functions | `lowercase` | `asdf()` |
| Files | `kebab-case.sh` | `asdf-to-mise.sh` |

**Standard variable names:**
- `cmd` - the asdf subcommand being translated
- `tool` - the tool/runtime name (nodejs, python, etc.)
- `version` - the version string

### Variable Quoting

**Always quote variable expansions:**
```sh
mise install "${tool}@${version}"   # CORRECT
mise install $tool@$version         # WRONG - breaks on spaces/special chars
```

Use braces for clarity when concatenating: `"${tool}@${version}"`

### Case Statement Pattern

```sh
case "$cmd" in
    subcommand)
        mise equivalent "$@"
        ;;
    complex)
        if [ "$1" = "-flag" ]; then
            shift
            mise complex --mise-flag "$@"
        else
            mise complex "$@"
        fi
        ;;
    *)
        command asdf "$cmd" "$@"  # Fall-through to real asdf
        ;;
esac
```

### Comments

- **Header comment**: Purpose, usage, behavior at top of file
- **Inline comments**: Explain non-obvious logic only
- **Case labels**: Comments optional if self-explanatory

## Command Translation Reference

### Supported Translations

| asdf command | mise equivalent | Notes |
|--------------|-----------------|-------|
| `asdf list` | `mise ls` | No arguments |
| `asdf list <tool>` | `mise ls <tool>` | With tool filter |
| `asdf install <tool> <version>` | `mise install <tool>@<version>` | Note `@` syntax |
| `asdf set <tool> <version>` | `mise use <tool>@<version>` | Local .tool-versions |
| `asdf set -u <tool> <version>` | `mise use -g <tool>@<version>` | Global/user scope |
| `asdf set --home <tool> <version>` | `mise use -g <tool>@<version>` | Alternate global flag |
| `asdf global <tool> <version>` | `mise use -g <tool>@<version>` | Legacy global cmd |

### Version Syntax Difference

**Critical:** asdf and mise use different version syntax:
- asdf: `asdf install nodejs 20.10.0` (space-separated)
- mise: `mise install nodejs@20.10.0` (`@` separator)

The translation inserts `@`: `"${tool}@${version}"`

### Unsupported Commands (Fall-through)

These pass through to real `asdf`:
- `asdf plugin *` - plugin management
- `asdf current` - show current versions
- `asdf where` - show install path
- `asdf reshim` - recreate shims
- Any other unrecognized command

## Adding New Command Translations

### Step-by-step

1. Research the asdf command syntax: `asdf help <command>`
2. Research the mise equivalent: `mise <command> --help`
3. Add case label before `*)` fall-through
4. Handle flag variations if needed
5. Test manually (see testing section above)

### Template

```sh
newcmd)
    tool=$1
    version=$2
    mise newcmd "${tool}@${version}"
    ;;
```

## Error Handling

- **Minimal validation**: Script assumes correct usage
- **Fall-through pattern**: Unknown commands pass to real asdf
- **No error messages**: Keep output clean, let mise/asdf report errors

## Limitations

- Covers subset of common asdf commands only
- Not all asdf flags have mise equivalents
- Version strings passed through unvalidated
- Assumes mise is installed and in PATH

## Future Considerations

1. **Linting**: Add shellcheck to CI
2. **Testing**: Use bats or shunit2 for POSIX shell tests
3. **More commands**: Add `asdf uninstall`, `asdf latest`, etc.
4. **Validation**: Check argument counts, tool existence
5. **Logging**: Optional debug mode for troubleshooting
