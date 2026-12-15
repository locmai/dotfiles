# Herdr setup notes

These files are managed from Loc's dotfiles repo
(`modules/dotfiles/home/.config/`) and symlinked here by home-manager:

- `~/.config/herdr-app/keys.json`
- `~/.config/herdr-app/AGENTS.local.md` (this file)
- `~/.config/herdr/config.toml`

Edit the repo copy, not a replacement file here. Editing through the symlink
is fine: it writes to the repo checkout and changes apply live. If a symlink
gets replaced (for example by the `ctrl-alt-shift-escape` reset, which moves
`keys.json` aside), run `make switch` in the dotfiles repo to restore it.

Do not add `AGENTS.md`, `view.json`, `window.json` or other files Herdr writes
itself to the repo.

## Keys

Changes from the defaults in `keys.json`:

- `cmd-w` closes the focused pane (`pane.close`); `cmd-shift-w` closes the tab
  (`tab.close`). The defaults are the other way around.
- `cmd-h`, `cmd-j`, `cmd-k`, `cmd-l` move focus between panes, vim style.
  This takes `cmd-h` away from `app.hide`.
- `cmd-shift-t` opens a new tab running `claude`.
- `cmd-1` to `cmd-9` select agents by navigation order (`agent.select:N`)
  instead of tabs. Tabs are still reachable with `cmd-shift-[` / `cmd-shift-]`.
