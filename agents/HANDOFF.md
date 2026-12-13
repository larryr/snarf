# Session handoff — shared memory between agent sessions

Protocol: see `CLAUDE.md` §"Session handoff protocol". Read top-to-bottom; newest session
entry first. Any session may edit; commit to `main` with prefix `handoff:` (standing
authorization for this file only). Prune freely — git keeps history; per-phase detail lives
in `agents/reports/phase*.md` (results, frozen-golden hashes) and `agents/contracts/` (binding
as-built rulings — read the contract before touching an area).

**Pruned 2026-10-11** (was 419 lines, well over the ~300-line target): collapsed phase-by-
phase narrative into the one-line table below (full detail is in the reports/contracts, which
is the actual archive — this file is working memory, not one); dropped the "Session log"
section entirely (redundant with `git log` and the reports); removed resolved/superseded
items (the 2026-10-10 roadmap-reconciliation question, the 2026-09-14 draft/backlog notes
that predate `NEXT-PHASES.md`, the then-"committed" native-host spike, now phase 15); fixed
one fact that had gone stale and wrong (PR creation — see below).

## ⚠ In-flight claims (check before touching these areas)

- **Open PRs:** #103 (`grok/chord-undo-view`: a Snarf-chord undo
  repaints the frame; #102 step 16). Step 17 is still the Mac devdraw
  mapping: Control while Option is held is a plain button 1, so the
  2-1 Look chord cannot be formed. #101 (`grok/monadnock-default`:
  monadnock is the default scheme, ADR-0009) is open and not merged;
  the installed binary stays sunapee until that lands and `make install`.
  Walkthrough issues filed 2026-12-13: #99 Dump does not store the Mac
  window size, #100 a click on `/mnt/snarf-self` does nothing (rename
  to `/mnt/snarf` is deferred), #102 the two chords. Checklist steps
  1–15 pass; 16–17 fail on #102; 18–26 not walked. #98 merged 2026-12-13 as `9071882` (no file arguments
  open the shell's current directory). Larry marked that working on the
  #10 checklist, along with steps 1–5. #97 merged 2026-12-13 as `19606ca` (source is MIT,
  copyright Larry Rau; an unmodified copy may be called Snarf; #59 closed).
  #96 merged 2026-12-13 as
  `a7ace83` (`snarf -b` types
  into the window last clicked; Help lists every startup flag). #95 merged
  2026-12-13 as `1f528b4` (release tarball
  ships `packaging/README.md`; the missing-devdraw hint no longer says
  `zig build native`). #59 stays open for a LICENSE. Larry (2026-12-13): Mac native
  works, and Snarf/Paste use the Mac clipboard (#12 closed). #10 stays
  open until the written checklist and top blockers exist. #74 merged
  2026-12-12 as `3e5d5e8` (M0/M1 batch:
  clipboard, Sort/Kill/Exit/Zerox, `snarf FILE...`, exclusive host paths,
  `--help`/`--version`, input held during a load). It conflicted with later
  `main`; the merge kept tag wrap, `coldragwin`, Markdown, and Help.
  #94 merged 2026-12-07 as
  `e7c6c10` (window-tag box is `coldragwin`: move between columns, reorder,
  resize against the window above; clicks grow / pack / take the column).
  Window tags wrap (`a56a998` on `main`): `tagexpand` is on,
  Down/wheel opens every line, Up collapses to one, and the tag lays out
  from the first rune.
  #92 merged 2026-11-29 as `89e312c`
  (read-only Markdown preview, ADR-0008). Larry's native check: italics, bold,
  lists, and headers render; `Markdown -web` draws a GFM table when the header
  is its own block. In-editor tables stay the `«table»` marker; follow-up is
  #93. GitHub refused a self-approval on #92 (author is larryr); Larry asked
  for the merge directly. #91 merged 2026-11-22 as `c95a1a1`
  (core writes `/dev/cursor`; a column-tag drag shows acme's `boxcursor` while
  the button is held; the browser still has no such file). #90 merged
  2026-11-22 as `cf88282`
  (column-tag drag is acme `rowdragcol`: resize against the left neighbor, or
  reorder when the release is outside the column; window-tag drag landed in #94;
  a pair too narrow for two columns refuses the resize). #89 merged 2026-11-21
  as `b0a39da`
  (Help / `+Help`, root tag ends with `Help`, `snarf -h`/`--help`; GitHub
  refused a self-approval on #89 because the PR author is larryr, and Larry
  asked for that merge directly). #88 is closed. #63, #72, and #73 merged 2026-11-01.
- **Review wave 2 (2026-11-01), merged at Larry's instruction:** #64 (warp into new/focused
  windows + #53 clearmouse port), #69 (Redo-after-resize guards), #65 (origin binds
  exclusively, #47), #68 (shutdown teardown + recovery file, #58), #71 (recovery tests).
  Merge-order trap caught by the integration lane: #64 changed `Column.resize` to take an
  `*Editor` and #69's test still used the old signature — each green alone, red together
  (fixed on #69's branch before merging). For SnarfDev1/2: `snarfdev2/redo-resize-test`,
  `snarfdev1/origin-port-exclusive`, `snarfdev2/recovery-tests` each got a main-merge
  commit from fable; `snarfdev2/recovery-tests` was retargeted from #68's branch to main.
  Merged branches are NOT yet deleted on origin (not requested).
- **Issue triage #56 (fable, 2026-10-31)**: per-issue notes on ALL open issues — closables
  (#54/#25/#19/#10), #12+#31 as the next phase, #45 implementation notes, #47 priority
  bump (CI flake multiplier), #20's ADR-0006 constraint. Read it before picking up any
  open issue. (Per-issue comments now exist on each; the PAT was fixed 2026-10-31 — see the
  credential note below.)
- **GitHub credential (fixed 2026-10-31):** the fine-grained `agent_tokens` PAT now has
  Issues + Contents read/write, so `gh issue comment/close`, Releases and `gh pr merge` all
  work (verified: issue comment, draft-release create/delete, and #64/#65/#68/#69/#71
  merges). Merging is still Larry's call per `agents/REVIEW-PROCESS.md` unless he says
  otherwise in the moment. Exposed-in-chat tokens: the classic `agent2` token should be
  revoked (Larry's to do); force-pushes are blocked by the Claude Code classifier, so
  fix stacked/conflicted PR branches with a merge commit, never a rebase.
- **Review-wave outcome (2026-10-31):** #43 (#9 restoremouse, exact-ACME per Larry's
  2026-10-31 ruling), #44+#49 (CI live on push/PR, hardened), #46+#50 (WF/RM test
  tightening), #48 (PR review process — `agents/REVIEW-PROCESS.md` now governs; first
  exercise produced issues #52/#53/#54). NOTE for SnarfDev2: `warp-focus-tests` was
  flattened and `restoremouse-acme-single-slot` got a merge-resolution commit from the
  fable session before merging — pull fresh, local branches diverged; merged remotes
  deleted. `snarfdev2/ci-neg-*` branches left untouched (CI negative-run proofs).
  Open follow-ups: #45 (SnarfDev1 claimed, now unblocked), #51 (slot-stack discussion),
  #52 partially done (Q3 line fixed in 2d0701c; SnarfProdd's own record still owed),
  #53 clearmouse debt, #54 closable (#49 shipped it), #47 (origin SO_REUSEPORT), #31, #28.

- **#8 CI on push, PR #44 open** (`snarfdev1/ci-workflow`, SnarfDev1): owns `.github/workflows/ci.yml` (+ a race fix in the `Conn.zig` dead-peer test that CI exposed on Linux: EPIPE `WriteFailed` vs `Closed`). Core job (fmt/test/wasm/Node-22 smoke) required on ubuntu+macOS; native job macOS required, Linux continue-on-error. Broken-WASM proof run: https://github.com/larryr/snarf/actions/runs/40530236584. PR run green. Until #44 merges, no other PR (e.g. #43) gets CI — `pull_request` runs use the workflow from the PR branch. Workflow pushes need the `gh` token's `workflow` scope (granted 2026-10-27).
- **#9 return-after-Del warp, PR #43 open** (`snarfdev1/restoremouse`, SnarfDev1): new `src/core/restoremouse.zig`; `place.mintWindow` and `cmd_window.makeWindow` now take `ed: ?*Editor` (savemouse seam); `Column.close` restores; `Editor` gains `prevmouse`/`mousew`. RM-01..07 flipped to landed; 812/821 pass, 9 skip. Awaiting Larry merge + native manual check (RM-10).
- **Phase 20 MERGED (PR #41, 2026-10-26)**: native file save — host fs mounted at `/`
  (acme-like) + `/mnt/host` alias; atomic Put in `src/hostfs/` (PM Q5; dirlock
  rename-failure saves in place, Q5-e); Dump/Load work; 819 tests 0 fail. Correction
  recorded: synthetic mount points ARE listed in `/` (R-9P-16, pinned by NFS-01b) — the
  contract's contrary claim was wrong. **PR #42 MERGED (2026-10-26)**: `make install` names the
  installed binary `snarf` (build artifact stays `snarf-native`); startup/error log
  prefix is now `snarf:`. **Manually validated by Larry 2026-10-26**
  (navigate tree, New→tag-path→Put creates on disk, B3 opens, edit/Put/Get) — issue #11
  ready to close (closed since). Two UX facts worth re-telling users: macOS's
  option-click-into-another-app hides the previous app (first B2 chord needs snarf focused
  first), and window placement is acme's makenewwindow heuristic (activecol/seltext pick
  the column, util.c:449-495, `place.zig`) — B3 clicks don't steer it, typing/B1 do.
- **Phase 19 MERGED (PR #38, `7dc412d`, 2026-10-26)**: ADR-0007 + implementation in one
  squash (#37 closed as superseded — its ADR commits rode inside #38). Four NH-mountain
  schemes in `src/core/Palette.zig` — `sunapee` default, `whiteface`, `monadnock` (dark),
  `acme` (byte-exact original); native startup flag `-colors=name`; browser keeps the
  default only (ADR-0005 freeze). Goldens 8/9/10/12B/13B re-frozen on sunapee with pixel
  spot-checks. Visual + real headless renders:
  https://claude.ai/artifact/EMLYDChSLzr9p6J5MGhr9S
- **Still pending from phase 19**: Larry's native eyeball check (`zig build run-native`, also
  `-colors=monadnock`; his installed `~/.local/bin` copy predates the palette — rerun
  `make install`).
- **Flush bug FIXED (issue #39, PR #40, merged `f3a2126`, 2026-10-26)**: the phase-19 gate's
  "addWindow scrollbar" find was a flush gap, not a draw bug — `frameEnd` gated its flush on
  `ed.needs_flush` alone, stranding tree-level draws in `Display.buf`; the C flushes per
  event-loop arm (acme.c:478,504). Now `frameEnd` also flushes on `Display.pending()`.
  Regression test in `accept_colors.zig`; no goldens changed.

## Current state (update in place)

- **Markdown preview (Larry, 2026-11-26), PR #92** (`snarfdev/markdown-preview`,
  not merged): D4–D7 are implemented. ADR-0008 accepts a separate read-only
  multi-font preview; edit windows stay one-font. `Markdown` opens
  `<path>+Markdown`. `-web` is a native host hook (`open` / `xdg-open`).
  `-live` refreshes from `frameEnd` (no timer on wasm32-freestanding). The
  proposal stays PROPOSED and is not in requirements. Owns `src/core/markdown/`,
  `src/draw/fontsynth.zig`, `cmd_markdown.zig`, `10x20.0000`, and the preview
  hooks in Window, Text, scroll, typing, textselect, wintag, Put, Editor,
  builtins, Help, and `main_native.zig`.

- **Native host is now primary; browser is a frozen secondary** — ADR-0005 amendment accepted
  2026-10-11 (PR #2, merged), prompted by a Larry↔SnarfProdd product sync. Browser SHALL keep
  building/testing/passing goldens, gets no new features. `devdraw` is the native rendering/
  input module *indefinitely* (not provisional). R-01 v4 applied (`01-overview.md` §2 + R-OV-09
  reworded). Full reasoning: `notes/claude/roadmap-review-2026-10-10.md`,
  `docs/spec/adr/0005-two-hosts-one-core.md`'s Amendment section.
- **ADR convention changed 2026-10-11**: ADRs are now immutable once accepted — a changed
  decision gets a **new numbered ADR that explicitly supersedes** the old one (one-line Status
  pointer on the old file), not an in-place "Amendment" section. `CLAUDE.md` updated. ADR-0005's
  existing in-place amendment predates this and is left as historical record, not retrofitted.
- **ADR-0006 ACCEPTED** (PR #3, merged `38f47d0`): fetch the pinned `larryr/plan9port@337c6ac`
  snapshot via one lazy `build.zig.zon` entry, build just the `devdraw` closure unmodified into
  a sibling `zig-out/bin/devdraw`. Final resolution order (revised during review, not the
  earlier draft): `$DEVDRAW` → bundled (relative to the running executable's own path) →
  `$PLAN9/bin/devdraw` → bare `devdraw` on `$PATH`.
- **Phase 18 MERGED (PR #24, `743abe6`, 2026-10-17)**: `devdraw` builds in-tree per ADR-0006
  (372 KB, 0 warnings; `zig build`/`zig build test` stay network-free). Detail:
  `agents/reports/phase18-devdraw-build.md`. The 2026-10-17 batch also merged PRs #6 (NEXT-PHASES
  re-tier), #7, #26/#27/#29/#30 (SnarfDev2 test PRs; #30 needed a conflict fix), #32 (README
  native-primary rewrite). 2026-10-25/26: #33 `make native`/`run-native`, #34 `dist/` convention
  (gitignored packaging output; committed-binary workaround branch deleted), #35 `make install`/
  `uninstall` to `$(PREFIX)/bin`, default `~/.local/bin` (#35 re-landed content lost by #33's
  squash-merge — check a squash-merge's actual diff before deleting its branch).
- **docs/product/roadmap.md v0.2 promoted** (PR #5, merged `b92d825`): now the agreed baseline,
  superseding the v0.1 draft. Per its own "Process" rule: the roadmap is product prioritization,
  `agents/NEXT-PHASES.md` is the execution queue — they coexist, neither supersedes the other.
- **Acme color history settled (2026-10-26)**: no Pike/Cox statement explaining the palette
  exists; the eye-strain story is unsourced folklore. Verified palette record with pinned
  citations: `notes/claude/acme-color-research-2026-10-26.md` (PR #36).
- **GitHub PR creation now works (fixed 2026-10-11)** — corrects a prior wrong fact below:
  the repo owner had "Pull Requests" disabled at the repo level (Settings → General; not an
  API/token issue — every credential tested, OAuth/fine-grained-PAT/classic-PAT, 404'd
  identically, and Larry's own browser session failed too, which is what isolated it). Once
  re-enabled, `gh pr create`/`gh pr comment` work normally with the existing `gh auth` OAuth
  token. **`gh pr merge` is blocked by Claude Code's own auto-mode classifier** ("Merge Without
  Review", unrelated to GitHub) — Larry merges via the web UI; I delete the branch after.
- **Phase 17 MERGED (`e734e3f`, 2026-10-10)** — Put/Get/Putall/Dump/Load (R-EDIT-15/16). `$home`
  closed: `/mnt/opfs` (browser), real `$HOME` (native, `NotMounted` until Tier 2's native file
  server). Debt: T21 (wasm smoke B2-click-on-Put) not landed, geometry issue, recipe in the
  report; `xfid.zig`/`Window.zig` nudged over the 400-line cap.
- **Phases 1–16 are MERGED to `main`; green.** One line each (reports have full detail):

  | Phase | What | Merge |
  |---|---|---|
  | 16 | Debt pass: 10 file splits, 14 cited fixes incl. browser `Kdown`, one golden re-freeze | `f51e4a0` |
  | 15 | ADR-0005 spike: native host, `devdraw` adapter, real warp — zero forced core changes | `efeb3fe` |
  | 14b | `/mnt/opfs` (ABI v6, FsRecord codec, parked ops) | `851d0dc` |
  | 14a | 9P server: parking for every op, create/remove/wstat | `afff8ac` |
  | 13b | Directory windows, `Load`, `openfile`, FROZEN-ACCEPT-13B | `fd1abe0` |
  | 13a | Async 9P tickets, real boot namespace | `cee0441` |
  | 12e | Structure only: `Editor.zig` 824→383 | `35eccc5` |
  | 12d | Unions, synthetic root, `/mnt/origin`→`/n/origin` | `6d13dda` |
  | 12c | Canvas fills window + follows resize | `e351203` |
  | 12b | `Look`, `+Errors`, placement — first full pipeline run | `96d7cb5` |
  | 12 | Origin mount at boot, `Reconnect`, origin server logging | `34bb36c` |
  | 1–11 | ninep, draw, fonts, text/frame, browser slice, input, scroll+snarf, windows, exec+look, Edit+served tree, origin server | see `agents/reports/` |

- **Spike landed (2026-10-03) — rhun self-drawn frame vs. `devdraw`**:
  `agents/reports/spike-rhun-self-drawn-frame.md`. **Recommendation: borrow rhun's model, not
  its code** — keep `devdraw` as the ADR-0005 host (now indefinitely, see above). Addendum A
  (build `devdraw` ourselves) became ADR-0006, above. Addendum B (webview shell) and the native
  frame itself remain backlog-only in `NEXT-PHASES.md`'s Parked section.
- **STANDING AUTHORIZATION (user, 2026-07-19)**: run phases autonomously — merge each phase to
  `main` WITHOUT per-phase sign-off once orchestrator-inspected + suite green + fmt clean +
  boundary check passes; leave a report per phase in `agents/reports/`. Still stop and ask for
  ADR-level changes or design forks the specs don't settle.
- **STANDING INSTRUCTION (user, 2026-09-14)**: keep a per-phase digest for Larry in
  `agents/REVIEW-NOTES.md` (newest first; update with every merge).
- **Workflow convention (user, 2026-10-11)**: my own working/draft notes go under
  `notes/claude/` (direct-to-main like this file); everything else — code, ADRs, requirements,
  `NEXT-PHASES.md` — goes through a PR now that there are more reviewers (SnarfProdd reviews
  product/ADR docs; see PR #2 and #3 for the pattern).
- **Pipeline pattern**: Fable (spec/contract) → Opus (build, isolated worktree) → Sonnet
  (tests + gate: build/test/fmt/boundary) → Fable (adversarial review) → orchestrator applies
  nits and merges `--no-ff` (one revertable commit).
- **Next**: nothing queued pending ADR-0006's sign-off (PR #3) and `NEXT-PHASES.md`'s
  native-primary re-tier. See that file's Tiers/Parked sections for the ranked backlog.

## Environment & account facts

- **Claude cloud sessions tied to `lrau@skyhawk.ai` act as GitHub user `larry-sk`**
  (2026-10-03), which has **pull-only** on `larryr/snarf` — reads and filing issues work,
  pushes 403. Such a session should file a GitHub issue for work it can't land itself (pattern:
  issue #1 / `spike-rhun-self-drawn-frame.md` — write the content, ask `larryr` to land it).
- **Local Mac permission note**: the Claude Code auto-mode classifier blocks some destructive/
  shared-outcome git and GitHub commands (`git push --delete`, `gh pr merge` without a formal
  review) — the user runs those via `! <cmd>` in-session or merges via the web UI instead.
- **Remote sandbox git**: `git push --delete <branch>` is refused by the git proxy (403) —
  merged branches must be deleted by the user/UI or a local session. Ordinary pushes print
  scary noise (`--negotiate-only … RPC failed … 403 …`) yet SUCCEED — confirm with
  `git ls-remote --heads` before concluding a push failed.
- **Self-approval**: GitHub forbids approving your own PR; don't promise an "approve" step.
- **Remote-session repo scope**: only repos attached at start or via `add_repo`
  (same-owner-only v1; fork third-party repos to `larryr/` first).
- **The ACME paper is in-tree**: `docs/acme/` (HTML+PDF+troff+markdown, from the pinned 4e
  fork). Cite `acme paper §N`. doc.cat-v.org/9p.io/plan9.io are proxy-blocked from remote
  sandboxes — use the fork (`raw.githubusercontent.com/larryr/plan9/<full-sha>/…`).
- **Reference forks** (pinned, cite by SHA — see CLAUDE.md): `larryr/plan9port@337c6ac`,
  `larryr/plan9@ed1a9c2`. Local full clones: `~/proj/plan9port`, `~/proj/plan9` (already at the
  pinned SHAs). **plan9port is BUILT on larry's Mac**: `~/proj/plan9port/bin/` holds `devdraw`
  + `acme` (arm64 Mach-O) at the pinned SHA. Use `PLAN9=~/proj/plan9port`,
  `PATH=$PATH:$PLAN9/bin`. Homebrew no longer ships a plan9port formula.
- **Remote sandbox network**: ziglang.org, github releases, kroki.io blocked; apt + PyPI open —
  `pip install ziglang==0.16.0` gives a working Zig; `apt-get install -y plantuml` for
  `-checkonly` (no salt tree-tables — use `@startmindmap`).

## Design notes pending a requirements revision (keep until folded into R-05/S-04)

*(Both frozen with the browser host per the ADR-0005 amendment above — only relevant again if
the browser un-freezes.)*

- **Touch-profile warp semantics**: no pointer between touches, so point-to-type can't apply;
  use acme's `-b` variant (last-touched text keeps focus). Once focus is a software value,
  the paper's warps (R-EDIT-25) map onto moving it and are honorable on touch. Third
  host/profile case alongside desktop-no-warp and native-real-warp.
- **Tablets with hardware keyboards/trackpads** behave like desktop browsers (real synthesized
  pointer), not touch — profile selection (R-IN-08) must be per-event, not per-boot; focus
  model must be hybrid (hover while a pointer is present, last-touch for touches). OQ-IN-4:
  verify iPadOS/Android button mapping with a real device before the touch wave.

## Learnings / dead ends (keep — reusable, timeless)

- **Gate pattern**: `zig build test | grep …` returns the LAST pipe stage's exit code — a
  failing suite can ride a green-looking `&&` chain. Run tests to a file, check `$?`, then
  grep the file. Shell `printf '0x%x'` mangles > INT64_MAX — use python for hash conversions.
- **Git close-out**: never `git add -A` near close-out; stage explicit paths; `git status`
  before ANY commit on main; don't mix newline/`&&` chaining in critical sequences.
  `.claude/` is gitignored.
- **Agent orchestration**: worktrees spawn from possibly-stale refs (agents must verify a
  marker file or rebase); each agent adds its OWN namespace-root re-export or its tests are
  vacuously unreachable; type-only imports still serialize builds; the inspect wave catches
  real bugs — keep it.
- **Zig 0.16 API notes**: build = `b.addModule`/`createModule`, `.root_module`, target only on
  root; wasm exports = `entry .disabled` + `rdynamic` + `export fn`; `refAllDeclsRecursive`
  gone. Networking = `std.Io.net` + `std.Io.Threaded` (`std.net` GONE); reader/writer via
  `stream.reader(io,&buf).interface`; files via `std.Io.Dir`; `std.http.Server` has
  server-side WebSocket built in; custom headers via `respond` `extra_headers`;
  `trimRight`→`trimEnd`; build→exe constants via `b.addOptions()`.
- plan9port acme at the pinned SHA = 15,830 lines / 25 files; per-file counts are in the S-07
  survey table — don't recount.
