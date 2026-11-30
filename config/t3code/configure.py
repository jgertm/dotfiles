"""Merge Home Manager preferences without replacing T3's private app state."""

import hashlib
import json
import os
from pathlib import Path
import sys
import tempfile


def with_preferences(existing, preferences):
    result = existing.copy()
    for key, value in preferences.items():
        result[key] = (
            with_preferences(existing.get(key, {}), value)
            if isinstance(value, dict) else value
        )
    return result


def merge(path, preferences, project_script=None):
    existing = json.loads(path.read_text()) if path.exists() else {}
    # T3 also accepts the legacy client-settings envelope.
    target = existing.get("settings", existing)
    if not isinstance(target, dict):
        raise ValueError(f"Expected an object in {path}")
    updated = with_preferences(target, preferences)
    if project_script is not None:
        scripts = list(target.get("defaultProjectScripts", []))
        for index, script in enumerate(scripts):
            if script["id"] == project_script["id"]:
                scripts[index] = {**script, **project_script}
                break
        else:
            scripts.append(project_script)
        updated["defaultProjectScripts"] = scripts
    if target == updated:
        return
    target.update(updated)
    fd, temporary = tempfile.mkstemp(dir=path.parent, prefix=path.name + ".")
    try:
        with os.fdopen(fd, "w") as output:
            json.dump(existing, output, indent=2)
            output.write("\n")
        os.replace(temporary, path)
    finally:
        Path(temporary).unlink(missing_ok=True)


state = Path(sys.argv[1])
state.mkdir(parents=True, exist_ok=True)
# Provider instances apply wherever T3 runs; desktop appearance only on macOS.
merge(state / "settings.json", {
    "providerInstances": json.loads(Path(sys.argv[2]).read_text()),
})
if len(sys.argv) < 4:
    sys.exit(0)
# Keep the backend on loopback; Tailscale Serve proxies tailnet HTTPS to it.
merge(state / "desktop-settings.json", {"tailscaleServeEnabled": True})
font = sys.argv[3]
merge(state / "client-settings.json", {
    "fontFamilyCode": font,
    "fontFamilyTerminal": font,
    "fontFamilyComposer": font,
    "fontFamilySans": font,
    "threadDetailsItems": {"context": True},
})
theme = state / "themes/dotfiles-tokyo-night.json"
theme.parent.mkdir(parents=True, exist_ok=True)
# T3 deliberately rejects symlinked themes, including Home Manager store links.
merge(theme, json.loads(Path(sys.argv[4]).read_text()))
# A stable revision reapplies the theme only when the managed palette changes.
revision = hashlib.sha256(theme.read_bytes()).hexdigest()
merge(state / "settings.json", {
    "defaultTheme": "dotfiles-tokyo-night",
    "defaultThemeSetAt": revision,
    "defaultAppearance": "dark",
    "defaultAppearanceSetAt": revision,
}, project_script={
    "id": "open-in-emacs",
    "name": "Open in Emacs",
    "command": (
        '"$HOME/.nix-profile/bin/emacsclient" --reuse-frame --no-wait --eval '
        "'(progn (magit-status (pop server-eval-args-left)) "
        "(select-frame-set-input-focus (selected-frame)) nil)' "
        '"$PWD"'
    ),
    "icon": "play",
    "runOnWorktreeCreate": False,
    "runOnSettle": False,
})
