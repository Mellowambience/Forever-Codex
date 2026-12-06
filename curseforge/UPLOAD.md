# CurseForge 1.0.0 upload notes

Do not upload, publish, edit the live page, merge, or tag until Amara says go.

## Ready ZIP

- Rebuild with `python work/package_release.py` from the repository root.
- Output path: `outputs/ForeverCodex-1.0.0.zip` (gitignored; not committed).
- SHA-256: `017f59afc4aa8dcc9b485a4a68571c2e11943e2fd099bb5fd9efb6d342b110af`
- 43 files, one top-level folder `ForeverBestiary/` (folder name equals the .toc name), 169,002 bytes.
- Rebuilt on December 6, 2026 at 5:38 p.m. Eastern; hash matches the December 4 package.
- Verify any downloaded copy with `python work/package_release.py --verify <zip>`.
- Do not pack with PowerShell `Compress-Archive` (it can write backslash paths).

## File upload form

- Display name: `Forever Codex 1.0.0 Beta`
- File: `ForeverCodex-1.0.0.zip`
- Release type: **Beta** (not Release). Live first-launch and auction-posting checks are still outstanding, so this is not a stable 1.0.
- Game: World of Warcraft. Flavor: **Forever** only. Do not also tick Retail, Classic, or Cataclysm.
- Game version: **1.60.1** only (Interface 16001). The live files already use game-version type id 88568.
- Changelog: paste `curseforge/CHANGELOG-1.0.0.md`.
- Publish automatically after approval: same as prior betas, if you still want that.

## Project page (edit after or with the file, still needs approval)

- Summary: paste `curseforge/SUMMARY.txt` (125 characters). Replaces the current bestiary-only blurb.
- Description: paste `curseforge/DESCRIPTION.md` in Markdown mode, or `curseforge/DESCRIPTION.html` in HTML mode. Reload the public page and confirm the saved text matches, especially button names and "Current version: 1.0.0".
- Categories: the public page fetch did not include a Categories list, so confirm the current boxes in the author dashboard before changing them. Recommended, if available: **Professions**, **Auction & Economy**, **Map & Minimap**, **Tooltip**. Optional extras: **Class**, **Mail**. Do not add categories the addon does not actually use.
- Source repository: `https://github.com/Mellowambience/Forever-Codex`
- Issue tracker: `https://github.com/Mellowambience/Forever-Codex/issues` (already enabled on the public repo).
- License: leave **All Rights Reserved** unless you decide to change it.
- Project icon: the live crescent-grimoire avatar can stay. Add gallery screenshots from the shot list below; there are currently none.

## Name collision

There is a different addon at https://www.curseforge.com/wow/addons/forevercodex (project 1708848, author Loyftwa): a guild profession-share database. This project is **Forever Codex** (with a space), slug `forever-codex`, project 1787762. Keep the space in the title. No need to mention the other addon in the public description unless search confusion shows up.

## Screenshot shot list

Capture in WoW Forever 1.60.1, 16:9, UI scale readable, default Gothic Aether unless noted. Hide other players' names and chat if you can. Do not include account names or the full saved-variables path.

1. **Today's Page** in the open world, with the crescent minimap book visible. This is the hero shot.
2. **Bestiary** on a discovered creature, native 3D model in frame, Overview tab.
3. **Bestiary Loot** tab showing vendor value and an AH quote, if you have one.
4. **Atlas** for your current zone, with a Field Spot or tracked creature if you have one.
5. **Campfire Tales** with a short saved story and the Activity list.
6. **Illustrated card** of that story (controls visible is fine).
7. **Gold Planner** with a priced, known recipe, estimate, and shopping list.
8. Optional: **Class Chapter** after a few casts, or the same window in Aged Parchment to show a second theme.

Upload 1–6 first if you only have time for a few. A card-only PNG from CampfireCardExporter.html can go in the gallery if it is clearly labelled as an export, not a game screenshot.
