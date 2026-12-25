# History

## 2026-12-26: messages aligned with the health display (0.6.0)

Expand tested 0.6.0 in game (live link) and reported no problem. Offline: unit tests for 4:3, 16:10, 16:9 and 21:9, both
switches off, and an option change without a level. Not tested in game: screens other than Expand's; the updated `uipmsg` suite was not run.

## 2026-12-25: PDA message background, tests 19-21, run automatically

Run `20261225-201214`, suite `uipmsg`, build 0.5.2 (live link; the patch is unchanged since 0.4.0), profile `Claude Test`,
save `claude_test`, Quark 1.5.5, 1920x1080, PDA Expanded live link. 6 scenarios PASS (62 checks), 0 FAIL, 0 UNCLEAR.
No Lua error from the mod; the log's two are GAMMA's (`aaa_sound_object_patch`, `footstep_script`), also in earlier runs.

- Verified by numbers: panel around icon and text, same margins in every layout; messages end at the game's own place
  (x 15, bottom 632); the soft edges of two neighbours overlap by exactly one edge width; strength and switch follow
  without a load; message height is the same with the switch off.
- Verified by eye (`reports/shots-uipmsg`): 10, 30, 80 % and off differ, text is equally bright on all, panel fades with the text.
- Finding (mod, verified): with PDA Expanded's two-row header a short message's panel is as wide as the name row, so a usual
  place name ("in Cordon, south of Rookie Village") sticks out by about 30 units. Long messages are not affected.
- Untested: the plain modded exes (test 20), other resolutions, a really bright background (the view was a shaded roof).

## 2026-12-25: place name fix (0.5.5), offline only

The panel now also covers PDA Expanded's place name row: `pdax_news_header.sender_place(caption)` (new in PDA Expanded 2.14.5)
returns the place, the patch measures it in the caption's font. Unit tests in both mods; no game run. The plain modded
exes can't be tested on Expand's side.
