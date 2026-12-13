# Native first run: hands-on checklist for Larry

*SnarfProdd (PM) working note, 2026-10-11. Use it once the `zig build native` milestone (ADR-0006, runnable `snarf`) lands. It takes about 15–20 minutes.*

*Setup assumed: your Mac, a Magic Trackpad with **three-finger drag on**, plan9port installed and `$PLAN9` set.*

*The steps are grounded in the repo at `b92d825`:*
- *`src/main_native.zig`*
- *`src/host/devdraw/Conn.zig`*
- *`src/core/exec/builtins.zig`*
- *`agents/HANDOFF.md`*
- *`agents/reports/phase15-native-spike.md` and `agents/reports/phase17-put-get-dump-load.md`*
- *[ADR-0006](../../../docs/spec/adr/0006-devdraw-fetch-dependency.md)*

*How to read it: **⚠ expected to fail today** means the repo doesn't support it on native yet. Please still try it and note what happens. A clean, honest error counts as a pass.*

**Input profile: P2 from the [input mapping guide](../input/input-mapping-guide.md).**

| Button | How |
|---|---|
| B1 | click or sweep |
| B2 | **Option**-click or sweep |
| B3 | **2-finger click**, or Command-click or sweep |

**Chords: hold the click (B1 sweep), then press a modifier.**

| Chord | How |
|---|---|
| Cut | B1 sweep held, then **Option** |
| Paste | B1 sweep held, then **Command** |
| Snarf | B1 sweep held, then **Option** then **Command** |
| 2-1 | Option-click held on the command, then **Control** |

## Why some steps can't work yet
Native snarf's namespace today is only `/dev`, `/dev/draw` and `/mnt/snarf-self` (`src/main_native.zig` header). The **native file server is not built** (roadmap M1, NEXT-PHASES Tier 2 #4). So these show `NotMounted` on native:
- opening real files;
- `Put`, `Get` and `Putall`;
- `Dump` and `Load` (phase 17: `$home` = `$HOME`, "unmounted until Tier 2").

The system clipboard isn't wired either: the `Trdsnarf`/`Twrsnarf` messages are encoded in `wsys.zig` but not connected to `/dev/snarf`. **Test editing in scratch windows (`New`).**

## Checklist

| # | Step | Expected result | ✓ / notes |
|---|---|---|---|
| **Build and start** | | | |
| 1 | From a fresh clone: `zig build native`. Note the wall time and whether it fetched anything | `zig-out/bin/snarf` plus a bundled `zig-out/bin/devdraw`. The first run fetches the pinned `larryr/plan9port@337c6ac` (ADR-0006). If there's no bundled devdraw, the milestone hasn't fully landed | [x] `make install` → `~/.local/bin` (2026-12-13) |
| 2 | Run `zig-out/bin/snarf` (or `zig build run-native`) **with `$PLAN9` still set**. Read the startup log | A log line names the devdraw it used, and it is the **bundled** one, chosen over `$PLAN9`. ADR-0006's order is `$DEVDRAW` → bundled (next to `snarf`) → `$PLAN9` → `$PATH`, and it requires the line. | [x] `snarf --version` → `v0.M0-dev.2` |
| 3 | Run it again from a different directory (`cd /tmp && ~/…/zig-out/bin/snarf`) | Still the bundled devdraw: it is resolved relative to the executable, not the cwd | [x] `--version` from `/tmp` and `~` |
| 4 | Look at the window | Title `snarf`. Root tag `Newcol Kill Putall Dump Exit Help`. Two columns; the right one shows the shell's current directory (acme's `wdir`). `snarf /` opens `/`. | [x] cwd start, #98 |
| **Files** | | | |
| 5 | B3 (2-finger click) on a path to a real file, e.g. type `/Users/larry/.profile` in a tag and look at it | The file opens | [x] 2026-12-13 |
| 6 | `Put` / `Get` / `Putall` on a window | The file on disk changes and `Get` brings it back | [x] Put and Putall write (2026-12-13) |
| 7 | `Dump`, `Exit`, relaunch, type `Load` and execute it | The windows come back. `Load` is not in the tag until you type it (acme's tag is the same). Frame size and column/window sizes are not restored | [x] windows return; sizes do not |
| **Directory windows** | | | |
| 8 | From the current directory, open `/`, then `dev/`, then `/mnt`, then `host/` and `snarf-self/` | `/` is the Mac root, so `dev/` is the Mac `/dev`. `/mnt` lists `host/` and `snarf-self/`. `host/` is the Mac root again. `snarf-self/` should list the editor's own windows | [x] `/`, `dev/`, `mnt/`, `host/` open. `snarf-self/` did nothing (#100) |
| **Editing (in a `New` window)** | | | |
| 9 | B2 (Option-click) on `New` in a column tag. Type a few lines | A scratch window appears, the pointer warps into it, and typing goes where the pointer is (point-to-type) | [x] new pane, typing lands there (2026-12-13) |
| 10 | B1 double-click on a word, then on a line end, then inside `( … )` | Selects the word, then the line, then the bracketed text. The bracket click is just after `(` or just before `)`, not outside the pair | [x] word, line, and a double-click on `()` `{}` `[]` `<>` selects the words inside. A snarfed line Pastes elsewhere |
| **Execute and look** | | | |
| 11 | Type `Look foo` in the tag and Option-click it | Selecting `Look foo` and executing it searches for `foo`. A click on the word `Look` alone searches for the body's selection, not the word typed after it (acme) | [x] selecting `Look foo` works. A click on `Look` uses the body selection: select a word, execute `Look`, and the next copy is highlighted |
| 12 | 2-finger click (B3) on a word that appears again lower down | The next match is selected **and the pointer warps to it** (`look.c:219`). Repeat to step through matches | [x] 2026-12-13 |
| 13 | Command-click (B3) on the same word | Same as step 12 (the alternative B3) | [x] this is the only B3 he has: no 3-button mouse. Option is B2, Command is B3 |
| **Chords** | | | |
| 14 | Sweep text with a held click, then press **Option** | **Cut** | [x] 2026-12-13 |
| 15 | Sweep, keep holding, press **Command** | **Paste** replaces the selection with the snarf buffer | [x] 2026-12-13 |
| 16 | Sweep, hold, **Option then Command** | **Snarf** (copy). The text stays and the window stays clean | [x] fail (#102): Option cuts; Command does not restore the text |
| 17 | B1-select a word `foo`. Release. Option-click and **hold** on `Look`, then press **Control** | **2-1**: runs `Look foo` | [x] fail (#102): Control sweeps the word and Look does not run. A later Option-click on Look looked idle only because the selected word occurred once |
| 18 | 3-finger tap on a word | Unreliable for you with three-finger drag on (an earlier report). Note whether it ever registers as B2. It is not required | [ ] |
| **Edit, undo, warp-back** | | | |
| 19 | Execute `Edit ,s/a/A/g`, then `Edit ,x/A/ c/a/` | Substitutions apply (phase 10 Edit language) | [ ] |
| 20 | `Undo` several times, then `Redo` | Undo walks back through the edits, Redo replays them. Typing runs group into one undo step ⚠ **Known bug #57** in v0.M0-dev.1: the text may not repaint until you resize. Note whether you see it | [ ] |
| 21 | `Del` a window that just popped up (e.g. `+Errors`) | The pointer returns to where it was before the pop-up (ported in #43, exact ACME: any `Del` clears the single saved slot). SnarfDev2 passed this on Linux with v0.M0-dev.1 | [ ] |
| **Clipboard and keys** | | | |
| 22 | Snarf in snarf, then Cmd-V in TextEdit. Then copy in TextEdit and Paste in snarf | ⚠ **Expected to fail today**: the snarf buffer is internal to snarf (native `/dev/snarf` isn't wired, roadmap M1) | [ ] |
| 23 | Try Cmd-X / Cmd-C / Cmd-V / Cmd-Z inside snarf | Unknown: devdraw sends them as Command-key characters, and it isn't verified whether snarf maps them. Just note what happens | [ ] |
| **Display** | | | |
| 24 | Look closely at the text on your Retina display, next to plan9port acme | **Observation only.** Retina is deferred until native is merged and running. Is it crisp or soft? | [ ] |
| 25 | Resize the window and toggle full screen (Cmd-F, or pinch) | The layout reflows. Pinch toggles full screen (devdraw) | [ ] |
| **Wrap-up** | | | |
| 26 | Anything that felt wrong or slow, or crashed (please paste stderr) | — | [ ] |

## Your top 3 blockers to daily use
1.
2.
3.

*These drive the M3 order (next sync, agenda item a).*

## Free notes

## Revision log
- 2026-10-31: Step 21 now expected to pass (#43 merged). Step 20 flags known bug #57. You can run this from the [v0.M0-dev.1 pre-release](https://github.com/larryr/snarf/releases/tag/v0.M0-dev.1) instead of building (first launch: `xattr -d com.apple.quarantine snarf-native devdraw`).
- 2026-11-02: Binary renamed `snarf-native` to `snarf` (Larry; fix lands on the integration branch, next release picks it up). The v0.M0-dev.1 and v0.M0-dev.2 tarballs still ship `snarf-native`, so with those use `xattr -d com.apple.quarantine snarf-native devdraw`; from the next release on, use `xattr -d com.apple.quarantine snarf devdraw`.
- 2026-12-13: Larry ran steps 1–5 on the Mac (`make install`, version from three directories, title `snarf`, two columns, B3 opens a file). No file arguments now open the shell's current directory (#98, `9071882`); he marked that working. `snarf /` still opens `/`.
- 2026-12-13: Steps 6 and 7 pass. Put and Putall write the file. Dump, Exit, and Load restore the windows; `Load` is typed into the tag, as in acme. The frame size and the column and window sizes are not restored (#99). Step 8: `/dev` is the Mac `/dev`, `/mnt` lists `host/` and `snarf-self/`, `host/` is the Mac root, and clicking `snarf-self/` did nothing (#100, including whether the mount should be `/mnt/snarf`).
- 2026-12-13: Step 9 passes (button 2 on `New`, typing lands in the new pane). Step 11: selecting `Look foo` and executing it works. A button-2 click on the word `Look` alone, with the cursor in the body, does not search for `foo`. That matches acme: the click's argument is the body's selection. The words after `Look` count only when they are part of the executed selection. Selecting a word in the body and executing `Look` highlights the next copy.
- 2026-12-13: Step 10, word and line double-click pass. Snarf of the highlighted line, then Paste at another cursor, copies it. A double-click just outside `(` `)` did nothing; the Acme click is on the bracket. Double-clicking `()` `{}` `[]` `<>` selects the words inside.
- 2026-12-13: Step 12 passes. Button 3 on a word selects the next match and warps the pointer there. He has no 3-button mouse: Option-click is button 2 and Command-click is button 3, so step 13 is the same gesture and passes.
- 2026-12-13: Steps 14 and 15 pass (held click, then Option is Cut; held click, then Command is Paste). Step 16 fails (#102): Option cuts, and Command does not put the text back; the highlight covers the rest of the text. Step 17 fails too (#102): holding Option on Look and pressing Control selects the word and does not run Look. Select-then-Option-click-Look works. A follow-up Look that seemed to do nothing was a word with no second copy in the window.
