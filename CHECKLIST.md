# Manual checklist

Quickshell gives a test no way to read a widget's state, so a person runs these checks on a live desktop and compares each one with the bar widget canvas (https://claude.ai/artifact/N8B6hNpFGfJBN6V8F4MehZ).

## Before you start

- The widget is installed and enabled. Nothing in this checklist installs it, since only you edit `shell.json`.
- keek's daemon is running. Start it from Hyprland.
- To see the shortcuts in the list, add the Super+Ctrl+Alt+1 to 4 binds from keek's `docs/viewer.md`, add your own Super+Shift+K bind that switches to `name:keek` (keek documents none), and reload Hyprland.
- Note your active workspace, focus and open windows, so you can leave them as they were.

## Checks

- [ ] **No sessions: dimmed glyph that opens History.** With no session on the keek workspace (`$XDG_RUNTIME_DIR/keek/bar.json` is absent), the button shows a dimmed outlined cursor with no dots and no pill. Hovering it opens nothing. A left-click opens the list on the History tab; a second left-click closes it. Right-click does nothing.
- [ ] **No keek: hidden.** With no `keek` on the shell's `PATH`, run `omarchy restart shell`. There is no keek button and no gap where it would be.
- [ ] **Tabs.** Open two sessions and left-click the button. The list opens on "Open · 2" with the session cards. Click "History": the tab turns highlighted and lists past sessions. Close and reopen the list: it opens on Open again.
- [ ] **Open · 0.** With no session open, click the button, then click "Open · 0". It reads "No sessions open."
- [ ] **History list.** On History, up to 10 sessions show, newest first, under "Today", "Yesterday" or a date. Each row has the Verdict glyph and word in its colour, the Project, the branch and "ran m:ss". `keek history --json --limit 10` runs once each time the list opens on History or you first switch to it, and not again when you switch tabs while the list stays open.
- [ ] **History: Play video.** Click a row's play button. The session's Verification Video opens in your video player. On a session with only a Raw Recording, the Raw Recording opens. A session with neither shows no play button.
- [ ] **History: Open folder.** Click a row's folder button. The session's Evidence folder opens in your file manager.
- [ ] **History: Show full history and Esc back.** From workspace 2, click "Show full history". The list closes and the bar switches to the History Workspace, `keek-history`. Press Esc: the bar returns to workspace 2.
- [ ] **History: no keek history.** With a keek that has no `history` command, open History. It reads "Couldn't list sessions:" and keek's reason.
- [ ] **Two sessions: two dots.** Open two sessions. The button shows the outline glyph and two dots, each in its session's cursor colour, on the occupied-pill background.
- [ ] **On keek: highlighted.** Right-click the button from workspace 2. The bar switches to `keek`, and the button shows the active-pill background and the filled glyph.
- [ ] **On keek: back.** Right-click the button again. The bar returns to workspace 2, not to `keek-rail`. Repeat after Super+Ctrl+Alt+2 swaps a session in from the rail: the right-click still returns to workspace 2. With two monitors, focus a workspace on the other monitor by moving the pointer or with a monitor bind, then switch to `keek`: the right-click returns to that workspace.
- [ ] **On keek with no recorded workspace.** Switch to `keek`, run `omarchy restart shell` there, and right-click the button. The bar goes to workspace 1.
- [ ] **Help Request: orange.** Have a Verifier call `request_help`. The button turns orange (`#fba35e`) with dark text and "Needs you", and the waiting session's dot gets a white ring. The widget does not switch workspace on its own.
- [ ] **Help Request: a right-click shows that session.** From another workspace, right-click the orange button. The bar switches to `keek` and the waiting session moves to the focus slot.
- [ ] **Help Request on keek: a right-click shows that session.** On `keek`, with another session in the focus slot, right-click the orange button. The bar stays on `keek` and the waiting session moves to the focus slot; it does not go back to the previous workspace.
- [ ] **Takeover: History still works.** During a Takeover, left-click the button and click "History". The list loads, and Play video and Open folder work.
- [ ] **Takeover: Open tab and right-click inert.** Press Take control. The button shows the active-pill background and filled glyph. Right-click does nothing. Left-click opens the list: the rows and workspace button are dimmed and clicks on them do nothing, and the list reads "Sessions unlock when you press Done." Step away and check the same while the Takeover is paused. Press Done: right-click, rows and the workspace button work again.
- [ ] **Ended session: ring.** Let a session end. Its dot turns into a ring in its colour, and its row shows the Verdict with no clock.
- [ ] **Popover list.** Left-click the button. A list opens under it on the Open tab, with one row per session: glyph in the cursor colour, Project, branch, elapsed time, state line, "N of M" with one tick per Check, "in focus" on the focus-slot session, and the `Super` `Ctrl` `Alt` `n` keycaps when that bind exists and you are on `keek`. Super+Shift+K shows right of the tabs only when that bind exists. Below the rows sits "Go to workspace" (or "Back to workspace <n>" on `keek`).
- [ ] **Workspace button.** From workspace 2, open the list and click "Go to workspace": the bar switches to `keek` and the list closes. On `keek`, open the list and click "Back to workspace 2": the bar returns to workspace 2 and the list closes.
- [ ] **Super Ctrl Alt keys only on keek.** Open the list on `keek`: each row shows `Super` `Ctrl` `Alt` and its number. Open it from workspace 2: no row shows them, while Super+Shift+K stays right of the tabs. The elapsed time counts up while the list is open.
- [ ] **Popover list: a row click.** From another workspace, click a row. The bar switches to `keek` and that session moves to the focus slot. The list closes.
- [ ] **Popover list: sticky dismiss.** Move the pointer off the button and card without clicking: the list stays open. Click outside it, click the bar button again, open another bar widget in one click, or switch workspace: the list closes.
- [ ] **Popover list: Esc.** With the list open, press `Esc` and note whether `PopupCard` closes under `HyprlandFocusGrab`.
- [ ] **Shortcuts follow the binds.** On `keek`, remove the Super+Ctrl+Alt+3 bind and reload Hyprland. Its keys disappear from row 3 without a shell restart.
- [ ] **Toast icon.** Raise a Help Request. The notification shows the keek logo in its icon slot, not a letter or the default glyph.
- [ ] **Close button: placement.** Left-click the button. Each card has an X at its top right, centred on the card's first row, with the elapsed time to its left. Hover the X: a faint square appears behind it.
- [ ] **Close button: dismiss.** Let a session end, then click the X on its card. The card disappears at once with no question, and its dot leaves the button.
- [ ] **Close button: stop asks first.** Click the X on a running card. The card turns into "Stop <project>?" with "The Verifier stops now and keek files the session as Incomplete, with its video so far. Its coding agent gets no Verdict.", and the buttons Keep running and Stop session. Its border is the popup's border colour.
- [ ] **Close button: Keep running.** Click Keep running. The card comes back as it was and the session keeps running.
- [ ] **Close button: Stop session.** Ask again and click Stop session. The session ends as Incomplete: its card shows the ended state and its Verdict Report says the developer stopped it from the bar.
- [ ] **Close button: opening.** Open a session and click its X while it is still opening. The confirm reads "Stop <project>?" and "It hasn't started recording, so nothing is filed." Stop it: no Verdict Report is filed.
- [ ] **Close button: failure.** Close the list, close session 2 on keek and open another so slot 2 changes hands, then in a terminal run `keek session stop 2 --id <the old id>`: it prints "Session 2 is now <project>, not the one you meant. Nothing was stopped." In the list, the same line shows in a card when keek refuses its verb, and stays until the list closes.
- [ ] **Close button: keek missing.** Start the shell with a `PATH` that lacks keek and click an X. The card reads "keek could not be run, so nothing changed. Check that keek is on the shell's PATH."
- [ ] **Close button: Takeover.** During a Takeover the rows are dimmed and inert, but the X still stops or dismisses its card.
- [ ] **Waiting: tab count.** Have four sessions running, then open a fifth. The Open tab reads "Open · 4"; the waiting open doesn't count.
- [ ] **Waiting: card.** Under the sessions, the list shows "Waiting for a place" and a card with a dashed outline and no fill. It has an outlined cursor glyph, the Project, the branch and an elapsed time that counts up. Beneath them it reads "Opens in the first place that frees up. Its agent is told it is waiting."
- [ ] **Waiting: cancel.** Click the X on the waiting card. The card disappears at once with no question, and the coding agent's `open_session` returns "The developer cancelled this verification from the keek bar. Don't open it again; report that the change was not verified."
- [ ] **Waiting: opens.** Open a fifth session again, let a running session end and dismiss its card. The waiting card leaves the list and the new session takes the first place that freed up.
- [ ] **Waiting: Takeover.** During a Takeover the waiting card is not dimmed, and its X still cancels the wait.
- [ ] **Accessibility.** With a screen reader or an accessibility inspector, the button reads "keek, no sessions open. Click to show history." with no session, "keek, 2 sessions. Click to show sessions. Right-click to go to their workspace." off keek, "keek, 2 sessions. Click to show sessions. Right-click to go back to the previous workspace." on keek, "keek, 2 sessions, one needs you. Click to show sessions. Right-click to show it." during a Help Request, and "keek, 2 sessions. Click to show sessions. You are in control until you press Done." during a Takeover. Each card's close button reads "Stop <project>", or "Dismiss <project>" on an ended card, and the confirm's buttons read "Keep running" and "Stop session". A waiting card's X reads "Cancel <project>". The tabs read as tabs named "Open · 2" and "History", and a history row's buttons read "Play the video of <project>" and "Open the Evidence folder of <project>".
- [ ] **Shell start before keek.** Log in fresh, so `$XDG_RUNTIME_DIR/keek` doesn't exist yet, and open a session before anything else starts keek. The button gains the session's dot without a shell restart.

## After

- Close the sessions. The button dims.
- Return to the workspace, focus and windows you noted.
