# Forever Codex

Kill a mob. Learn something. Make a plan for the next adventure.

I started this because I wanted a bestiary that filled itself as I played WoW Forever. It grew into a personal codex: creatures, loot, professions, and stories from the road, all in one grimoire.

Current version: **1.1.0**. 1.1 adds the Lootdex, Wishlist and fight notes on top of the 1.0 feature set. Assisted auction selling is still experimental: live posting has not been verified.

## Lootdex, Wishlist and fight notes

Type **/fbc lootdex** or use the Lootdex button on a creature's Loot tab to see every item you have seen drop, grouped by equip slot, with the creatures that drop it, where, and an owned mark (equipped, bags, and bank when the game reports it; other characters and shared banks are not checked). Press **Wish** on any item to pin it as gear or as a look, and **/fbc wishlist** shows your pins; you get a chat line when a pinned item drops or you loot it. The Notes tab has a short fight note for each creature.

## Start on Today's Page

Click the minimap book or type **/fbc**. Choose **Open Bestiary** to browse discoveries or **Write my tale** to start a story from recorded adventures. **Campfire Tales** opens the story archive. Professions, Gold Planner, Atlas, and Class Chapter stay in the bottom row. Forever Codex works on its own. Companion integrations are optional.

## Illustrated Campfire Tales

In Campfire Tales, select a draft or saved story and click **Illustrated card**. Preview the whole tale on one illustrated card, select and copy the caption, and use **Take WoW screenshot** for a full game screenshot with the card controls hidden. For a card-only PNG, click **Prepare PNG export**, press Ctrl+C, then paste into the bundled CampfireCardExporter.html in a browser. The preview appears when you paste, then choose **Download PNG**. Edit the title, byline, or story in the exporter, then click **Preview** again before downloading. Long exports grow taller to fit the story. If a card is too tall to export reliably, trim the draft in the exporter; your in-game tale stays unchanged. Posting to X is optional, and you can download a PNG without opening X. Hashtags can be toggled. New tales vary travel transitions, focus on a few recorded events, and describe quest turn-ins and confirmed skinning separately.

## Companions

Open **Companions** on Today's Page to reach the tools installed alongside the Codex. My Professions links to Forever Fishing. Auctionator can supply dated price quotes to Gold Planner. Spoken settings are available when Spoken is loaded.

## Player Voices

Click **Player Voices** at the top of Today's Page, or use **/fbc voices**, to select separate Original, Storyteller, Grave, or Bright delivery for your character and other players. Enable **My lines** to hear your own eligible chat. Presets use Spoken Players' Windows voice shaping. Installed Spoken voice models retain their original delivery. Player Voices identifies your active narrator and links to Spoken Players' voicepack setup.

## Class Chapter

Open **Class chapter** on Today's Page or type **/fbc class**. Each class has its own title and roleplay prompt. The spell journal logs successful player casts reported by the game, including utility spells, and shows counts and last use. Sort by recent casts or most cast. The latest 200 distinct spell entries are kept per character.

## Sales Ledger

Open your mailbox and choose **Sales ledger** in Gold Planner or type **/fbc ledger**. See payments awaiting collection, pending payments, and recognized expired or cancelled listings in the loaded inbox. The view updates with the mailbox. Payments may include returned deposits, and historical totals are unavailable.

## Pinned recipe progress

Open **Pinned recipe progress** from Today's Page to see how many ingredient types your bags cover, how many units you still need for the pinned batch, and observed sources in your zone. **View creature loot** opens the first recorded source.

## Today's Page

Open **/fbc** or click the custom crescent grimoire on your minimap. Your opening page gives you three reasons to check in:

- **Earn some coin:** Find the best positive estimated crafting margin among your priced, known recipes. Missing information gets a next step instead of a made-up profit.
- **While you're here:** See creatures recorded in your current zone whose observed loot matches materials missing from your pinned recipes.
- **Your journey:** See discoveries, repeat encounters, quest turn-ins, and items looted since login or reload. Start an editable campfire tale or continue the draft you already have.

The page follows your chosen Codex theme and refreshes while open. Your tale uses recent recorded activity, up to 24 hours; the session summary resets at login or reload.

## What else is inside?

**A bestiary you build by playing.** Confirmed kills unlock creatures of all kinds, with native 3D models, observed stats, abilities, loot, research milestones, bookmarks, and your own notes. Rotate, zoom, pan, or expand the viewer.

**Professions with a purpose.** Read your character's available profession ranks, import known recipes, compare estimated margins in Gold Planner, and pin recipes for material tracking. At the Auction House, **Check prices** looks up the selected recipe's output and materials and refreshes the estimate and shopping list. If automatic lookup isn't exposed by your client, use the native AH search and Recalculate.

**Help deciding what to sell.** Item tooltips compare vendor value with available AH quotes. The assisted auction seller shows eligibility and pricing before you post. It does not sell everything unattended.

**Your own Atlas and Campfire Tales.** Browse recorded creatures and stories by zone. Turn recorded adventures into editable stories with a voice informed by your character's race and class, then share a passage when you're ready.

**A book that feels like yours.** Choose Gothic Aether, Aged Parchment, Moonlit Silver, or Ember and Brass. Windows can be moved, and scroll cues make longer pages easier to spot.

## A few things to know

Forever Codex is a journal that learns from what the game exposes and what you record; it is not a complete database of every mob or hidden stat.

- Observed loot is evidence from loot windows, not a guaranteed drop or a measured drop chance. A creature recorded in your zone is not a live spawn marker. Included reference information is labelled separately.
- Crafting estimates use quotes no more than two days old, the recipe's minimum output, and the configured AH cut. Owned materials still have market value. Deposits, failed listings, and demand are not included, and profit is not guaranteed.
- Your discoveries and imported recipes are saved locally and account-wide; profession recommendations use recipes known by the current character. Campfire Tales drafts and the Class Chapter spell journal are per character. There is no downloader telemetry or cross-player chat service.
- Assisted auction selling is experimental. It never posts unattended, and live posting has not been verified. Use the native Auction House if you prefer.
- WoW saves progress on logout or reload. The Codex cannot recover adventures from before it was recording.

## Getting started

1. Enable **Forever Codex**, then open **/fbc** or the minimap grimoire.
2. Defeat a creature to start your bestiary.
3. Open **My Professions**, open your profession's recipe window, and choose **Import recipes**.
4. Review a recipe in **Gold Planner**, check its prices at the AH, and pin it. Today's Page can then connect missing materials to observed creature drops nearby in the same zone.
5. After an adventure, choose **Write my tale**. If you already have a draft, **Continue my tale** keeps it safe.

Shortcuts: **/fbc today**, **/fbc bestiary**, **/fbc professions**, **/fbc gold**, **/fbc ledger**, **/fbc class**, **/fbc voices**, **/fbc atlas**, **/fbc tales**, and **/fbc sell**. Right-clicking the minimap icon hides it; **/fbc minimap** brings it back. **/fbc feedback** prepares a report you can copy into CurseForge comments.

## After 1.0

These are plans, not promises:

- **Next:** Confirm the Sales Ledger and Gold Planner price checks against real Forever auction mail and Auction House results, then fix whatever players find.
- **Better field knowledge:** Expand checked Forever creature and loot references, with clear source coverage and more useful material leads.
- **Better profession decisions:** Improve recipe-import coverage and explain missing prices, costs, and unavailable information more clearly.

The goal is a codex worth opening while you play, not a pile of tabs or a promise to make everyone rich overnight. If something feels confusing or breaks, let me know what you were doing. That helps shape the next patch.

## Source and feedback

Source and issues live at [github.com/Mellowambience/Forever-Codex](https://github.com/Mellowambience/Forever-Codex). In game, **/fbc feedback** prepares a report you can paste into CurseForge comments.

Built for **World of Warcraft Forever 1.60.1 / Interface 16001**. Unofficial and not affiliated with Blizzard Entertainment. Creature models come from your installed client; they are not bundled in the addon.

## Source and releases

Addon source: `outputs/ForeverBestiary`. See `RELEASING.md` for checks and packaging. Install downloads from [CurseForge](https://www.curseforge.com/wow/addons/forever-codex).
