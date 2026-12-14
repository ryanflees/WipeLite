<p align="center">
  <strong>English</strong> · <a href="README.zh-CN.md">简体中文</a> · <a href="README.ko.md">한국어</a>
</p>

<p align="center">
  <img src="docs/logo.png" width="460" alt="One More Wipe : Lite">
</p>

<h1 align="center">One More Wipe : Lite</h1>

<p align="center">
  <strong>A minigame add-on for World of Warcraft Forever</strong><br>
  20 dungeons · 9 classes · 50 waves per run
</p>

<p align="center">
  <a href="https://store.steampowered.com/app/1757380/One_More_Wipe/">Wishlist the standalone game One More Wipe on Steam</a>
</p>

<p align="center">
  <a href="https://github.com/ryanflees/WipeLite/archive/refs/heads/main.zip"><strong>Download ZIP</strong></a> ·
  <a href="#installation">Installation</a> ·
  <a href="#how-to-play">How to play</a> ·
  <a href="#commands">Commands</a> ·
  <a href="https://github.com/ryanflees/WipeLite/issues">Report an issue</a>
</p>

<p align="center">
  <img src="docs/screenshots/battle-en.png" width="920" alt="A full raid fights the Bladesmith in Ember Citadel"><br>
  <em>Gameplay preview · Ember Citadel, wave 25 · 20 raiders against the Bladesmith</em>
</p>

Waiting for a queue to pop, a flight to land, or that last raider to log in? Lead a raid of your own.

In **One More Wipe : Lite**, every draft gives you three choices. Do you recruit a Priest to keep your tanks alive, or take another Mage and hope Blizzard comes up in the next draft? Your raiders handle positioning, casting, and combat. Close the window to pause, then choose **Continue** when you're ready to jump back in.

This is the World of Warcraft add-on edition of *One More Wipe*. All battles happen inside the add-on window. Your WoW character stays under your control.

## Installation

**Version v0.5.30** targets the WoW `_forever_` client, interface version `16001`. Other client versions are unverified.

**Game language** follows your WoW client by default. Korean clients use Korean, Chinese clients use Simplified Chinese, and all others use English. To switch at any time, open **Settings → Language**. Your choice is saved and takes effect immediately.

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

Choose **New Game → D01 The Lost Mine → Enter Dungeon**. You start with five classes. Clear all 50 waves to unlock **D02 Frostbone Crypt**, where all nine classes join the recruitment pool.

| Pick a skill or talent | Watch your raid fight |
| :---: | :---: |
| [![Pick a skill or talent](docs/screenshots/draft.png)](docs/screenshots/draft.png) | [![Watch your raid fight](docs/screenshots/combat.png)](docs/screenshots/combat.png) |

*In-game screenshots from an earlier build on the Chinese WoW client. Click either image to enlarge it.*

| When | What happens |
| --- | --- |
| Waves 1–20 | Choose one of three classes each wave to recruit a raider. Your raid holds up to 20 members. |
| After every two wins | Pick one of three skills or talents before the next wave. Class upgrades apply to current and future recruits of that class. |
| Waves 21–50 | Pick one of three existing raiders for a personal stat boost. Hover over a card to highlight that raider in the grid. |
| Wave 25 | Face a boss accompanied by 12 enemies. |
| Wave 50 | Defeat the final boss and two groups of reinforcements to clear the dungeon. |

You have 90 seconds per wave. The raid revives and returns to full health after each win. **There’s no automatic heal or resurrection between groups of enemies in the same wave.** Use **Pause** and **Resume** to take a break, or cycle through 1×, 2×, and 4× combat speed with **Speed**.

After wave 10, choose **Desperate Gamble** (+25% damage, −15% max HP), **Steady Advance** (+25% max HP, −10% damage), or a regular pick. If you take the regular pick, both talents return after wave 20. Once you pick one talent, the other can appear in later random drafts. Together they give the raid +15% damage and +10% max HP.

**Magic Ward I** reduces magic damage taken by the raid by 15%. Once you pick it, **Magic Ward II** can appear in later drafts and raise the total reduction to 30%. Neither card affects physical damage.

### Build your raid

| Role | Available from D01 | Added in D02 and beyond |
| --- | --- | --- |
| Tank | Warrior | Paladin |
| Healer | Priest | — |
| Damage | Mage, Rogue, Hunter | Warlock |
| Healing and damage | — | Shaman, Druid |

After drafting **Rebirth**, each Druid can revive one ally per wave at 50% maximum HP. Druids prioritize tanks, then Priests, then other allies. The second pull does not refresh Rebirth.

When an ally needs healing, each Shaman and Druid has a 50% chance to heal instead of attacking. When everyone is at full health, both classes attack.

Allied health bars match the class colors in the raid grid. Regular enemies have red bars and elites have gold bars. Hover over a class name on the right to inspect its skills and talents, or hover over **Enemies left** to preview the enemy lineup.

Drag the title bar in the menu or during a run to move both windows. They share the same top center across characters and reloads. Near a screen edge, the wider window shifts inward only as far as needed to fit.

**Collapse** hides the battlefield while the current wave continues at the same speed with your sound settings. The bar shows enemies left, then prompts you when a choice is due. Click **Expand** to choose. Pausing manually or closing the window still stops combat. After a clear or a defeat, **Choose a Dungeon** opens the dungeon list with the newly unlocked dungeon selected, or the one you just played if nothing new unlocked.

### Dungeons and saves

Start at D01. **Clear wave 50 to unlock the next dungeon** in order through D20. You can replay unlocked dungeons and preview the bosses of locked ones.

The dungeon preview shows a stat multiplier. An unmodified Frostbolt against a target with no damage reduction deals 34 damage in D01 and 500 in D20. Health, damage, healing, shields and flat upgrades scale together on both sides. Enemy health and attack bonuses stop increasing at D02. The wave 25 boss in D03 has 5% less attack power than the standard value. In D03 through D20, the raid takes 5% less damage on waves 26–50, including the final boss fight. Later dungeons have different enemy lineups and boss abilities.

<p align="center">
  <img src="docs/screenshots/campaign-en.png" width="610" alt="Two cleared dungeons, wave 27 reached in D03 and two locked dungeons"><br>
  <em>Dungeon selector preview · Records and boss abilities</em>
</p>

| Chapter | Dungeons in menu order |
| --- | --- |
| D01–05 · Frontier | The Lost Mine, Frostbone Crypt, Ember Citadel, Altar of the Rift, Blacksail Docks |
| D06–10 · Wilds | Thorncrown Grove, Thundercliff, Red Sand Dungeon, Mistharbor Cells, Duskvine Temple |
| D11–15 · Rival Kings | Goldsworn Abbey, Anvildeep Forge, Crimson Halls, Court of Storms, Frostcrown Keep |
| D16–20 · Long Night | Venomscale Canals, Sunfall Bastion, Ashen Spire, Evernight Rift, Starfall Throne |

**Characters on the same WoW account share unlocks, best waves and one active run on this installation.** Switch characters and choose **Continue** to pick up where you left off. If you log out or reload during combat, the current wave restarts. Starting a new run asks for confirmation before replacing your save.

You can finish an older save in a locked dungeon. Previous clears still count once you clear the preceding dungeons.

**Settings → I'm a casual player** is off by default. Confirm to give the whole raid 30% more damage and 30% more max health. The gnome portrait marks this permanent talent in Raid Talents. It takes no draft slot. This account-wide setting applies when each wave starts.

**Guild chat announcements are on by default.** Each time you beat wave 50, the add-on posts the dungeon number and name once in guild chat, in your selected language. It skips the message if you have no guild or chat is restricted. Turn off **Settings → Announce clears in guild chat** to disable it for all characters on this account.

Settings lets you preview combat sounds and adjust their volume on supported clients. Damage and healing share a default limit of 40 visible numbers. Extra numbers are skipped without affecting combat or totals. Performance tracking starts off. During battle it shows FPS, simulation and UI time per frame, peak update time and the current number count.

## Commands

| Command | Action |
| --- | --- |
| `/wipel` or `/wipelite` | Open or close the add-on window |
| `/wipel settings` | Open settings |
| `/wipel lang auto` | Follow the WoW client language |
| `/wipel lang en` | Switch to English |
| `/wipel lang ko` | Switch to Korean |
| `/wipel lang zh` | Switch to Simplified Chinese |
| `/wipel minimap` | Show or hide the minimap icon |
| `/wipel sound off` | Mute the add-on's combat sounds |
| `/wipel sound on` | Enable the add-on's combat sounds |
| `/wipel sound rebirth` | Preview Rebirth |
| `/wipel sound wrath` | Preview the Druid’s Wrath cast and impact |
| `/wipel sound moon` | Preview the classic Moonfire impact |
| `/wipel sound chainheal` · `/wipel sound mend` | Preview Chain Heal and Prayer of Mending separately |
| `/wipel numbers on` · `/wipel numbers off` | Show or hide floating combat text |
| `/wipel numbers 20` · `/wipel numbers 40` · `/wipel numbers 80` · `/wipel numbers unlimited` | Set the on-screen limit or remove it |
| `/wipel perf` | Toggle battle performance tracking |

If something goes wrong, [open an issue](https://github.com/ryanflees/WipeLite/issues) with your client version, add-on version, dungeon, wave, and steps to reproduce the problem. Remove personal information from screenshots and error messages first.

## Art credits

**[SPUM Free · Soonsoon Pixel Unit Maker](https://github.com/soonsoon2/SPUM)**

Created by [Soonsoon](https://github.com/soonsoon2) · Copyright © 2021 Soonsoon

Thank you to Soonsoon for making SPUM Free available. One More Wipe : Lite uses character parts, equipment, animations, and selected UI graphics from SPUM Free 1.02. The original creator retains the rights to SPUM and its source assets.

## License and third-party notices

- **Code and documentation** are released by Lulucat under the [MIT License](LICENSE). Keep the copyright and license notices when copying or distributing the software.
- **The logo, artwork, character assets, and animation data** have separate rights holders and fall outside the code license. See the [original SPUM Free terms](https://github.com/soonsoon2/SPUM/blob/e8a7de44101baa56cbe1ab64d3d6a778538ee9e6/README.md#license) and the [asset and third-party notices](WipeLite/NOTICE.txt) included with the add-on.
- **World of Warcraft** supplies the native window frames, class and spell icons, and sounds at runtime. One More Wipe : Lite is a free community add-on unaffiliated with and unendorsed by Blizzard Entertainment. Please follow the [WoW User Interface Add-On Development Policy](https://eu.forums.blizzard.com/en/wow/t/wow-user-interface-add-on-development-policy/1642/1).
