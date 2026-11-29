# GB Tooltip Manager (`gb-tt_manager`)

> [!NOTE]
> **AI Assistance Disclosure:** Portions of this project—including boilerplate generation, debugging, and documentation—were developed with the assistance of AI tools. All code has been reviewed, tested, and validated by a human maintainer.

A lightweight, library-free World of Warcraft addon that anchors the default game tooltip (`GameTooltip`) to a draggable, saved screen position.

Supports **Retail**, **Classic Forever (`_forever_`)**, and **Classic Era (`_classic_era_`)** using a single multi-interface `.toc` and Blizzard's native APIs (`hooksecurefunc`, `Settings` API with legacy `InterfaceOptions` fallback, and `SavedVariables`).

## Features

- **Draggable fixed tooltip anchor**: Unlock and drag the anchor anywhere on screen; position persists account-wide via `GBTooltipManagerDB`.
- **Automatic inward growth**: Tooltips automatically anchor from the corner matching the anchor's screen quadrant so they grow inward rather than off-screen.
- **Native Blizzard Settings panel**: Configure enable/disable, lock/unlock, and position reset under **Options → AddOns → GB Tooltip Manager** (pure Lua, no Ace3 or external libraries).
- **Slash commands**: Quick control from chat without opening settings.
- **Taint-safe**: Uses `hooksecurefunc("GameTooltip_SetDefaultAnchor", ...)` without overwriting Blizzard globals.

## Installation

Copy (or symlink) this repository into your WoW `Interface/AddOns` directory as `gb-tt_manager` (the folder name must match `gb-tt_manager.toc`):

- **Retail**: `<WoW>/_retail_/Interface/AddOns/gb-tt_manager`
- **Classic Forever**: `<WoW>/_forever_/Interface/AddOns/gb-tt_manager`
- **Classic Era**: `<WoW>/_classic_era_/Interface/AddOns/gb-tt_manager`

Example symlink on Windows (PowerShell):

```powershell
New-Item -ItemType SymbolicLink -Path "C:\Program Files (x86)\World of Warcraft\_retail_\Interface\AddOns\gb-tt_manager" -Target "<path-to-repo>"
```

## Usage

### Blizzard Settings Panel
Open **Game Menu (Esc) → Options → AddOns → GB Tooltip Manager** (or run `/gbtt`):

- **Enable custom tooltip anchor**: Toggle overriding the default Blizzard tooltip anchor.
- **Lock tooltip anchor** / **Unlock Anchor**: Show or hide the draggable anchor frame.
- **Reset Position**: Restore the anchor to its default bottom-right position (`BOTTOMRIGHT (-100, 140)`).

While unlocked:
- **Left-drag** the anchor box to move it.
- **Hover** over the anchor box to preview how `GameTooltip` anchors to it.
- **Right-click** the anchor box to lock and hide it.

### Slash Commands

| Command | Action |
| --- | --- |
| `/gbtt` or `/gbtooltip` | Open the Blizzard Settings panel |
| `/gbtt unlock` | Unlock and show the draggable tooltip anchor |
| `/gbtt lock` | Lock and hide the tooltip anchor |
| `/gbtt toggle` | Toggle anchor lock state |
| `/gbtt reset` | Reset anchor to default position |
| `/gbtt help` | Print available commands |

## In-Game Testing Checklist

Test in both **Retail** and **Classic Era**:

1. **Addon Load**: Log in and verify **GB Tooltip Manager** is enabled in the AddOns list without Lua errors (enable errors with `/console scriptErrors 1`).
2. **Unlock & Drag**: Run `/gbtt unlock`, verify the green-bordered anchor appears, hover it to confirm the preview tooltip attaches cleanly, and drag it to each quadrant of the screen (top-left, top-right, bottom-left, bottom-right).
3. **Tooltip Anchoring**: Hover over units, action bar spells, and bag items—verify `GameTooltip` appears at the anchor and grows inward toward the center of the screen.
4. **Lock & Persistence**: Right-click the anchor (or run `/gbtt lock`) to hide it, then run `/reload` and confirm the saved position and lock state persist.
5. **Settings Panel**: Run `/gbtt` (and also navigate manually via **Esc → Options → AddOns → GB Tooltip Manager**). Verify:
   - Unchecking **Enable custom tooltip anchor** restores default Blizzard tooltip placement.
   - Re-checking it re-applies the saved anchor.
   - **Lock tooltip anchor** / **Unlock Anchor** stays synchronized with `/gbtt lock` and `/gbtt unlock`.
   - **Reset Position** moves the anchor back to `BOTTOMRIGHT (-100, 140)` and updates the position display.
6. **Combat Safety**: Enter combat, hover units/spells to confirm no taint or `ADDON_ACTION_BLOCKED` errors occur, and run `/gbtt` to verify it cleanly notifies that settings cannot be opened in combat.

## Project Structure

- `gb-tt_manager.toc` — Addon metadata, multi-version `Interface` list (Retail, Classic Forever, and Classic Era), and `SavedVariables` declaration.
- `Core.lua` — Shared addon namespace (`ns`), `SavedVariables` initialization/defaults, and slash command registration.
- `Anchor.lua` — Draggable anchor frame, position persistence/sanitization, and `GameTooltip_SetDefaultAnchor` secure hook.
- `Options.lua` — Native Blizzard Settings panel (with legacy `InterfaceOptions` fallback).
