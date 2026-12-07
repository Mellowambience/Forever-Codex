# Releasing Forever Codex

1. Update F.version, both identical TOCs, addon README and CHANGELOG (newest entry first, `# <version>`).
2. Update outputs/CURSEFORGE-DESCRIPTION.md with current behavior, limitations and a realistic roadmap. Mirror the player-facing copy in README.md; retain source/release guidance at the end.
3. Run `python work/check_release.py`. It runs the Lua 5.1 suites (needs `pip install lupa`), a clean-install first-launch simulation, the package verifier, and, when Chrome and `npm i puppeteer-core` are present, the offline card exporter in a real browser. Also run `luacheck outputs/ForeverBestiary` (config in `.luacheckrc`; expect 0 errors). Describe any outstanding live-client checks honestly.
4. Run `python work/package_release.py`. It checks documentation/version agreement, builds a reproducible ZIP (one top-level `ForeverBestiary/` folder that equals the .toc name, fixed timestamps, forward-slash paths) and verifies it: no tests, saved variables, backups or other dev artifacts; both TOCs identical; Interface 16001; every Lua file listed in the TOC and every listed file present. Verify any other ZIP, such as a file downloaded from CurseForge, with `python work/package_release.py --verify <zip>`. Do not build ZIPs with PowerShell `Compress-Archive` (it can write backslash paths).
5. Install to the existing WoW Forever AddOns folder and verify file hashes. Do not touch saved variables. Follow FIRST-LAUNCH-CHECKLIST.md for the first launch.
6. Push source, tests, docs and tag to GitHub. Publish the ZIP as a prerelease while any live check is outstanding.
7. Update the live CurseForge description from outputs/CURSEFORGE-DESCRIPTION.md. Upload the ZIP for Forever 1.60.1, choose the release type deliberately (Beta until the live checks pass; a `-rc`/`-beta` tag name is treated as Beta by CurseForge's packager, but ZIPs are uploaded by hand here, so the dropdown decides), include the current changelog, and publish automatically after approval.
8. Verify the saved description and submission status. Record the file ID, package hash and remaining live checks in outputs/PUBLISHING.md. Report Pending/Processing honestly.
9. Retain the newest package, a rollback version and any package awaiting approval. Remove superseded local ZIPs only within the outputs directory.

CurseForge's GitHub-webhook packager (BigWigs `.pkgmeta`) is not used: the addon lives in `outputs/ForeverBestiary` rather than the repository root and ships two identical TOCs, and the packager rejected that layout when tried. Manual ZIP upload is the supported path.
