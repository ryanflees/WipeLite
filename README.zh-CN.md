<p align="center">
  <a href="README.md">English</a> · <strong>简体中文</strong> · <a href="README.ko.md">한국어</a>
</p>

<p align="center">
  <img src="docs/logo.png" width="460" alt="One More Wipe : Lite">
</p>

<h1 align="center">One More Wipe : Lite</h1>

<p align="center">
  <strong>魔兽世界永恒服小游戏插件</strong><br>
  20 个地下城 · 9 个职业 · 每局 50 波
</p>

<p align="center">
  <a href="https://store.steampowered.com/app/1757380/One_More_Wipe/">在 Steam 上将独立游戏《One More Wipe》加入愿望单</a>
</p>

<p align="center">
  <a href="https://github.com/ryanflees/WipeLite/archive/refs/heads/main.zip"><strong>下载插件 ZIP</strong></a> ·
  <a href="#安装">安装</a> ·
  <a href="#怎么玩">怎么玩</a> ·
  <a href="#常用命令">常用命令</a> ·
  <a href="https://github.com/ryanflees/WipeLite/issues">反馈问题</a>
</p>

<p align="center">
  <img src="docs/screenshots/battle-zh.png" width="920" alt="20 人团队在烬火堡垒对战铸刃者"><br>
  <em>战斗预览 · 烬火堡垒第 25 波 · 20 人团队迎战铸刃者</em>
</p>

排本、坐飞机，或是等最后一个团员上线时，不妨先自己带一团。

在 **One More Wipe : Lite** 里，你每次只做一道三选一。队伍缺治疗，要招一名牧师，还是再招一名法师，赌下一次能抽到暴风雪？队员会自动站位、施法和战斗。关掉窗口就能暂停，回来点「继续游戏」接着打。

这是 *One More Wipe* 的魔兽世界插件版。战斗全部发生在插件窗口内，不会控制你的魔兽角色。

## 安装

**当前版本 v0.5.30** 适配魔兽世界 `_forever_` 客户端，接口号 `16001`。其他客户端版本尚未验证。

**界面语言**默认跟随魔兽客户端。中文客户端使用简体中文，韩语客户端使用韩语，其他客户端使用英语。可随时在「设置 → 语言」中切换，选择会保存并立即生效。

1. [下载 ZIP](https://github.com/ryanflees/WipeLite/archive/refs/heads/main.zip) 并解压。
2. 打开 `WipeLite-main`，只把里面的 **`WipeLite` 文件夹**复制到 `_forever_/Interface/AddOns/`。
3. 启动或重启客户端，在角色选择页的插件列表中启用 **One More Wipe : Lite**。
4. 左键点击小地图旁的骑士按钮，或在聊天框输入 **`/wipel`**。

安装后，`WipeLite.toc` 应当就在插件文件夹的第一层。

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

## 怎么玩

选择「开始新游戏」→「D01 失落矿坑」→「进入副本」。第一关可以招募 5 个职业。打通 50 波后解锁 **D02 霜骨墓窟**，从这一关起可以招募全部 9 个职业。

| 三选一技能与天赋 | 观看团队自动战斗 |
| :---: | :---: |
| [![三选一技能与天赋](docs/screenshots/draft.png)](docs/screenshots/draft.png) | [![观看团队自动战斗](docs/screenshots/combat.png)](docs/screenshots/combat.png) |

*上图为早期版本的魔兽客户端实机截图，点击可查看大图。*

| 时机 | 你来决定 |
| --- | --- |
| 第 1～20 波 | 每波从三个职业中招募一人，最多 20 人。 |
| 每通过 2 波 | 额外抽一次技能或天赋，三选一。职业技能由现有和后来入团的同职业队员共享。 |
| 第 21～50 波 | 从三名现有队员中选一人强化。悬停卡牌会高亮对应的团队格。 |
| 第 25 波 | 迎战带着 12 名手下的首领。 |
| 第 50 波 | 击败最终首领和两批亲卫，完成本局。 |

每波限时 90 秒。整波获胜后全团恢复，**同一波的两批敌人之间不会回血或复活**。战斗时可以暂停，或切换 1、2、4 倍速。

通过第 10 波后，可选**孤注一掷**（伤害 +25%，最大生命 −15%）、**稳扎稳打**（最大生命 +25%，伤害 −10%）或一个常规选项。若选常规选项，通过第 20 波后还有一次机会。选中其中一张天赋后，另一张有机会在后续三选一中出现。集齐两张后，全团伤害净增 15%，最大生命净增 10%。

**魔法屏障 I** 使全团受到的魔法伤害降低 15%。选中后，后续三选一才有机会出现 **魔法屏障 II**，将魔法减伤提升至 30%。两张牌都不影响物理伤害。

### 组建团队

| 职责 | D1 初始职业 | D2 起新增职业 |
| --- | --- | --- |
| 坦克 | 战士 | 圣骑士 |
| 治疗 | 牧师 | — |
| 输出 | 法师、盗贼、猎人 | 术士 |
| 治疗兼输出 | — | 萨满、德鲁伊 |

选到**复生**后，每名德鲁伊每波能战复一名队友，恢复目标 50% 最大生命值。优先救坦克，其次牧师，再到其他队友。同一波的第二批怪物进场时不会刷新次数。

有队员需要治疗时，萨满和德鲁伊各自有一半概率选择治疗。全团满血时，两者都会进攻。

队员头顶血条与团队格子的职业色一致，普通敌人为红色，精英为金色。悬停右侧职业名可查看已选技能和天赋，悬停「本波剩余」可查看敌方阵容。

拖动主菜单或战斗窗口的标题栏可以同时调整两个窗口的位置。切换时标题栏中点对齐，重载和切换角色后仍保留位置。靠近屏幕边缘时，较宽的窗口会临时向内挪动，以便完整显示。

点击标题栏的**折叠**收起战场，战斗按原倍速继续，音效沿用当前设置。标题栏显示剩余敌人数，轮到三选一时会提示你。点击**展开**即可选牌。手动暂停或关闭窗口仍会暂停战斗。通关或失败后，点击**选择地下城**直接回到副本列表。若解锁了新副本，默认选中它，否则选中刚结束的副本。

### 地下城与存档

**每打通一个地下城的 50 波，就会解锁下一个地下城**，从 D01 一路挑战到 D20。已解锁的关卡可以重玩，未解锁的关卡可以提前查看首领和技能。

选关时可以查看数值倍率。对没有减伤的目标，未强化的寒冰箭在 D01 打出 34 点伤害，到 D20 能打出 500 点。双方的生命、伤害、治疗、护盾和固定数值强化按同一倍率成长。从 D02 起，怪物和首领的额外生命与攻击加成固定在 D02 水平。D03 第 25 波的铸刃者额外降低 5% 攻击力。D03～D20 的第 26～50 波，全团受到的伤害降低 5%，包括最终首领战。后续地下城各有不同的敌人组合和首领技能。

<p align="center">
  <img src="docs/screenshots/campaign-zh.png" width="610" alt="前两关已通关，第三关最高 27 波，后两关仍锁定"><br>
  <em>选关预览 · 最高波次与首领技能</em>
</p>

| 章节 | 地下城 |
| --- | --- |
| 边境烽烟 | 失落矿坑、霜骨墓窟、烬火堡垒、裂隙祭坛、黑帆船坞 |
| 荒野遗迹 | 棘冠林地、雷鸣断崖、赤砂地牢、雾港沉牢、暮藤神殿 |
| 诸王之争 | 金誓修院、铁砧深炉、猩红回廊、风暴王庭、寒冕禁城 |
| 长夜终局 | 毒鳞水道、残阳战垒、灰烬尖塔、永夜裂谷、沉星王座 |

**同一客户端、同一魔兽账号下的所有角色共享解锁进度、各关最高波次和一个进行中的存档。** 换角色后点击「继续游戏」即可接着玩。战斗中退出或重载界面会从当前波开头重打。另开一局前会提示确认覆盖。

旧版存档即使在尚未解锁的关卡，也能继续。以前的通关记录会保留，补齐前置关卡后自动计入解锁进度。

**设置 → 我是休闲玩家** 默认关闭。确认开启后，全团伤害和最大生命值各提高 30%。全团天赋栏会显示侏儒头像，这项常驻天赋不占用三选一名额。设置由账号共享，每波开战时生效。

**公会通报默认开启。** 每次打赢第 50 波后，插件会用当前界面语言在公会频道通报一次，包含副本编号和名称。没有公会或聊天受限时跳过。可在「设置 → 通关后向公会通报」关闭，账号内各角色共用此设置。

在设置中可以试听战斗音效，客户端支持时还可调节插件音量。伤害和治疗数字默认合计最多显示 40 个。超出上限只省略显示，不影响战斗和统计。性能统计默认关闭，开启后在战斗中显示帧率、每帧战斗和界面耗时、更新耗时峰值以及当前飘字数。

## 常用命令

| 命令 | 功能 |
| --- | --- |
| `/wipel` 或 `/wipelite` | 打开或关闭插件窗口 |
| `/wipel settings` | 打开设置 |
| `/wipel lang auto` | 跟随魔兽客户端语言 |
| `/wipel lang en` | 切换为英语 |
| `/wipel lang ko` | 切换为韩语 |
| `/wipel lang zh` | 切换为简体中文 |
| `/wipel minimap` | 显示或隐藏小地图按钮 |
| `/wipel sound off` | 关闭插件战斗音效 |
| `/wipel sound on` | 恢复插件战斗音效 |
| `/wipel sound rebirth` | 试听复生音效 |
| `/wipel sound wrath` | 连续试听德鲁伊愤怒的施放和命中音效 |
| `/wipel sound moon` | 试听经典月火术命中音效 |
| `/wipel sound chainheal` · `/wipel sound mend` | 分别试听萨满治疗链和牧师愈合祷言的弹跳音效 |
| `/wipel numbers on` · `/wipel numbers off` | 显示或隐藏战斗数字 |
| `/wipel numbers 20` · `/wipel numbers 40` · `/wipel numbers 80` · `/wipel numbers unlimited` | 设置同屏上限或取消限制 |
| `/wipel perf` | 切换战斗性能统计 |

遇到问题时，欢迎[提交 Issue](https://github.com/ryanflees/WipeLite/issues)。请附上客户端版本、插件版本、地下城、波次和复现步骤。截图或报错内容请先隐去个人信息。

## 美术致谢 · Credits

**[SPUM Free · Soonsoon Pixel Unit Maker](https://github.com/soonsoon2/SPUM)**

作者 [Soonsoon](https://github.com/soonsoon2) · Copyright © 2021 Soonsoon

感谢 Soonsoon 公开 SPUM 免费版。One More Wipe : Lite 的像素角色使用原版 Free 1.02 的人物部件、装备和动画制作，部分界面图形也来自该版本。SPUM 及其原始素材的权利归原作者所有。

Character art, animations and selected UI graphics are based on [SPUM Free by Soonsoon](https://github.com/soonsoon2/SPUM).

## 许可与第三方声明

- **代码和文档**由 Lulucat 以 [MIT 许可证](LICENSE) 发布。复制或分发时请保留版权声明和许可文本。
- **Logo、游戏美术、角色及动画数据**有各自的权利归属，不随代码采用 MIT 许可。详见 [SPUM Free 原版许可](https://github.com/soonsoon2/SPUM/blob/e8a7de44101baa56cbe1ab64d3d6a778538ee9e6/README.md#license) 和随插件分发的[素材与第三方声明](WipeLite/NOTICE.txt)。
- **魔兽世界**的原生窗口、职业和技能图标、音效由客户端提供。One More Wipe : Lite 是免费的非官方社区插件，与 Blizzard Entertainment 无隶属或背书关系。请遵守[魔兽世界插件开发政策](https://eu.forums.blizzard.com/en/wow/t/wow-user-interface-add-on-development-policy/1642/1)。
