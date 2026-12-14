<p align="center">
  <strong>English</strong> · <a href="README.zh-CN.md">简体中文</a> · <a href="README.ko.md">한국어</a>
</p>

<p align="center">
  <img src="docs/logo.png" width="460" alt="One More Wipe : Lite">
</p>

<h1 align="center">One More Wipe : Lite</h1>

<p align="center">
  A pixel-art raid auto battler for World of Warcraft<br>
  <strong>20 dungeons · 9 classes · 50 waves per run</strong>
</p>

<p align="center">
  Enjoy leading a raid in Lite? Explore the standalone game on Steam.<br>
  <a href="https://store.steampowered.com/app/1757380/One_More_Wipe/"><strong>View One More Wipe on Steam and add it to your wishlist</strong></a>
</p>

<p align="center">
  <a href="https://github.com/ryanflees/WipeLite/archive/refs/heads/main.zip"><strong>Download ZIP</strong></a> ·
  <a href="#installation">Installation</a> ·
  <a href="#how-to-play">How to play</a> ·
  <a href="#commands">Commands</a> ·
  <a href="https://github.com/ryanflees/WipeLite/issues">Report an issue</a>
</p>

Waiting for a queue to pop, a flight to land, or that last raider to log in? Lead a raid of your own.

In **One More Wipe : Lite**, every draft gives you three choices. Do you recruit a Priest to keep your tanks alive, or take another Mage and hope Blizzard comes up in the next draft? Your raiders handle positioning, casting, and combat. Close the window to pause, then choose **继续游戏** (Continue) when you're ready to jump back in.

This is the World of Warcraft add-on edition of *One More Wipe*. All battles happen inside the add-on window. Your WoW character stays under your control.

## Installation

**Version v0.5.1** targets the WoW `_forever_` client, interface version `16001`. Other client versions are unverified. **The in-game interface is in Simplified Chinese.** This guide includes the Chinese labels you'll see in the menus.

1. [Download the ZIP](https://github.com/ryanflees/WipeLite/archive/refs/heads/main.zip) and extract it.
2. Open `WipeLite-main` and copy only the **`WipeLite` folder** into `_forever_/Interface/AddOns/`.
3. Start or restart WoW. On the character selection screen, open **AddOns** and enable **One More Wipe : Lite**.
4. Left-click the knight icon next to the minimap or type **`/wipel`** in chat.

Check that `WipeLite.toc` sits directly inside the add-on folder.

```text
_forever_/
└── Interface/
    └── AddOns/
        └── WipeLite/
            ├── WipeLite.toc
            ├── Main.lua
            ├── Media/
            └── …
```

## How to play

Choose **开始新游戏** (New Game), select a dungeon, then click **进入副本** (Enter Dungeon). Start with **D01 失落矿坑** (The Lost Mine) for a five-class roster. To try all nine classes, go straight to **D02 霜骨墓窟** (Frostbone Crypt).

| When | What happens |
| --- | --- |
| Waves 1–20 | Choose one of three classes each wave to recruit a raider. Your raid holds up to 20 members. |
| After every two wins | Pick one of three skills or talents before the next wave. Class upgrades apply to current and future recruits of that class. |
| Waves 21–50 | Pick one of three existing raiders for a personal stat boost. Hover over a card to highlight that raider in the grid. |
| Wave 25 | Face a boss accompanied by 12 enemies. |
| Wave 50 | Defeat the final boss and two groups of reinforcements to clear the dungeon. |

You have 90 seconds per wave. The raid revives and returns to full health after each win. **There’s no automatic heal or resurrection between groups of enemies in the same wave.** Use **暂停** (Pause) and **继续** (Resume) to take a break, or cycle through 1×, 2×, and 4× combat speed with **倍速**.

### Build your raid

| Role | Available from D01 | Added in D02 and beyond |
| --- | --- | --- |
| Tank | Warrior 战士 | Paladin 圣骑士 |
| Healer | Priest 牧师 | — |
| Damage | Mage 法师, Rogue 盗贼, Hunter 猎人 | Warlock 术士 |
| Healing and damage | — | Shaman 萨满, Druid 德鲁伊 |

When an ally needs healing, each Shaman and Druid has a 50% chance to heal instead of attacking. When everyone is at full health, both classes attack. Hover over a class name on the right to inspect its skills and talents, or hover over **本波剩余** (Enemies left) to preview the enemy lineup.

### Dungeons and saves

Use the dungeon numbers to match the English names below to the in-game list.

| Chapter | Dungeons in menu order |
| --- | --- |
| D01–05 · 边境烽烟 | The Lost Mine, Frostbone Crypt, Ember Citadel, Altar of the Rift, Blacksail Docks |
| D06–10 · 荒野遗迹 | Thorncrown Grove, Thundercliff, Red Sand Dungeon, Sunken Cells of Mistharbor, Duskvine Temple |
| D11–15 · 诸王之争 | Goldsworn Abbey, Anvildeep Forge, Crimson Halls, Court of Storms, Frostcrown Keep |
| D16–20 · 长夜终局 | Venomscale Waterways, Sunfall Bastion, Ashen Spire, Evernight Rift, Throne of the Fallen Star |

Each dungeon tracks the highest wave you've cleared. **All dungeons share one active save.** Starting another run prompts you to confirm before replacing it. If you reload the UI or log back in during a fight, the unfinished wave restarts from the beginning.

## Commands

| Command | Action |
| --- | --- |
| `/wipel` or `/wipelite` | Open or close the add-on window |
| `/wipel settings` | Open settings |
| `/wipel minimap` | Show or hide the minimap icon |
| `/wipel sound off` | Mute the add-on's combat sounds |
| `/wipel sound on` | Enable the add-on's combat sounds |

If something goes wrong, [open an issue](https://github.com/ryanflees/WipeLite/issues) with your client version, add-on version, dungeon, wave, and steps to reproduce the problem. Remove personal information from screenshots and error messages first.

## Art credits

**[SPUM Free · Soonsoon Pixel Unit Maker](https://github.com/soonsoon2/SPUM)**

Created by [Soonsoon](https://github.com/soonsoon2) · Copyright © 2021 Soonsoon

Thank you to Soonsoon for making SPUM Free available. One More Wipe : Lite uses character parts, equipment, animations, and selected UI graphics from SPUM Free 1.02. The original creator retains the rights to SPUM and its source assets.

## License and third-party notices

- **Code and documentation** are released by Lulucat under the [MIT License](LICENSE). Keep the copyright and license notices when copying or distributing the software.
- **The logo, artwork, character assets, and animation data** have separate rights holders and fall outside the code license. See the [original SPUM Free terms](https://github.com/soonsoon2/SPUM/blob/e8a7de44101baa56cbe1ab64d3d6a778538ee9e6/README.md#license) and the [asset and third-party notices](WipeLite/NOTICE.txt) included with the add-on.
- **World of Warcraft** supplies the native window frames, class and spell icons, and sounds at runtime. One More Wipe : Lite is a free community add-on unaffiliated with and unendorsed by Blizzard Entertainment. Please follow the [WoW User Interface Add-On Development Policy](https://eu.forums.blizzard.com/en/wow/t/wow-user-interface-add-on-development-policy/1642/1).
