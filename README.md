# keek for the Omarchy bar

See your [keek](https://github.com/radimsem/keek) Agent Sessions from the Omarchy bar, and open the session list in one click or right-click to jump to the workspace.

<p align="center">
  <img src="docs/images/hero.png" width="584" alt="The Omarchy bar with the keek button in orange, reading Needs you, and below it the session list on its Open tab, beside History and the Super Shift K keys. Three sessions each show their Project, branch, elapsed time, state, Checks and a close button. The admin session, outlined in orange, needs you. Below them is a Go to workspace button.">
</p>

## What the button shows

The button shows whenever keek is installed. The widget looks for `keek` on the `PATH` once, when the shell starts, so a keek installed later shows from the next shell start.

| Button | What it means |
| --- | --- |
| <img src="docs/images/bar-none.png" width="420" alt="The keek button after workspace 6: a dimmed outlined cursor and no dots."> | **No sessions.** A dimmed cursor with no dots. Click to open the list on History. Right-click does nothing. |
| <img src="docs/images/bar-sessions.png" width="420" alt="The keek button after workspace 6: an outlined cursor and three coloured dots."> | **Sessions open.** One dot per session, in its cursor colour. A session that ended shows as a ring until you dismiss its card. Click to open the list on Open. Right-click to show the keek workspace. |
| <img src="docs/images/bar-on-keek.png" width="420" alt="The keek button highlighted like an active workspace, with a filled cursor."> | **On keek.** Highlighted like the active workspace. Right-click to go back to where you came from. |
| <img src="docs/images/bar-needs-you.png" width="420" alt="The keek button in orange, reading Needs you, with a white ring on the second dot."> | **A session needs you.** Orange while a Help Request waits. A white ring marks the waiting session. Click to open the list, or right-click to show that session. |

The images are drawn from the widget's design, on Omarchy's Cumulus theme. The widget takes its colours from your theme.

## The session list

The list has two tabs: "Open · n", with n the sessions on the keek workspace, and "History". Click the bar button to toggle the list: with a session open it opens on Open, and with none it opens on History, where Open reads "No sessions open." The list stays open until you click outside it, click the bar button again, open another bar widget or switch workspace.

Open lists each session: Project, branch, elapsed time, state, Checks and its Super+Ctrl+Alt key. Click a row to show that session on keek. Below the cards, a button reads "Go to workspace" (or "Back to workspace <n>" while on keek) to switch workspace and close the list.

Each card has a close button at its top right:

- On an ended card it dismisses the card at once, as dismissing it on keek does.
- On any other card it asks first, in place of the card. Stop session stops the Verifier, and keek files the session as Incomplete with its video so far. Its coding agent gets no Verdict. A session that is still opening has recorded nothing, so stopping it files nothing. Keep running puts the card back.

The widget runs `keek session stop` or `keek session dismiss` with the card's number and session id, so a card whose slot has meanwhile gone to another session changes nothing. When keek refuses, the card shows keek's reason until the list closes. When keek can't be run at all, the card says so.

While four sessions are running, a fifth `open_session` waits for a place. The list shows it under "Waiting for a place", below the sessions and with a dashed outline: its Project, its branch and how long it has waited. Waiting opens don't count in "Open · n". Its X, "Cancel <project>", cancels the wait at once and asks nothing. The widget runs `keek session cancel-wait <id>`, and the coding agent is told the developer cancelled it. When keek refuses, the card shows keek's reason until the list closes.

While you are in control of a session (a Takeover, running or paused), left-click still opens the list and the History tab works as usual, while right-click and the workspace button do nothing until you press Done, and the Open tab's rows dim. The close buttons still work, and so does cancelling a wait.

## History

The History tab lists the 10 newest sessions keek filed, from any day, grouped under Today, Yesterday or the date. Each row shows the Verdict, the Project, the branch and how long the session ran. A session whose Session Timeline keek can't read shows "Timeline unreadable", and one filed before keek kept that record shows its Verdict and the branch its Verdict Report names.

- **Play video** opens the Verification Video, or the Raw Recording when there is none, with `xdg-open`. A session with neither has no Play video button.
- **Open folder** opens the session's Evidence folder.
- **Show full history** runs `keek history`, which opens the full list on its own workspace, and closes the list. Esc there returns to where you were.

The widget runs `keek history --json --limit 10` the first time History shows after the list opens, not again when you switch tabs, and never polls. When keek fails, the tab shows "Couldn't list sessions:" and keek's reason. History needs a keek with the `keek history` command.

## Install

You need Omarchy 4 with the Quickshell bar, and [keek 0.3.0](https://github.com/radimsem/keek/releases/tag/v0.3.0) or later on the shell's `PATH`, whose daemon publishes the state this widget reads.

Follow the [keek install guide](https://github.com/radimsem/keek#install) to install keek and its dependencies: Omarchy system packages, Cua Driver 0.38.0 extracted directly from its SHA-256-verified [`trycua/cua` GitHub release archive](https://github.com/trycua/cua/releases/tag/cua-driver-rs-v0.38.0) with no remote installer script, and keek built from its signed release tag. Neither keek's install nor this widget edits shell rc files, coding agent configuration or Hyprland bindings automatically; registering the MCP server, installing the `keek-setup` skill and adding Hyprland shortcuts are all explicit, opt-in steps you run yourself.

Then add and enable the bar widget:

```sh
omarchy plugin add https://github.com/radimsem/omarchy-keek --enable
```

To update, then load the new code:

```sh
omarchy plugin update radimsem.keek
omarchy restart shell
```

To remove it:

```sh
omarchy plugin remove radimsem.keek
```

## Shortcuts

keek ships no keybinding. The list names a shortcut only when `hyprctl binds -j` lists it, so it never shows a key that does nothing:

- **Super+Shift+K** in the list's header, for a bind that switches to `name:keek`.
- **Super+Ctrl+Alt+1 to 4** on each row, for the binds that emit `keek-show <n>`. The widget matches the number row by keycode (10 to 13) or by the digit, with exactly Super, Ctrl and Alt held. Omarchy's Super+number binds don't count. keek's [`docs/viewer.md`](https://github.com/radimsem/keek/blob/main/docs/viewer.md) has the snippet. The keys show only while `keek` is the active workspace, the only place those binds act.

The widget reads your binds when the shell starts and each time Hyprland reloads its config. A bind written in Lua shows in `hyprctl binds -j` without its action, so for those the widget trusts the key and its modifiers.

## How it reads keek

keek's daemon writes `$XDG_RUNTIME_DIR/keek/bar.json` when a session opens, changes state, ends or is closed, and on each Action, Check mark and change of focus. The widget watches the file and redraws when it changes. It never polls.

- keek writes a temporary file and renames it over the old one, so the widget never reads half a file.
- An ended session keeps its entry until you dismiss its card, on keek or from the list. keek removes the file when no session is left.
- The file holds a schema `version`, one entry per session and the opens waiting for a place. This widget reads version 1, and shows no sessions when it finds no file, no sessions or a version it doesn't know. keek documents the fields in its `docs/viewer.md`, under Bar Widget.

To know where to go back to, the widget records each workspace that gains focus, on any monitor. It skips `keek`, `keek-rail` and special workspaces, so going back never lands on the rail. If it has recorded none, for example after the shell restarts on `keek`, going back lands on workspace 1.

## Development

The logic lives in `lib/Model.js` and runs under node:

```sh
node tests/js/model.test.js
```

Check the manifest before publishing:

```sh
omarchy plugin validate .
```

`CHECKLIST.md` lists the checks to run by hand on a live desktop.

To re-shoot the hero, close every keek session, back up `~/.config/omarchy/plugins/radimsem.keek` outside the plugins folder, copy this checkout over it and run `omarchy restart shell`. Then run:

```sh
docs/images/capture.sh -d 5 docs/images/hero.png
```

The script puts the sessions from `docs/images/demo/bar.json` in the bar state, shows the `keek` workspace, waits for you to click the button, captures the region and restores your workspace. It refuses to run while `$XDG_RUNTIME_DIR/keek/bar.json` exists. Leave off `-d` to wait for Enter instead. The default region fits the bar as it is today; pass `-g` when the bar or monitor differs, and restore the backup afterwards.

## License

MIT
