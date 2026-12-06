# Forever Codex 1.0.0: first-launch checklist (for Amara)

Why this is safe to do: Forever Codex keeps your journal, recipes, prices, settings and backup account-wide in one file, `WTF\Account\FIRETIMER\SavedVariables\ForeverBestiary.lua`. Campfire Tales drafts and the Class Chapter spell journal are per character, in `WTF\Account\FIRETIMER\91\<Character>\SavedVariables\ForeverBestiary.lua`. Same schema as 0.3.x, so 1.0.0 makes no automatic backup of its own: **make your own copy first.**

What is already known: the 1.0.0 build installed Dec 3 (5:04 PM) has run on your real data. You played 5:47 to 7:41 PM on Dec 4 and both save files were written at exit with no Lua-error log. Rollback copies of the earlier addon versions and a journal copy from Dec 3 sit in `_forever_\ForeverCodex-*` folders. What is NOT known: how a truly empty install behaves on the real client, and the long-card paste.

## Level A: zero risk to your journal (do this one)

1. Close WoW completely. Copy `ForeverBestiary.lua` and `ForeverBestiary.lua.bak` from the account `SavedVariables` folder to a new folder such as `Documents\ForeverCodex-backup-Dec4`. Copy, do not move. Note the size of the account file (2,588,373 bytes after tonight's session).
2. Start WoW, run `/console scriptErrors 1` (Lua errors are currently hidden), and log in on a brand-new level-1 character that has no `ForeverBestiary.lua` yet. That checks the clean per-character path (tales, class journal) with the exact installed build.
3. Check: `/fbc` opens Today's Page with sensible empty states; the minimap book appears; kill one mob and see "Discovered: ..." in chat; open Bestiary, Atlas, Class Chapter, Companions, Player Voices, Gold Planner; cast a spell and open `/fbc class`; **Write my tale**; `/fbc debug` shows `v1.0.0 | ... PARTY_KILL registered`; `/fbc report` shows no failures.
4. `/reload`: the discovery and the tale are still there.
5. In Campfire Tales choose **Illustrated card**, then **Prepare PNG export**, Ctrl+C, paste into `CampfireCardExporter.html` (in the addon folder) in a browser. The preview appears on paste and **Download PNG** saves a file. Repeat with a long tale to confirm the whole text pastes (the box may cut it off).
6. Log out normally, then compare the account file size and timestamp to step 1: it should have grown slightly, never shrunk dramatically. If anything looks wrong, close WoW and copy your backup files back over the account `ForeverBestiary.lua`.

## Level B: fully clean account-wide boot (optional; touches one file, with a backup)

Do Level A step 1 first. With WoW closed, **rename** (do not delete) the account `ForeverBestiary.lua` to `ForeverBestiary.lua.KEEP` and `.bak` to `.bak.KEEP`. Launch, log in, run the Level A checks, log out, close WoW. Then delete the new files WoW wrote, rename the `.KEEP` files back, and confirm the size matches your backup. WoW only loads a file with the exact name, so the renamed files are never read.

## Installing the repository ZIP over the installed copy (needs your go)

Only if you want the exact repo build rather than the already-installed copy: close WoW, rename the installed `ForeverBestiary` AddOns folder to `ForeverBestiary.old`, extract `ForeverCodex-1.0.0.zip` so `ForeverBestiary` sits directly in `_forever_\Interface\AddOns`, then run Level A. SHA-256 of the ZIP built from this branch: 017f59afc4aa8dcc9b485a4a68571c2e11943e2fd099bb5fd9efb6d342b110af.
