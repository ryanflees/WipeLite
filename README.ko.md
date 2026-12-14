<p align="center">
  <a href="README.md">English</a> · <a href="README.zh-CN.md">简体中文</a> · <strong>한국어</strong>
</p>

<p align="center">
  <img src="docs/logo.png" width="460" alt="One More Wipe : Lite">
</p>

<h1 align="center">One More Wipe : Lite</h1>

<p align="center">
  <strong>월드 오브 워크래프트 Forever 서버용 미니게임 애드온</strong><br>
  던전 20개 · 직업 9개 · 한 판에 50웨이브
</p>

<p align="center">
  <a href="https://store.steampowered.com/app/1757380/One_More_Wipe/">Steam에서 독립 게임 One More Wipe를 찜 목록에 추가하기</a>
</p>

<p align="center">
  <a href="https://github.com/ryanflees/WipeLite/archive/refs/heads/main.zip"><strong>애드온 ZIP 다운로드</strong></a> ·
  <a href="#설치-방법">설치 방법</a> ·
  <a href="#게임-방법">게임 방법</a> ·
  <a href="#명령어">명령어</a> ·
  <a href="https://github.com/ryanflees/WipeLite/issues">문제 신고</a>
</p>

<p align="center">
  <img src="docs/screenshots/battle-ko.png" width="920" alt="잿불 성채에서 칼날 대장장이와 싸우는 20인 공격대"><br>
  <em>전투 미리보기 · 잿불 성채 25 웨이브 · 칼날 대장장이에 맞서는 20인 공격대</em>
</p>

던전 입장을 기다리거나 그리핀을 타고 이동하는 동안, 직접 공격대를 이끌어 보세요.

**One More Wipe : Lite**에서는 매번 세 가지 선택지 중 하나를 고릅니다. 탱커를 살리기 위해 사제를 영입할까요? 아니면 다음에 눈보라가 나오길 기대하며 마법사를 한 명 더 뽑을까요? 대원들은 알아서 자리를 잡고 주문을 시전하며 전투를 벌입니다. 창을 닫으면 게임이 일시 정지되고, **이어하기**를 누르면 계속할 수 있습니다.

이 게임은 *One More Wipe*의 월드 오브 워크래프트 애드온 버전입니다. 모든 전투는 애드온 창 안에서만 진행되며, 애드온이 플레이어의 와우 캐릭터를 조작하지 않습니다.

## 설치 방법

**현재 버전 v0.5.6**은 월드 오브 워크래프트 `_forever_` 클라이언트용입니다. 인터페이스 버전은 `16001`이며, 다른 클라이언트에서는 아직 호환성을 확인하지 않았습니다.

**게임 언어**는 기본적으로 WoW 클라이언트를 따릅니다. 한국어 클라이언트에서는 한국어, 중국어 클라이언트에서는 중국어 간체, 그 외에는 영어로 표시됩니다. **설정 → 언어**에서 언제든 변경할 수 있으며, 선택한 언어는 즉시 적용되고 저장됩니다.

1. [ZIP 파일을 다운로드](https://github.com/ryanflees/WipeLite/archive/refs/heads/main.zip)하고 압축을 풉니다.
2. `WipeLite-main` 안에 있는 **`WipeLite` 폴더만** `_forever_/Interface/AddOns/`에 복사합니다.
3. 게임을 실행하거나 재시작한 뒤, 캐릭터 선택 화면의 **애드온** 목록에서 **One More Wipe : Lite**를 활성화합니다.
4. 미니맵 옆의 기사 아이콘을 왼쪽 클릭하거나 대화창에 **`/wipel`**을 입력합니다.

설치가 끝나면 `WipeLite` 폴더 바로 아래에 `WipeLite.toc` 파일이 있어야 합니다.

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

## 게임 방법

**새 게임 → D01 잊힌 광산 → 던전 입장**을 선택하세요. 처음에는 다섯 직업으로 시작합니다. 50개 웨이브를 모두 클리어하면 **D02 서리뼈 지하묘지**가 열리고, 이때부터 아홉 직업을 모두 영입할 수 있습니다.

| 기술 또는 특성 선택 | 공격대 자동 전투 |
| :---: | :---: |
| [![기술 또는 특성 선택](docs/screenshots/draft.png)](docs/screenshots/draft.png) | [![공격대 자동 전투](docs/screenshots/combat.png)](docs/screenshots/combat.png) |

*이전 버전의 중국어 WoW 클라이언트에서 촬영한 화면입니다. 이미지를 클릭하면 크게 볼 수 있습니다.*

| 시점 | 진행 방식 |
| --- | --- |
| 1~20웨이브 | 웨이브마다 세 직업 중 하나를 골라 대원 한 명을 영입합니다. 공격대는 최대 20명입니다. |
| 2웨이브를 클리어할 때마다 | 다음 전투 전에 기술이나 특성 세 가지 중 하나를 추가로 고릅니다. 직업별 강화 효과는 나중에 영입하는 같은 직업의 대원에게도 적용됩니다. |
| 21~50웨이브 | 기존 대원 세 명 중 한 명의 능력치를 강화합니다. 카드에 마우스를 올리면 공격대 창에서 해당 대원의 칸이 강조됩니다. |
| 25웨이브 | 부하 12명과 함께 등장하는 중간 보스를 상대합니다. |
| 50웨이브 | 최종 보스와 두 차례에 걸쳐 합류하는 호위병을 모두 쓰러뜨리면 던전을 클리어합니다. |

웨이브당 제한 시간은 90초입니다. 한 웨이브를 클리어하면 쓰러진 대원들이 부활하고 전원의 생명력이 가득 찹니다. **같은 웨이브 안에서 다음 무리가 나오기 전에는 자동 회복이나 부활이 없습니다.** 전투 중에는 **일시 정지** 또는 **계속**을 누르거나 **배속** 버튼으로 1배속, 2배속, 4배속을 전환할 수 있습니다.

공격대가 전멸하거나 시간이 초과되면 결과 아래의 **메인 메뉴** 버튼을 누르세요.

### 공격대 구성

| 역할 | D01부터 선택 가능 | D02부터 추가 |
| --- | --- | --- |
| 방어 담당 | 전사 | 성기사 |
| 치유 담당 | 사제 | — |
| 공격 담당 | 마법사, 도적, 사냥꾼 | 흑마법사 |
| 치유와 공격 | — | 주술사, 드루이드 |

치유가 필요한 아군이 있으면 주술사와 드루이드는 각각 50% 확률로 치유 주문을 사용합니다. 모두의 생명력이 가득 차 있으면 공격합니다. 오른쪽 직업 이름에 마우스를 올리면 선택한 기술과 특성을, **남은 적 수**에 마우스를 올리면 적 구성을 확인할 수 있습니다.

### 던전과 저장 방식

D01부터 D20까지 **각 던전의 50번째 웨이브를 클리어하면 다음 던전이 열립니다.** 열린 던전은 다시 플레이할 수 있고, 잠긴 던전의 우두머리와 기술도 미리 볼 수 있습니다.

<p align="center">
  <img src="docs/screenshots/campaign-ko.png" width="610" alt="첫 두 던전 완료, 세 번째 던전 27 웨이브 기록, 나머지 두 던전 잠김"><br>
  <em>던전 선택 미리보기 · 최고 기록과 우두머리 기술</em>
</p>

| 장 | 메뉴에 표시되는 순서 |
| --- | --- |
| D01~05 · 변경의 불길 | 잊힌 광산, 서리뼈 지하묘지, 잿불 성채, 균열의 제단, 검은돛 조선소 |
| D06~10 · 황야의 유적 | 가시관 숲, 천둥 절벽, 붉은 모래 감옥, 안개항의 수몰 감옥, 황혼덩굴 사원 |
| D11~15 · 왕들의 전쟁 | 황금 맹세 수도원, 모루심연 용광로, 진홍빛 회랑, 폭풍의 궁정, 서리왕관 요새 |
| D16~20 · 긴 밤의 끝 | 독비늘 수로, 석양의 보루, 잿빛 첨탑, 영원한 밤의 협곡, 별이 잠든 왕좌 |

**같은 PC의 동일한 WoW 설치 환경에서 같은 계정의 모든 캐릭터가 던전 잠금 해제 상태, 최고 웨이브 기록, 진행 중인 게임 한 개를 공유합니다.** 캐릭터를 바꾼 뒤 **이어하기**를 누르세요. 전투 중 로그아웃하거나 UI를 다시 불러오면 해당 웨이브의 처음부터 다시 시작합니다. 새 게임을 시작하면 기존 저장 내용을 덮어쓸지 먼저 묻습니다.

이전 버전에서 시작한 게임은 잠긴 던전에서도 이어갈 수 있습니다. 기존 클리어 기록은 보존되며, 앞선 던전을 순서대로 완료하면 자동으로 반영됩니다.

설정에서 전투 효과음을 미리 들을 수 있으며, 지원하는 클라이언트에서는 애드온 음량도 조절할 수 있습니다. 피해량과 치유량은 기본적으로 합쳐서 한 번에 최대 40개까지 표시됩니다. 한도를 초과해도 전투 결과와 통계는 그대로 유지됩니다. 성능 통계는 기본적으로 꺼져 있습니다. 켜면 전투 중 FPS, 프레임당 전투 및 UI 처리 시간, 최대 업데이트 시간과 현재 표시 중인 숫자 개수를 확인할 수 있습니다.

## 명령어

| 명령어 | 기능 |
| --- | --- |
| `/wipel` 또는 `/wipelite` | 애드온 창 열기 또는 닫기 |
| `/wipel settings` | 설정 열기 |
| `/wipel lang auto` | WoW 클라이언트 언어 사용 |
| `/wipel lang en` | 영어로 변경 |
| `/wipel lang ko` | 한국어로 변경 |
| `/wipel lang zh` | 중국어 간체로 변경 |
| `/wipel minimap` | 미니맵 버튼 표시 또는 숨기기 |
| `/wipel sound off` | 애드온 전투 효과음 끄기 |
| `/wipel sound on` | 애드온 전투 효과음 켜기 |
| `/wipel numbers on` · `/wipel numbers off` | 전투 숫자 표시 또는 숨기기 |
| `/wipel numbers 20` · `/wipel numbers 40` · `/wipel numbers 80` · `/wipel numbers unlimited` | 표시 한도 설정 또는 해제 |
| `/wipel perf` | 전투 성능 통계 켜기 또는 끄기 |

문제가 생기면 [GitHub 이슈](https://github.com/ryanflees/WipeLite/issues)에 클라이언트와 애드온 버전, 던전 이름, 웨이브 번호, 문제가 발생한 과정을 적어 주세요. 스크린샷이나 오류 메시지에서 개인정보를 먼저 지워 주세요.

## 아트 크레딧

**[SPUM Free · Soonsoon Pixel Unit Maker](https://github.com/soonsoon2/SPUM)**

제작자 [Soonsoon](https://github.com/soonsoon2) · Copyright © 2021 Soonsoon

SPUM 무료 버전을 공개해 주신 Soonsoon 님께 감사드립니다. One More Wipe : Lite는 SPUM Free 1.02의 캐릭터 부품, 장비, 애니메이션 및 일부 UI 그래픽을 사용합니다. SPUM과 원본 리소스에 대한 권리는 원작자에게 있습니다.

## 라이선스 및 제3자 권리 고지

- **코드와 문서**는 Lulucat이 [MIT 라이선스](LICENSE)로 공개합니다. 복사하거나 배포할 때 저작권 고지와 라이선스 전문을 함께 제공해 주세요.
- **로고, 게임 아트, 캐릭터 및 애니메이션 데이터**에는 각각 별도의 권리자가 있으며 코드의 MIT 라이선스가 적용되지 않습니다. [SPUM Free 원본 이용 조건](https://github.com/soonsoon2/SPUM/blob/e8a7de44101baa56cbe1ab64d3d6a778538ee9e6/README.md#license)과 애드온에 포함된 [리소스 및 제3자 권리 고지](WipeLite/NOTICE.txt)를 확인해 주세요.
- **월드 오브 워크래프트**의 기본 창, 직업 및 기술 아이콘, 효과음은 게임 클라이언트에서 불러옵니다. One More Wipe : Lite는 Blizzard Entertainment와 제휴 관계가 없으며 공식 인증을 받지 않은 무료 커뮤니티 애드온입니다. [월드 오브 워크래프트 애드온 개발 정책](https://eu.forums.blizzard.com/en/wow/t/wow-user-interface-add-on-development-policy/1642/1)을 준수해 주세요.
