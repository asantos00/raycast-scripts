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
```

Oriel provides a local-only Docker dashboard at <http://127.0.0.1:4321>. Raycast starts it only when requested; it does not run at login. The dashboard can manage Colima, containers, Compose projects, images, volumes, networks, logs, and container shells.

## Commands

### System

- **Agent Mode** — keeps macOS awake, mutes audio, and turns off the displays so agents continue running.
- **Stop Agent Mode** — restores normal automatic sleep and unmutes audio.

### Docker

- **Open Docker Dashboard** — starts Oriel on demand and opens its local web UI.
- **Stop Docker Dashboard** — stops the on-demand Oriel process so it uses no resources when you are finished.
- **Open lazydocker** — opens the terminal dashboard in iTerm.
- **Docker Control** — opens or stops either dashboard and starts, stops, restarts, or inspects the Colima profile selected by the current Docker context. Set `COLIMA_PROFILE` to override it.

## Contributing

Keep commands small, self-contained, and safe to run repeatedly. Prefer a clear error with an installation command over silently installing dependencies from Raycast.
