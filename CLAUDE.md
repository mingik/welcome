# CLAUDE.md — AI Assistant Guide for `atom/welcome`

## Overview

This is `welcome`, a private [Atom](https://atom.io) editor package that displays a welcome buffer with helpful information the very first time Atom is opened. It is one of the core built-in packages bundled with Atom.

- **Version**: 0.8.0
- **License**: MIT (Copyright GitHub Inc.)
- **Language**: CoffeeScript
- **Package type**: Private Atom package (not published to npm)
- **Entry point**: `./lib/welcome` (resolves to `lib/welcome.coffee`)

---

## Repository Structure

```
welcome/
├── lib/
│   ├── welcome.coffee   # Main package module (activation logic)
│   └── welcome.md       # Markdown content shown in the welcome buffer
├── package.json         # Atom package manifest and metadata
├── README.md            # Brief package description
├── CONTRIBUTING.md      # Points to the Atom contributing guide
├── LICENSE.md           # MIT License
└── .travis.yml          # CI configuration (builds via apm)
```

### Key Files

| File | Purpose |
|------|---------|
| `lib/welcome.coffee` | Atom package entry point — registers commands, reads config, opens the welcome buffer |
| `lib/welcome.md` | The actual welcome content rendered inside Atom on first launch |
| `package.json` | Package metadata; `engines.atom` pins the minimum compatible Atom version |
| `.travis.yml` | Travis CI config; uses `apm` (Atom Package Manager) build script fetched from GitHub |

---

## Architecture

The package follows the standard Atom package interface:

### `lib/welcome.coffee`

```coffeescript
module.exports =
  configDefaults:
    showOnStartup: true       # Persisted per-user setting

  activate: ->
    # Registers the manual trigger command
    atom.workspaceView.command 'welcome:show-welcome-buffer', => @show()
    # On first launch: show once and immediately disable future auto-show
    if atom.config.get('welcome.showOnStartup')
      @show()
      atom.config.set('welcome.showOnStartup', false)

  show: ->
    # Opens welcome.md as a read-only buffer in the Atom workspace
    atom.workspaceView.open path.join(__dirname, 'welcome.md')
```

**Lifecycle**:
1. Atom calls `activate()` when the package is loaded.
2. The command `welcome:show-welcome-buffer` is registered so users can reopen it via the command palette.
3. If `welcome.showOnStartup` config is `true` (default), `show()` is called once and the config is flipped to `false` to prevent re-showing on subsequent launches.

---

## Development Workflow

### Prerequisites

- [Atom](https://atom.io) installed (version > 0.50.0)
- `apm` (Atom Package Manager) available on `PATH`

### Installing Dependencies

```sh
apm install
```

### Running / Testing in Atom

Since this package is bundled with Atom, development is typically done by:
1. Cloning the repo into `~/.atom/packages/welcome` (or symlinking).
2. Opening Atom and running `apm dev` or reloading the window (`ctrl-shift-F5`).
3. Triggering the command from the palette: `cmd-shift-P` → `Welcome: Show Welcome Buffer`.

### CI

CI runs on Travis CI using an `objective-c` build environment (macOS). The build script is pulled dynamically from `atom/apm` and executed via shell:

```yaml
language: objective-c
script: 'curl -s ... https://api.github.com/repos/atom/apm/contents/script/build-package | sh'
```

There is no local test runner defined in `package.json`. All testing is handled through the apm build pipeline.

---

## Conventions

- **Language**: All source code is written in **CoffeeScript**. Do not introduce JavaScript files into `lib/`.
- **No dependencies**: `package.json` has an empty `dependencies` object. Keep it that way — this package should remain dependency-free.
- **Config key**: The single user-facing setting is `welcome.showOnStartup` (Boolean). Any new settings should follow the `welcome.<camelCaseName>` naming convention.
- **Content edits**: Changes to the welcome message content go in `lib/welcome.md`, not in `welcome.coffee`.
- **Atom API**: This package targets an older Atom API (`atom.workspaceView`). Be aware this API is deprecated in newer versions of Atom; modern packages use `atom.workspace`.

---

## Contributing

See the [Atom contributing guide](https://atom.io/docs/latest/contributing) for project-wide standards.
