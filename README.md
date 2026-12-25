# term-tools

## Migrate cmux and Herdr

From the repo root on each device, run

```sh
./installer/init_sys.sh --terminals-only
```

Running `./installer/init_sys.sh` without the flag also installs the other dotfiles.
Keep the checkout in place. The installer links these files and saves any previous
versions under a unique directory in `dotfiles_old/`. Rerunning it skips correct links.

| Repo file | Default destination | Settings |
| --- | --- | --- |
| `config/cmux/cmux.json` | `~/.config/cmux/cmux.json` | Dark appearance and external browser for terminal links |
| `config/ghostty/config` | `~/.config/ghostty/config` | Theme and fonts shared by cmux and standalone Ghostty |
| `config/herdr/config.toml` | `~/.config/herdr/config.toml` | Theme, shortcuts, sidebar and SSH preferences |

Ghostty and Herdr use `$XDG_CONFIG_HOME` when set. Sessions, logs and sockets stay local.
Edit the repo files and sync them with Git to carry changes across devices.

Install **Inconsolata-g for Powerline** and **Symbols Nerd Font Mono** separately
for the same terminal rendering. Herdr's `Ctrl+B` then `A` shortcut needs the
`juiwang.opencode-sidecar` plugin.

For running apps, use `cmux reload-config` and `herdr server reload-config`.
