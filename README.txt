========================================
ForeverPrep v2.4.0 — WoW: Forever Addon
========================================

INSTALL / UPGRADE
1. Replace your `World of Warcraft\_forever_\Interface\AddOns\ForeverPrep`
   folder with the `ForeverPrep` folder inside this ZIP.
2. Confirm `ForeverPrep.toc` is directly inside `AddOns\ForeverPrep\`.
3. Launch or /reload WoW: Forever. Your saved presets & profiles live in
   SavedVariables and are NEVER overwritten by addon updates!

WHAT'S NEW IN v2.4.0
- CUSTOM IN-GAME LOGO & BRANDING:
  * Added custom transparent Alchemist's Crest addon icon (`Media\ForeverPrep_64.tga`
    & `ForeverPrep_128.tga`) for the AddOn List, Blizzard Addon Compartment,
    minimap/floating button, HUD drag handles, and `/prep` window header.
- COLLECTABLE MINIMAP BUTTON & FREE-FLOATING PLACEMENT:
  * Bundled standalone `LibDataBroker-1.1` + `LibDBIcon-1.0` so minimap icon
    collectors (OneForAll, HidingBar, MinimapButtonButton, ElvUI) automatically
    detect and collect the ForeverPrep icon.
  * In `/prep` -> `HUD Layout` -> `Addon Icon Button`, choose between:
      - `Minimap` (collectable standard minimap button)
      - `Free-Floating` (drag the crest button anywhere on screen, with
        optional position lock, size stepper, and missing-count corner badge)
      - `Hidden` (use `/prep` or the Blizzard Addon Compartment)
  * Left-Click opens `/prep`, Right-Click toggles HUD Show/Hide, Shift-Click
    syncs your Auctionator shopping list.
- HUD SHOW / HIDE COMMANDS & QUICK TOGGLE:
  * Added `/prep show` and `/prep hide` slash commands (combat-safe).
  * Added a `HUD: On / Off` button right in the `/prep` footer and on
    Right-Click of the ForeverPrep icon.
- "ALCHEMIST'S CREST" VISUAL POLISH PASS:
  * Re-themed `/prep`, Icon Picker, and AH Export popups to match the crest's
    obsidian stone, carved slate cards, antique gold borders, glowing emerald
    ready states, and warm parchment text.
  * Added a branded header with live `Buffs` & `Stock` status pills, zebra-
    striped hover rows, gold-framed zoomed item/buff icons, inline bag stock
    progress bars, and 4 HUD icon border styles (`Gold Crest`, `Clean 1px`,
    `Bold 2px`, `Minimal`) inside `HUD Layout`.

SLASH COMMANDS
  /prep                  Open/close ForeverPrep
  /prep show             Show the out-of-combat HUD
  /prep hide             Hide the out-of-combat HUD
  /prep save             Save current amounts/tweaks to active preset or profile
  /prep preset reset     Revert active preset back to stock defaults
  /prep profile <name>   Load a custom named profile (macro-friendly!)
  /prep profiles         List your custom saved profiles
  /prep check            Push Price Check AH list (all enabled items + mats)
  /prep ah               Sync restock list to Auctionator
  /prep lock             Lock/unlock HUD drag handles
  /prep test             Toggle HUD preview mode
  /prep debug            Dump active player & pet aura names to chat
