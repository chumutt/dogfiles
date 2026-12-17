# chunix desktop snapshot

This documents the live desktop captured into the `chunix` branch on 2026-12-16.
The live configuration is the source of truth for this reconciliation. Files
were copied into the checkout, not deployed out of it. No services were enabled,
restarted, or reloaded; no fan settings or monitor settings were applied.

## Machine scope

Keep this snapshot on `chunix`. The monitor output names/positions, NVIDIA
settings, absolute `/home/chu` paths, and Corsair fan controller are specific to
this machine. Do not blindly merge or deploy them to `main` or `dogleash`.
The repository's existing branch-based layout is retained.

## Captured desktop changes

- `.config/hypr/hyprland.lua`: current monitor fallback, Pyprland overview,
  clipboard-history wiring, and all other live settings retained verbatim.
- `.config/hypr/monitors.lua` and `monitors.conf`: current monitor configuration;
  the Lua configuration is used by the current compositor.
- `.config/hypr/hyprsunset.conf`: current scheduled color-temperature profiles.
- `.local/bin/hyprsysact`: prefer `hyprshutdown` for logout, keeping its fallback.
- `.config/shell/profile`: live PATH, Qt, SSH-agent socket, and tty1 Hyprland
  startup logic. `.zprofile` remains the repository's relative symlink to this
  file. The standalone `zprofile-hyprland.zsh` is retained as historical/reference
  configuration; the live profile already contains the startup logic, so do not
  additionally source it and create a second startup path.
- `.local/bin/pypr` and `.config/pypr/config.toml`: Python entry point and expose
  plugin configuration. The virtual environment itself is intentionally omitted.
- `.local/bin/navi-fan-curve.sh` and its user service: current hardware-specific
  fan controller, unchanged.
- `.config/systemd/user/ssh-agent.service`: service matching the socket exported
  by the shell profile.
- `.config/autostart/Nextcloud.desktop` and
  `org.keepassxc.KeePassXC.desktop`: existing live startup entries. These files
  alone do not prove every session runs XDG autostart; Hyprland also explicitly
  starts KeePassXC with a process guard.

## External dependencies and restore cautions

The captured Pyprland entry point uses this interpreter:

```
/home/chu/.local/share/pyprland-venv/bin/python
```

The installed Pyprland version observed during reconciliation was 3.4.6. A new
installation needs a compatible environment at that path; a candidate setup is:

```sh
python -m venv "$HOME/.local/share/pyprland-venv"
"$HOME/.local/share/pyprland-venv/bin/python" -m pip install 'pyprland==3.4.6'
```

Those environment-creation commands were NOT run during reconciliation, and a
fresh environment has not been tested. This is not a complete dependency lock.
The desktop also expects its existing Hyprland stack, fuzzel, cliphist,
wl-clipboard, hyprsunset, hyprshutdown, KeePassXC, Nextcloud, and Emacs setup.
This snapshot does not claim the installer provisions all of them.

The fan script uses `/usr/bin/liquidctl`, selects the Platinum cooler and
Commander controller, and changes hardware duty when executed. The installed
liquidctl package supplies `/usr/lib/udev/rules.d/71-liquidctl.rules`; device
permissions and matching hardware must be checked before using it elsewhere.
Do not run it as a syntax test or automatically enable it on another machine.
The preserved controller retries missing sensor readings but does not set a
failsafe duty on sensor loss; the last applied duty remains in place. This is
existing behavior, not a safety guarantee or a change made by this snapshot.

Observed user-service enablement:

- `navi-fan-curve`, `ssh-agent`, `awww-daemon`, `mako-focus-dismiss`: enabled.
- `mako`: disabled but active in the audited desktop, so disabled does not mean
  notifications are broken. Do not change startup policy just to match a guess.

Service files do not reproduce enablement by themselves. Generated enablement
symlinks, environments, sockets, caches, logs, credentials, wallpaper images,
and unrelated autostart entries were not imported in this bounded snapshot.
Review startup policy explicitly before any fresh deployment.

## Remaining acceptance checks

This reconciliation preserves current behavior; it does not enable animations,
change layouts, or implement older visual requests. A fresh-machine installation,
new login/logout cycle, notification click-through, and hands-on window/key
behavior remain separate tests. Publishing and fresh deployment are separate
operations.
