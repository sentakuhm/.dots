# User preferences

## Keep $HOME clean — install nothing new there

Never install tools, skills, plugins, binaries, or packages inside `$HOME`.
The only accepted exceptions are OpenCode's own app-managed XDG dirs
(`~/.config/opencode`, `~/.local/share/opencode`, `~/.cache/opencode`).

Install locations (all outside $HOME):

- **Tools / binaries / MCP servers**: one dir per tool under `/var/tmp/<tool-name>/`
  (existing examples: `/var/tmp/obscura`, `/var/tmp/markitdown` with its venv at `/var/tmp/markitdown/bin/`).
- **Skills**: `/var/tmp/opencode/skills/` — already wired via the `skills` array
  in `~/.config/opencode/opencode.json` (absolute paths are supported).
- **Plugins**: local plugin directories go in `/var/tmp/opencode/plugins/` and are
  referenced by absolute path in the `plugins` array of `opencode.json`.
  For npm-published plugins, install/copy the package into
  `/var/tmp/opencode/plugins/<name>/` and reference that path instead of
  letting npm put anything in `$HOME`. Never use plain `npm -g`
  (it installs to `~/.local/share/npm`); if a global npm install is truly
  needed, use `npm install -g --prefix /var/tmp/opencode/npm`.
- **Python venvs**: create them under `/var/tmp/<tool-name>/` (same as the
  markitdown example), never in `$HOME`.

Caveat: systemd-tmpfiles may purge `/var/tmp` entries after ~30 days without
access. If something disappears, reinstall it to the same location.