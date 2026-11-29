# GB Tooltip Manager (`gb-tt_manager`)

> [!NOTE]
> **AI Assistance Disclosure:** Portions of this project—including boilerplate generation, debugging, and documentation—were developed with the assistance of AI tools. All code has been reviewed, tested, and validated by a human maintainer.

A lightweight, library-free World of Warcraft addon that anchors the default game tooltip (`GameTooltip`) to a draggable, saved screen position that supports **Retail**, **Classic Forever**, and **Classic Era**

## Features

- **Draggable fixed tooltip anchor**: Unlock and drag the anchor anywhere on screen; position persists account-wide via `GBTooltipManagerDB`.
- **Automatic inward growth**: Tooltips automatically anchor from the corner matching the anchor's screen quadrant so they grow inward rather than off-screen.
- **Native Blizzard Settings panel**: Configure enable/disable, lock/unlock, and position reset under **Options → AddOns → GB Tooltip Manager**
- **Slash commands**: Quick control from chat without opening settings.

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

## License

This project is licensed under the [MIT License](LICENSE).
