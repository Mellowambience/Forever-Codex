local _, F = ...

-- What's New history. Newest first. Text comes from CHANGELOG.md; nothing here is invented.
-- Dates are included only where the repository records one (PUBLISHING.md, CHANGELOG.md headings).
-- kind is New, Fixed or Changed, taken from the wording of each changelog line.
-- The contact address for bug reports lives here, in one place. The release check fails while it is unset or still the placeholder.
F.CONTACT_EMAIL = "mint96+codex@mail.grokbot.com"

F.Changelog = {
    { version = "1.0.0",
      items = {
        { kind = "Changed", text = "Start on Today's Page, record discoveries in the Bestiary and Atlas, and write Campfire Tales from your adventures." },
        { kind = "Changed", text = "Choose from five journal themes. Long labels fit their controls; hover to read the full text." },
        { kind = "Changed", text = "Take an in-game screenshot or export a card-only PNG offline. The preview appears when you paste the card data; no social account is needed." },
        { kind = "Changed", text = "Assisted auction selling remains experimental; live posting has not been verified." },
        { kind = "Fixed", text = "If a theme font or seal cannot load, fall back to readable default art and font so the page is never bare text. Ember and Brass now tries MORPHEUS when SKURRI is missing." },
        { kind = "New", text = "Added a minimize button in the title bar, left of Close, on every Codex window. It collapses the window to its title bar; click it again to restore. The collapsed state is remembered between sessions and shared by all Codex windows." },
        { kind = "Fixed", text = "Collapsed windows now shrink to a compact title bar (about 260-420 px, sized to the title), the corner pieces no longer dangle below it, and the minimize button sits inside the title bar next to Close." },
        { kind = "Changed", text = "Every chapter has a \"< Today\" button at the left of its title bar; Today's Page has \"Settings\" there." },
        { kind = "New", text = "New Settings chapter: window scale (80-130%), background opacity (40-100%), theme, minimap button and discovery messages." },
        { kind = "Changed", text = "Keybinding: Options > Keybindings > AddOns > \"Open or close Forever Codex\". /fbc toggle and /fbc settings also work." },
        { kind = "Changed", text = "One button height and a shared spacing and type scale across windows; list rows highlight on hover and dim when pressed; empty pickers say \"Nothing recorded yet\"." },
        { kind = "Changed", text = "Today's Page header is reorganised: title and theme picker share a line, then one context line, then Open Bestiary, Campfire Tales and Write my tale; Player Voices is now a chapter button on the bottom row, and each chapter button has a tooltip." },
        { kind = "Changed", text = "Bestiary and Atlas show a range such as \"21-40 of 312\" when a list scrolls; Atlas no longer says to scroll when everything fits." },
        { kind = "Changed", text = "Tooltips on Atlas rows, saved-story rows (full title, date, zones) and Tales and Atlas buttons." },
        { kind = "Changed", text = "Sales Ledger, Class Chapter, Companions, Player Voices and Settings now follow all four themes." },
        { kind = "Changed", text = "Auction seller: Post next greys out and its tooltip says why (Auction House closed, in combat, price lookup running, request pending)." },
        { kind = "New", text = "New theme: Dark Jester Fae. Near-black violet and deep plum, rose accents, moon-silver text, a cyan highlight on the selected row, antique-gold rules and a harlequin seal. Pick it from any Theme chooser, including Settings. Reading pages are dark with light ink." },
        { kind = "New", text = "What's New panel: opens once after login when the addon has been updated, lists each version's changes, and shows a contact address for bug reports. Reopen it with /codex news or the What's New button on Today's Page. Turn the automatic popup off in Settings." },
      } },
    { version = "1.0.0-rc.2", label = "release candidate",
      items = {
        { kind = "Changed", text = "Separate the in-game screenshot from the optional card-only PNG export." },
        { kind = "Changed", text = "Pasting complete card data builds a preview automatically. Posting to X is not required." },
      } },
    { version = "1.0.0-rc.1", label = "release candidate",
      items = {
        { kind = "Changed", text = "Feature freeze. This candidate matches 0.3.44 gameplay and UI behavior." },
        { kind = "Changed", text = "Verify first launch, core chapter entry points, save preservation, and actual short and long PNG downloads from the packaged addon." },
        { kind = "Changed", text = "Live WoW release checks remain; this is not stable 1.0." },
      } },
    { version = "0.3.44", label = "beta",
      items = {
        { kind = "Changed", text = "Fit long labels into Codex buttons and dropdowns; hover to see full wording." },
        { kind = "Changed", text = "Keep cramped Bestiary and seller rows from spilling into neighboring fields." },
        { kind = "Changed", text = "Unify chapter labels and clarify how to copy card data for PNG export." },
      } },
    { version = "0.3.43", label = "beta",
      items = {
        { kind = "Changed", text = "Move the Expand button beside the other model controls so it no longer covers the theme seal." },
      } },
    { version = "0.3.42", label = "beta",
      items = {
        { kind = "Changed", text = "Atlas Field Spots shows your recorded positions for first discoveries and confirmed quest turn-ins from the last 24 hours." },
        { kind = "Changed", text = "Opening a Field Spot map does not change your waypoint." },
        { kind = "Changed", text = "Shorten the Companions button label so it fits." },
      } },
    { version = "0.3.41", label = "beta",
      items = {
        { kind = "Changed", text = "Hide WoW Forever's actual InsetBg marble texture on custom-skinned Codex windows." },
      } },
    { version = "0.3.40", label = "beta",
      items = {
        { kind = "Changed", text = "Draw opaque themed parchment directly beneath the dark text on Today's Page and in the illustrated preview." },
      } },
    { version = "0.3.39", label = "beta",
      items = {
        { kind = "Changed", text = "Close floating menus with their Codex window, including when the map hides it." },
      } },
    { version = "0.3.38", label = "beta",
      items = {
        { kind = "Changed", text = "Give each theme its own seal on Today's Page, the Bestiary, Campfire Tales and illustrated cards." },
        { kind = "Changed", text = "Show the active theme on the picker and refresh shared panels as soon as a theme changes." },
        { kind = "Changed", text = "Restore the client's native heading font if a theme font is missing or rejected." },
      } },
    { version = "0.3.37", label = "beta",
      items = {
        { kind = "Changed", text = "Avoid building unused search indexes while browsing large bestiaries." },
        { kind = "Changed", text = "Show new players how to earn their first Bestiary entry from Today's Page." },
        { kind = "Changed", text = "Reject malformed or newer journal backups without replacing the active collection." },
        { kind = "Changed", text = "Keep the original migration backup after a successful restore." },
        { kind = "Changed", text = "Keep oversized Campfire cards editable instead of offering an unreliable PNG. Long ordinary tales still use one card." },
        { kind = "Changed", text = "Remove unfinished Judgement Engine and Quest Moods entries from the Codex companion list." },
      } },
    { version = "0.3.36", date = "2026-11-30", label = "beta",
      items = {
        { kind = "Changed", text = "Put Bestiary, Campfire Tales, and writing or continuing a tale at the top of Today's Page." },
        { kind = "Changed", text = "Clearly label companion addons as optional and keep the built-in tools a click away." },
        { kind = "New", text = "Includes the 0.3.31 through 0.3.35 story polish, theme fixes, and editable single-card PNG export." },
      } },
    { version = "0.3.35", label = "beta",
      items = {
        { kind = "Changed", text = "Edit the card title, byline, and story before downloading the image." },
      } },
    { version = "0.3.34", label = "beta",
      items = {
        { kind = "Changed", text = "Prepare X post text and a card-only PNG together in the offline Campfire Card Exporter." },
      } },
    { version = "0.3.33", label = "beta",
      items = {
        { kind = "Changed", text = "Keep the whole tale on one Share to X card. Long PNG exports grow taller to fit the text." },
      } },
    { version = "0.3.32", label = "beta",
      items = {
        { kind = "New", text = "Add an optional offline exporter for a card-only PNG." },
        { kind = "Changed", text = "Use the native player portrait in the share preview and apply theme colors to borders and ornaments." },
      } },
    { version = "0.3.31", label = "beta",
      items = {
        { kind = "Changed", text = "Vary travel transitions and trim repetitive encounter and loot phrasing in new Campfire Tales." },
      } },
    { version = "0.3.30", date = "2026-11-30", label = "beta",
      items = {
        { kind = "New", text = "Add illuminated Campfire Tales ornament textures and a paginated illustration preview with character vignette." },
        { kind = "New", text = "Add Share to X caption preparation and native screenshot capture with the sharing controls hidden." },
        { kind = "Changed", text = "Describe recorded quest turn-ins and confirmed skinning loot distinctly in new tales." },
      } },
    { version = "0.3.29", label = "beta",
      items = {
        { kind = "Changed", text = "Put Player Voices directly on Today's Page beside Theme." },
      } },
    { version = "0.3.28", label = "beta",
      items = {
        { kind = "Changed", text = "Identify the active player narrator and link to Spoken Players voicepack setup." },
      } },
    { version = "0.3.27", label = "beta",
      items = {
        { kind = "New", text = "Add optional Spoken Players delivery presets, a preview, and a toggle for reading your own lines." },
      } },
    { version = "0.3.26", label = "beta",
      items = {
        { kind = "New", text = "Add a Companions page and direct links from My Professions to fishing and from Class Chapter to combat trials." },
      } },
    { version = "0.3.25", label = "beta",
      items = {
        { kind = "New", text = "Add a themed chapter for each class and a per-character journal of observed spell casts." },
      } },
    { version = "0.3.24", label = "beta",
      items = {
        { kind = "Changed", text = "Remove Field Album and Codex screenshot capture." },
      } },
    { version = "0.3.23", label = "beta",
      items = {
        { kind = "New", text = "Add a Field Album and screenshot capture, with editable captions, links to creatures and saved tales, and text to copy for X." },
      } },
    { version = "0.3.22", label = "beta",
      items = {
        { kind = "New", text = "Add a Sales Ledger for loaded auction mail, with payments awaiting collection, pending invoices, and recognized item returns." },
      } },
    { version = "0.3.21", label = "beta",
      items = {
        { kind = "New", text = "Add a Pinned recipes view to Gold Planner with bag counts, batch requirements, and missing quantities." },
        { kind = "Changed", text = "Open pinned progress from Today's Page and jump from a recorded local material source to its Bestiary Loot tab." },
      } },
    { version = "0.3.20", date = "2026-11-19", label = "beta",
      items = {
        { kind = "Changed", text = "Open Today's Page from /fbc or the minimap: review a priced crafting opportunity, observed creature drops for missing pinned-recipe materials in your zone, and your current session's journey." },
        { kind = "Changed", text = "Start or continue a Campfire Tale without replacing an existing draft. Use /fbc bestiary for direct creature browsing." },
        { kind = "New", text = "Add a custom crescent grimoire minimap icon and a parchment home page that follows all four Codex themes." },
        { kind = "New", text = "Includes the 0.3.19 Gold Planner Check prices flow; improve combat cancellation messages." },
        { kind = "Changed", text = "Refresh the description and roadmap to match the current addon." },
      } },
    { version = "0.3.19", label = "beta",
      items = {
        { kind = "New", text = "Add Check prices to Gold Planner. Look up the selected recipe output and materials at the Auction House, then refresh its estimate and shopping list." },
        { kind = "Changed", text = "Show price-search progress and recovery messages for empty listings, timeouts, and closing the AH." },
      } },
    { version = "0.3.18", label = "beta",
      items = {
        { kind = "Changed", text = "Show overflow cues on long menus and scrollable Codex panels." },
      } },
    { version = "0.3.17", label = "beta",
      items = {
        { kind = "Changed", text = "Calculate margins using minimum recipe yield. Guide players through importing recipes and finding missing prices." },
      } },
    { version = "0.3.16", label = "beta",
      items = {
        { kind = "Changed", text = "Remove Party Chat. Add Gold Planner recipe margins, shopping lists, and recipe pinning." },
      } },
    { version = "0.3.15", label = "beta",
      items = {
        { kind = "Changed", text = "Drag Party Chat, My Professions, and Feedback by the title bar." },
        { kind = "Changed", text = "Choose a profession to see skill, recorded recipes, and Cooking rank guidance." },
      } },
    { version = "0.3.14", label = "beta",
      items = {
        { kind = "Changed", text = "Replace forum topics with a single party chat and a streamlined composer." },
        { kind = "New", text = "Add My professions with readable ranks and manual sharing in chat." },
      } },
    { version = "0.3.13", label = "beta",
      items = {
        { kind = "New", text = "Add opt-in live party topics and replies." },
        { kind = "Changed", text = "Prepare loot posts from the Bestiary and feedback reports for manual sharing." },
        { kind = "Changed", text = "Search creatures and stories in the selected Atlas zone." },
      } },
    { version = "0.3.12", label = "beta",
      items = {
        { kind = "New", text = "Add the Atlas with recorded creatures, recent activity, and saved stories grouped by zone." },
        { kind = "Changed", text = "Jump to your current zone, open a creature's Bestiary entry, or view a recorded encounter on the map." },
        { kind = "Changed", text = "Bring tracked creatures to the top of each zone's list and highlight them as field leads." },
        { kind = "New", text = "Includes the simpler Campfire Tales controls and all four Codex themes." },
      } },
    { version = "0.3.11", label = "beta",
      items = {
        { kind = "New", text = "Add the Gothic Aether default with violet ink, luminous blue accents, and gothic display headings where the client font supports them." },
        { kind = "Changed", text = "Switch between Gothic Aether, Aged Parchment, Moonlit Silver, and Ember and Brass from either chapter. The chosen theme applies to both and is saved with Codex settings." },
      } },
    { version = "0.3.10", label = "beta",
      items = {
        { kind = "Changed", text = "Open Campfire Tales on the Story page with a clear Write story action. Save stories and share short passages directly from the story view." },
        { kind = "Changed", text = "Group recent activity and a story's source events under Activity. Saved stories and the current draft remain accessible from the sidebar." },
      } },
    { version = "0.3.9", label = "beta",
      items = {
        { kind = "Changed", text = "Warm the Bestiary and Campfire Tales pages to aged tan parchment. Add stronger binding, page edges and grimoire details." },
      } },
    { version = "0.3.8", label = "beta",
      items = {
        { kind = "Changed", text = "Give Campfire Tales an in-character voice informed by your race and class, with occasional quips tied to recorded events." },
        { kind = "Changed", text = "Record confirmed quest turn-ins and use the player's current zone for live encounter entries." },
        { kind = "Changed", text = "Restyle the Bestiary and Campfire Tales as a bound codex, with parchment pages and antique-gold accents." },
      } },
    { version = "0.3.7", label = "beta",
      items = {
        { kind = "Changed", text = "Write short first-person stories that follow the journey by location, fold repeat encounters into a single passage, and work field notes into the retelling." },
        { kind = "Changed", text = "Open new drafts in The Tale. Rewrite draft replaces a working draft only after confirmation. Save draft keeps a copy in the archive." },
      } },
    { version = "0.3.6", label = "beta",
      items = {
        { kind = "Changed", text = "Show a Live Record that updates as you play and stays accessible before you create a draft." },
        { kind = "Changed", text = "Capture credited repeat encounters. Recover recent Bestiary encounters when the saved character counts support attribution." },
        { kind = "Changed", text = "Preserve the original event list attached to drafts and saved tales." },
      } },
    { version = "0.3.5", label = "beta",
      items = {
        { kind = "Changed", text = "Open Campfire Tales from the Codex or with /fbc tale." },
        { kind = "Changed", text = "Turn recent zone visits, first creature discoveries, personal loot, and field notes into an editable first-person tale. The Record shows the events used for the draft." },
        { kind = "Changed", text = "Keep a draft and save tales to a per-character archive. Retell offers short, selectable passages you can copy into chat yourself." },
      } },
    { version = "0.3.4", label = "beta",
      items = {
        { kind = "Changed", text = "Close Codex windows when combat begins and restore the model when the journal next opens." },
        { kind = "Changed", text = "Keep manually moved windows at their dropped positions." },
        { kind = "New", text = "Add /fbc report for copyable session diagnostics and /fbc safe for isolating auction features and Codex item tooltips after reload." },
        { kind = "Changed", text = "Guard incomplete saved stats, recipe records, native frame geometry, optional tooltip hooks, and auction post and confirmation methods." },
        { kind = "Changed", text = "Coalesce repeated stat and profession queries. Accumulate ability counts across separate creature spawns." },
        { kind = "Changed", text = "Protect newer-format saves from restoration with an older backup." },
      } },
    { version = "0.3.3", label = "beta",
      items = {
        { kind = "Changed", text = "Renamed the addon to Forever Codex. Bestiary remains the name of the creature journal. Existing discoveries, settings, and slash commands carry over." },
      } },
    { version = "0.3.2", date = "2026-11-10", label = "beta",
      items = {
        { kind = "Changed", text = "Loot and auction seller lists fit more items on screen. Loot rows show observed counts, bag quantities and a short price comparison. Hover for detailed AH prices and recommendations." },
        { kind = "Changed", text = "Find prices fills missing quotes for eligible loot. The seller distinguishes empty searches from results without a readable buyout." },
        { kind = "Changed", text = "The beta includes the expanded creature viewer, new journal filters, migration backup, partial loot references, recipe tracking preview and Auction House seller." },
        { kind = "Changed", text = "Built for WoW Forever 1.60.1. Live auction posting is still being verified." },
      } },
    { version = "0.3.1", label = "beta",
      items = {
        { kind = "Fixed", text = "Fixed the empty-quote dead end: Find prices loads missing/stale prices for eligible bag loot (20 item types per pass, serialized and throttled), then hands off to Post next. Empty listings and kept-item reasons stay explicit." },
        { kind = "New", text = "Added vendor, current/last-seen AH quote, suggested listing and after-cut proceeds to item tooltips, including seller rows; no fabricated live prices." },
        { kind = "Changed", text = "Reworked window coordination: one bestiary workspace at a time, compact Auction seller with collapsible rules, automatic placement around native panels/bags, readable scaling, temporary suspension on crowded screens, viewer return navigation, and text-aware row heights. Native layout checks remain pending." },
        { kind = "New", text = "Added the Auction seller: automatic eligibility/price queue, match or 1% undercut, duration/stack/minimum/deposit rules, persistent Keep list, protected tracked/recipe/bookmarked loot, game-click posting and native confirmation handling. Open with /fbc sell or at an Auction House. Live posting validation remains pending." },
        { kind = "New", text = "Added an expanded model viewer and camera settings that adapt when moving between the journal and expanded view." },
        { kind = "New", text = "Added schema validation, a persistent pre-migration backup, guarded backup restore, and read-only handling for newer-format saves." },
        { kind = "Changed", text = "Replaced cycling filters with selectable menus; added zone, level, profession, research, bookmark and tracking filters, plus sorting." },
        { kind = "New", text = "Added a dedicated Loot tab with item icons/tooltips, observed counts, uniquely source-matched personal confirmations, partial prior reference reports, item filters and tracking." },
        { kind = "Changed", text = "Improved repeat/partial loot handling with a bounded source ledger retained across reloads." },
        { kind = "New", text = "Added a Crafting preview for accessible known recipes, ingredient counts from current bags, recipe links and pinned recipe requirements. This part still needs live profession testing." },
        { kind = "New", text = "Added encounter-vicinity map links, bounded recent encounter history, zone research, tracked creatures/items and addon-local mastery badges." },
        { kind = "New", text = "Added clearer observed/restricted/reference labels and client-build provenance." },
        { kind = "New", text = "Included a pilot reference pack with six NPCs and 14 source/item observations from this addon's prior in-game records. These are partial reports, not complete server loot tables; no reference drop chances are included." },
        { kind = "Changed", text = "Increased usable journal space on larger screens and kept a compact height on smaller screens." },
      } },
    { version = "0.2.1",
      items = {
        { kind = "Changed", text = "Replaced the limited portrait zoom with camera-distance zoom over a much wider range." },
        { kind = "New", text = "Added aspect-ratio-aware default framing to give tall creatures and wings more room." },
        { kind = "New", text = "Added Fit, +, and - controls with a relative zoom percentage." },
        { kind = "New", text = "Added right-drag vertical panning and per-creature saved camera distance/pan." },
        { kind = "Changed", text = "Reset model now resets the camera and panning without unnecessarily reloading the creature." },
        { kind = "Changed", text = "Apply the initial framing after the native model finishes loading." },
      } },
    { version = "0.2.0", label = "beta",
      items = {
        { kind = "New", text = "Added native journal tabs for stats, abilities, professions, research, and notes." },
        { kind = "New", text = "Added the draggable minimap book button, tooltip, saved angle, right-click hide, and slash-command restore." },
        { kind = "Fixed", text = "Corrected minimap icon sizing and native border alignment." },
        { kind = "New", text = "Added bookmarks, creature-type and research filters, character kill counts, and level/classification observations." },
        { kind = "New", text = "Added observed successful NPC spell casts, with restricted-value checks and cast deduplication." },
        { kind = "New", text = "Added source-linked skinning observations when the cast and resulting loot are accessible; manual skinning and salvage confirmations remain available." },
        { kind = "Changed", text = "Improved item/source loot aggregation and session deduplication, including multiple slots for the same item." },
        { kind = "New", text = "Added model rotation, zoom, reset, and live-target preview without discovery credit." },
        { kind = "Changed", text = "Preserved existing discoveries and notes through schema migration. Saved journals now select an entry correctly on opening." },
        { kind = "Changed", text = "Bounded temporary caches and added controls for notifications, group kill credit, and window recentering." },
      } },
}
