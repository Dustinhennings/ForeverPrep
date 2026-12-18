========================================
ForeverPrep v2.3.0 — WoW: Forever Addon
========================================

INSTALL / UPGRADE
1. Replace your `World of Warcraft\_forever_\Interface\AddOns\ForeverPrep`
   folder with the `ForeverPrep` folder inside this ZIP.
2. Confirm `ForeverPrep.toc` is directly inside `AddOns\ForeverPrep\`.
3. Launch or /reload WoW: Forever. Your saved presets & profiles live in
   SavedVariables and are NEVER overwritten by addon updates!

WHAT'S NEW IN v2.3.0
- BUILT-IN HUNTER FARMING PRESET: `DM Tribute Run (Farm)`
  * Select `Hunter` -> `DM Tribute Run (Farm)` -> `Load Stock`.
  * Pre-configured for solo Dire Maul North Tribute farming:
      - Aspect of the Hawk (solo comp: no raid buff nags)
      - Elixir of the Mongoose
      - Greater Mageblood Elixir
      - Elixir of Sages
      - Lesser Mana Oil (Main-Hand)
      - Kreeg's Stout Beatdown (flagged as DM Tribute Vendor)
      - Greater Mana Potion (newly added to catalog & Recipes.lua!)
- UPGRADE-SAFE PRESET SAVING (`presetOverrides` vs Stock Blueprints):
  * Stock presets in `Data.lua` stay read-only so future addon updates can
    add new presets or fix recipes without EVER wiping your personal tweaks.
  * Load ANY stock preset, dial in your preferred bag counts or swap items,
    and click `Save Preset` (or `/prep save`) — your custom version is saved
    to `ForeverPrepCharDB.presetOverrides` on your character.
  * Next time you pick that preset, ForeverPrep automatically loads your
    saved version (`Load Saved`) and marks it with a green `*` / `[Saved]`.
  * Click `Reset Stock` anytime to revert a single preset back to the latest
    stock blueprint from the addon without touching your other saved presets
    or custom named profiles (`Save As...`).

SLASH COMMANDS
  /prep                  Open/close ForeverPrep
  /prep save             Save current amounts/tweaks to active preset or profile
  /prep preset reset     Revert active preset back to stock defaults
  /prep profile <name>   Load a custom named profile (macro-friendly!)
  /prep profiles         List your custom saved profiles
  /prep check            Push Price Check AH list (all enabled items + mats)
  /prep ah               Sync restock list to Auctionator
  /prep lock             Lock/unlock HUD drag handles
  /prep test             Toggle HUD preview mode
  /prep debug            Dump active player & pet aura names to chat
