# Raycast scripts

The shared home for small operator commands we want to keep, improve, and reuse.

## Install

1. Clone this repository.
2. In Raycast, open **Settings → Extensions → Script Commands**.
3. Add the cloned repository as a script directory.
4. Install the dependencies used by the commands you want:

```bash
brew install colima docker lazydocker
brew install ParadoxInfinite/oriel/oriel
oriel service install
```

Oriel runs a local-only Docker dashboard at <http://127.0.0.1:4321>. It starts on login and can manage Colima, containers, Compose projects, images, volumes, networks, logs, and container shells.

## Commands

### System

- **Agent Mode** — keeps macOS awake, mutes audio, and turns off the displays so agents continue running.
- **Stop Agent Mode** — restores normal automatic sleep and unmutes audio.

### Docker

- **Open Docker Dashboard** — opens the local Oriel web UI.
- **Open lazydocker** — opens the terminal dashboard in iTerm.
- **Docker Control** — opens either dashboard and starts, stops, restarts, or inspects the Colima profile selected by the current Docker context. Set `COLIMA_PROFILE` to override it.

## Contributing

Keep commands small, self-contained, and safe to run repeatedly. Prefer a clear error with an installation command over silently installing dependencies from Raycast.
