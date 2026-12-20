# PLAN: BRAINROT TYCOON

Stan na 2026-12-19. Na podstawie researchu: gatunek tycoon w Fortnite, katalog postaci brainrot, możliwości techniczne UEFN/Verse.
Każdy etap: **cel → zadania → „zrobione gdy” → prompt startowy** (po angielsku, dla mnie; wystarczy napisać „zrób etap X”).

---

## 0. Wnioski z researchu

### 0.1 Rynek (Fortnite Discover 2025–2026)
- Brainrot-tycoony to **żyła złota, ale z ostrym podziałem**: kilka dopracowanych map (np. *Steal the Brainrot*, *Go Up for Brainrots*,
  *Star Wars Droid Tycoon*) miało **15–35 tys. graczy naraz** i było w top 10 Creative; **dziesiątki tanich klonów mają < 200 graczy dziennie**.
- *Droid Tycoon* był na szczycie **bez PvP i bez kradzieży** → kradzież nie jest konieczna do sukcesu.
- Epic rankuje Discover po **zaangażowaniu**: czas gry, % graczy, którzy grają > 5 min, **powroty następnego dnia**.
  → Musimy mieć: szybki, satysfakcjonujący start (pierwsze 5 min), **powody, by wrócić** (zarobki offline, nagrody dzienne, cotygodniowe eventy).
- *Steal the Brainrot* dostał **burzę w mediach** za koło fortuny za V-dolce i pakiet za 4900 V-dolców („hazard dla dzieci”).
  → Nasza przewaga: **uczciwy sklep** (jasne szanse, bez kół fortuny, tanie oferty).
- Nie kopiujemy *Steal a Brainrot* (Roblox) ani *Steal the Brainrot* (Fortnite). Bierzemy **gatunek** (tycoon + kolekcjonowanie), mechaniki projektujemy po swojemu.

### 0.2 Postacie
- Włoski brainrot (Tung Tung Tung Sahur, Bombardiro Crocodilo, Tralalero Tralala, Ballerina Cappuccina, Brr Brr Patapim, Lirili Larila,
  Chimpanzini Bananini, Cappuccino Assassino, Trippi Troppi, Frigo Camelo, La Vaca Saturno Saturnita, Tric Trac Baraboom…) — w większości
  wygenerowane przez AI. **Uwaga prawna:** trwa spór o prawa do Tung Tung Sahur (firma Mementum reprezentuje część twórców, pozwała twórców
  *Steal a Brainrot*). Zgodnie z wcześniejszą decyzją: **budujemy na oryginałach, nazwy w jednej tabeli, assety pod neutralnymi nazwami** —
  podmiana na końcu, jeśli trzeba.
- **„Patryk Kapusteczka” = ZAJĄC Petryk** (viralowy shorts „Petryk 🐇 #rabbit #ukraine #meme”, kanał Rasta Ranks, youtube.com/shorts/ihKC20DioXY):
  ogromny brązowy zając szarak, który **siedzi wyprostowany jak człowiek** na kanapie, z gigantycznymi uszami. „Kapusteczka” → kocha kapustę.
  W grze: **maskotka i najrzadszy brainrot SECRET** — stylizowany, kreskówkowy zając (nie kopia zdjęcia), siedzi/stoi jak człowiek,
  w łapkach główka kapusty, okrzyk „KA-PU-STECZ-KA!”. **Bez dziecka z filmu i bez kadrów z nagrania** (prawdziwa osoba, nieletni).

### 0.3 Technika (potwierdzone w API naszej wersji UEFN)
| Potrzeba | Jak | Limity |
|---|---|---|
| Zapis postępu | `weak_map(player, klasa<persistable>)` | 256 KB/gracz, max 4 takie mapy; po publikacji można tylko **dodawać** pola z domyślną wartością → pole `Version` od początku |
| Zarobki offline | `GetSecondsSinceEpoch()` zapisane przy wyjściu | limit np. 8 h |
| Działki | jeden „menedżer” w Verse + tablica działek, przycisk „Zajmij” | 1 zestaw urządzeń na działkę → pamięć rośnie z liczbą działek |
| Postacie na działce | encje Scene Graph z `mesh_component` (sprawdzone u nas przy lucky blocku) albo `creative_prop` show/hide | **nie** NPC (drogie); budżet 300 MiB |
| Waluta + HUD | własna liczba w Verse + `canvas`/`text_block` | — |
| Kupowanie | `button_device` + sprawdzenie ceny w Verse | conditional_button działa tylko z przedmiotami Fortnite |
| Ranking | `billboard_device` + tabela w Verse; `stat_creator_device` | globalny ranking — niepewne |

### 0.4 V-dolce (skrót z poprzedniego planu)
18+, Developer Program; 100% do 31.01.2027, potem 50%; 50–5000 V-dolców co 50; oferty w Verse (`/UnrealEngine.com/Marketplace`);
przewaga dozwolona z `ConsequentialToGameplay` i opisem; losowe tylko z szansami + `PaidRandomItem` + `RestrictPaidRandomItems`;
**zakaz**: koła fortuny i „boosty szczęścia” do nich, „Outfit/Emote/XP”, presja na dzieci.

---

## 1. KONCEPCJA GRY — „BRAINROT TYCOON”

**Jedno zdanie:** *Budujesz własną latającą wyspę-fabrykę brainrotów: łapiesz postacie wychodzące z portalu, stawiasz je na
cokołach, one zarabiają, łączysz 3 takie same w lepszą wersję, rozbudowujesz bazę, robisz Rebirth i zbierasz całą kolekcję —
aż do legendarnego Patryka Kapusteczki.*

### 1.1 Pętla minutowa (core loop)
1. **Portal Brainrotów** na Twojej działce co kilka sekund wypuszcza losowego brainrota na **taśmę** (rzadkość wg szans portalu).
2. Gdy jedzie po taśmie, **kupujesz go** (przycisk/podejście, cena zależna od rzadkości) — idzie na wolny **cokół**. Nie kupisz → spada z taśmy i znika (FOMO, ale łagodne).
3. Każdy brainrot na cokole **produkuje $/s** do **skarbonki** (podchodzisz → „+$12 400”, efekt monet). Ulepszenie: **auto-zbieranie**.
4. Za $ kupujesz **ulepszenia bazy** (klasyczne „przyciski tycoona”): więcej cokołów, piętra, szybszy portal, lepsze szanse portalu, mnożniki, dekoracje.

### 1.2 Pętla godzinowa
- **Łączenie (MERGE):** 3 takie same → wersja **ZŁOTA** (×5 dochodu), 3 złote → **DIAMENTOWA** (×25). Robisz miejsce na cokołach i rośniesz.
- **Mutacje** przy wyjściu z portalu (rzadko): *Tęczowa* ×3, *Lodowa* ×2, *Ognista* ×4 — błyszczy, widać z daleka (pochwalenie się).
- **Brainrotdex** (księga kolekcji): każda nowa postać/wersja = trwały bonus +1% dochodu → cel „złap wszystkie”.
- **Questy dzienne** (3 dziennie: „kup 20 Rare”, „zrób 2 merge”, „zarób 1M”) → nagrody.

### 1.3 Pętla dzienna/tygodniowa (powroty = Discover)
- **Zarobki offline** (do 8 h, potem ulepszalne) — „Wróciłeś! Twoje brainroty zarobiły 2,3M”.
- **Nagroda dzienna** (seria 7 dni, dzień 7 = gwarantowany Epic).
- **REBIRTH:** reset $ i cokołów → stały mnożnik ×1,5 na każdy rebirth + odblokowanie **nowego portalu/świata** (Włoski → Tropikalny → Kosmiczny → „Polski” z Patrykiem).
- **Event tygodniowy** (zmiana na serwerze wg daty): np. „Noc Sahur” (więcej Tung Tungów, specjalna mutacja), „Kawowy weekend” (Cappuccina/Assassino).
- **Ranking** na billboardzie w hubie: najbogatsi / najwięcej rebirthów.

### 1.4 Społeczność (bez wkurzania)
- **6 działek** wokół wspólnego **Hubu** (sklep, ranking, Brainrotdex, event, tańcząca maskotka Patryka).
- Można **odwiedzać i oglądać** cudze bazy (pochwalenie się mutacjami).
- **BEZ KRADZIEŻY I RAJDÓW — decyzja ostateczna (2026-12-19).** Gra jest w pełni pokojowa: nikt nie może ruszyć cudzej bazy
  ani postaci. (Grief zabija retencję, *Droid Tycoon* był na szczycie bez PvP.) Rywalizacja = ranking, kolekcja, mutacje na pokaz.

### 1.5 Rzadkości i postacie (start: 24 postacie, 6 rzadkości)
| Rzadkość | Szansa w portalu (bazowa) | Dochód | Przykłady |
|---|---|---|---|
| Common (szary) | 55% | 1× | Fiorino Toscano, Pepperino Pizza, Udin Din Din Dun, Espressona Signora |
| Rare (zielony) | 27% | 6× | Lirili Larila, Boneca Ambalabu, Trippi Troppi, Glorbo Fruttodrillo, Odin Din Din Dun |
| Epic (niebieski) | 12% | 40× | Brr Brr Patapim, Chimpanzini Bananini, Cappuccino Assassino, Frigo Camelo, Tric Trac Baraboom, Capitano Cornetto |
| Legendary (fiolet) | 4,5% | 300× | Ballerina Cappuccina, Bombardiro Crocodilo, La Vaca Saturno Saturnita, Bobrito Bandito |
| Mythic (złoty) | 1,4% | 2 500× | Tralalero Tralala, Tung Tung Tung Sahur |
| SECRET (tęcza) | 0,1% | 30 000× | **Patryk Kapusteczka** (nasz), + 1 sekret na świat po rebirthach |
Szanse i dochody to punkt startowy — etap 4 to symulacja ekonomii (czas do 1. rebirthu ~45–60 min).

---

## 2. Mapa drogowa

| # | Etap | Wynik |
|---|---|---|
| 1 | Decyzje (Ty) | Patryk, liczba działek, styl |
| 2 | Nowy projekt UEFN + repo + CLAUDE.md | pusty projekt w `D:\AI\Ai projekty\brainrot tycoon`, push na GitHub |
| 3 | Szary prototyp 1 działki | portal → taśma → kup → cokół → skarbonka → HUD $ (kostki zamiast postaci) |
| 4 | Ekonomia + tabela postaci | plik danych + symulator; zbalansowane ceny/dochody |
| 5 | Zapis postępu + offline | wychodzisz i wracasz — wszystko jest |
| 6 | 6 działek + Hub | zajmowanie, zwalnianie po wyjściu, odwiedzanie |
| 7 | Rozbudowa bazy (przyciski) | cokoły, piętra, ulepszenia portalu |
| 8 | Merge + mutacje + Brainrotdex | pętla godzinowa |
| 9 | Rebirth + światy | pętla długa |
| 10 | Modele postaci (AI 3D + Blender) | 24 postacie + Patryk |
| 11 | Grafika świata | wyspy-działki, hub, portal, niebo, VFX |
| 12 | Dźwięki | okrzyki/efekty (własne) |
| 13 | Retencja: nagrody dzienne, questy, event, ranking | powody, by wrócić |
| 14 | Sklep V-dolce | uczciwe oferty |
| 15 | Onboarding (pierwsze 5 min), branding, miniaturka | wysoki % graczy > 5 min |
| 16 | Testy, przegląd, publikacja prywatna → publiczna | live |
| 17 | (później) Nowe światy, postacie, sezony, eventy | aktualizacje co 1–2 tyg. |

Etapy 10–12 (grafika/dźwięk) mogą iść równolegle z 3–9 (logika na kostkach).

---

## 3. Etapy szczegółowo

### ETAP 1 — Decyzje (Ty, jedną wiadomością)
1. ~~Patryk~~ — **ustalone: zając Petryk z kapustą** (sekcja 0.2).
2. ~~Działki~~ — **ustalone: 6 działek (6 graczy na serwer).**
3. ~~Nazwa~~ — **ustalone: BRAINROT TYCOON.**
4. ~~Kradzież~~ — **zdecydowane: brak kradzieży.**

### ETAP 2 — Nowy projekt
Ty: UEFN → **New Project → Blank** (albo „Tycoon”/„Island” template, jeśli jest) → lokalizacja `D:\AI\Ai projekty\brainrot tycoon`, nazwa **BrainrotTycoon**.
Ja: git (remote `xyztangoo/Patrick-tycoon`), `.gitignore` (Saved, .lore), `CLAUDE.md` z nowymi ścieżkami, kopia przydatnych narzędzi z Pillars (`tools\`).
- **Zrobione gdy:** projekt otwiera się, MCP widzi edytor, pierwszy commit na GitHubie.

> **Prompt (Etap 2):** `New UEFN project created by the user at D:\AI\Ai projekty\brainrot tycoon\BrainrotTycoon. Initialise git there (remote https://github.com/xyztangoo/Patrick-tycoon.git, branch main), .gitignore (BrainrotTycoon/Saved, BrainrotTycoon/.lore, Intermediate, DerivedDataCache), write CLAUDE.md (copy rules from D:\AI\Ai projekty\mapa duo meme pillars\CLAUDE.md, update project paths, Sonnet delegation rule), copy reusable tools (gen_logo.ps1, gen_thumbnail.ps1, blender scripts) into tools\, verify MCP connection (LevelToolset FindActors), commit and push.`

### ETAP 3 — Szary prototyp jednej działki
Tylko kostki i proste kształty — sprawdzamy, czy pętla jest fajna, zanim zrobimy grafikę.
- Jeden **Verse „tycoon_manager”** (urządzenie) + klasa `plot` (portal, taśma, 10 cokołów, skarbonka, przyciski).
- Portal: co X s tworzy encję „brainrot” (kostka w kolorze rzadkości + nazwa nad nią), jedzie po taśmie (ruch w Verse), przycisk „Kup ($)” podąża/stoi na końcu taśmy.
- Cokół: postać stoi, dochód/s → skarbonka; podejście do skarbonki = zebranie.
- HUD: $, $/s, liczba postaci; „+$” po zebraniu.
- **Zrobione gdy:** 10 min gry solo jest wciągające na kostkach, brak błędów w logu.

> **Prompt (Etap 3):** `Build the graybox core loop for ONE plot in Verse (single tycoon_manager creative_device, data-driven, no per-plot scripts). Plot layout via MCP: portal pad, a 1600 cm conveyor path, 10 pedestals in two rows, a collector pad, buy button. Brainrots are runtime Scene Graph entities (own class brainrot_entity, mesh_component cube tinted by rarity) moved along the conveyor each tick; buying (button_device or trigger + Verse price check) moves it onto the first free pedestal; pedestals accrue income/s into the collector; stepping on the collector (trigger) adds cash. HUD with canvas/text_block: Cash, Income/s, floating +$ popup. Use a temporary in-code table of 6 brainrots (one per rarity). BuildAll, solo playtest via session + screenshots, Sonnet review, commit.`

### ETAP 4 — Ekonomia i tabela postaci
- Tabela 24 postaci + Patryk: id, nazwa (wyświetlana), rzadkość, cena, dochód/s, waga w portalu, świat, model (neutralna nazwa assetu), dźwięk.
- **Symulator** (Node, `tools\econ_sim.js`): symuluje gracza (kupuje najlepsze, robi merge, ulepszenia) → wykres: czas do 1., 5., 10. rebirthu, $ po 5/15/60 min.
- Cele: 1. „wow” (Epic) w 3–5 min, 1. Legendary ~15 min, 1. Rebirth 45–60 min, Mythic ~2–3 h, Patryk = cel na tygodnie.
- Liczby duże: format „1.2K / 3.4M / 5.6B / 7.8T” (w Verse `float` + własny formatter).
- **Zrobione gdy:** symulacja trafia w cele, tabela wygenerowana do Verse automatycznie.

> **Prompt (Etap 4):** `Delegate to a Sonnet subagent: write tools\econ_sim.js — a deterministic simulation of an average player in the tycoon described in PLAN_BRAINROT_TYCOON.md sections 1.1-1.5 (portal odds, prices, income, pedestal count upgrades, merge x5/x25, mutations, rebirth x1.5) that prints cash/income over time and the minute of key milestones; tune data\brainrots.json until targets in PLAN stage 4 are met; then write tools\gen_verse_table.js that turns data\brainrots.json into a Verse file (brainrot_data.verse) with the table and big-number formatter. I review the result, plug it into the manager, BuildAll, commit.`

### ETAP 5 — Zapis postępu + offline
- Klasa `player_save<persistable><final>`: `Version`, `Cash`, `OwnedBrainrots []int` (id×poziom×mutacja zakodowane w int), `Upgrades []int`,
  `Rebirths`, `DexBits []int`, `LastSeen float`, `DailyStreak`, `LastDaily`, `QuestState` — od razu z polami „na przyszłość”.
- Wczytanie przy wejściu (`PlayerAddedEvent`), zapis co 30 s i przy wyjściu, zarobki offline (cap 8 h) z ekranem „Witaj z powrotem”.
- **Zrobione gdy:** wychodzę z sesji, uruchamiam ponownie → baza odbudowana, offline policzone.

> **Prompt (Etap 5):** `Add persistence: one weak_map(player, player_save) with a <persistable><final> class (fields in PLAN stage 5, Version=1, every field defaulted, compact int encoding for owned brainrots), load on join (create default for new players), save every 30 s and on leave, rebuild the plot from save, offline income from GetSecondsSinceEpoch capped at 8 h with a welcome-back popup. Guard array sizes (FitsInPlayerMap if present in the digest). Test by restarting the session twice. Sonnet review focusing on persistence compatibility rules. Commit.`

### ETAP 6 — 6 działek + Hub
- 6 wysp-działek po okręgu (co 60°) wokół Hubu; „Zajmij działkę” (albo auto-przydział przy wejściu), zwolnienie i wyczyszczenie po wyjściu.
- Teleporty Hub ↔ działka, napis z nickiem właściciela nad bramą.
- **Zrobione gdy:** 2 graczy (Ty + kolega) mają osobne działki, wszystko działa niezależnie.

> **Prompt (Etap 6):** `Scale to 6 plots (60 degrees apart): duplicate the plot layout around a central hub via MCP (transform math in engine XYZ), make tycoon_manager hold []plot built from editable device arrays, auto-assign a free plot on join (or claim pad), release/reset on PlayerRemovedEvent, owner name billboard, hub<->plot teleporters. Check memory budget (Project size / Memory Calculation). Test with 2 clients if available, else solo + log. Commit.`

### ETAP 7 — Rozbudowa bazy
- Ścieżka przycisków jak w klasycznym tycoonie: +cokoły (10→40), piętro 2 i 3, szybszy portal, lepsze szanse portalu (+Rare/+Epic), mnożnik skarbonki, auto-zbieranie, dekoracje.
- Przycisk pojawia się dopiero, gdy poprzedni kupiony (prowadzenie gracza).
- **Zrobione gdy:** pełna ścieżka do „maksymalnej bazy” przed rebirthem ~45 min.

> **Prompt (Etap 7):** `Implement the base upgrade path: upgrade table in data\upgrades.json (id, cost, effect, requires), generated into Verse; buy pads (button_device per plot slot, reused) that appear in sequence; effects: pedestal slots, floors (show/hide prebuilt creative_prop groups), portal speed, portal odds, collector multiplier, auto-collect. Persist. Balance with econ_sim.js. Commit.`

### ETAP 8 — Merge, mutacje, Brainrotdex
- Merge: interakcja na cokole „Połącz 3” (gdy masz 3 takie same) → animacja zlewania, wersja Złota/Diamentowa (materiał złoty/diamentowy, ×5/×25).
- Mutacje: Tęczowa/Lodowa/Ognista (materiał + VFX), szansa przy wyjściu z portalu.
- Brainrotdex: tablica w Hubie + UI: odkryte/zakryte postacie, bonus %.
- **Zrobione gdy:** wszystkie 3 systemy działają i są zapisywane.

> **Prompt (Etap 8):** `Add merge (3 identical same-tier brainrots -> next tier Gold x5 / Diamond x25, pedestal interact button, short VFX), mutations (Rainbow x3, Frozen x2, Fire x4 rolled on portal spawn, material swap + vfx), and Brainrotdex (DexBits in save, hub board + Verse UI page with discovered/undiscovered entries, +1% income per entry). Update econ_sim.js and rebalance. Persist. Sonnet review. Commit.`

### ETAP 9 — Rebirth i światy
- Rebirth: wymaga X $ → reset $/cokołów/ulepszeń, zostaje Dex + mnożnik ×1,5; co 3 rebirthy nowy świat (portal z nową pulą + wygląd działki).
- **Zrobione gdy:** rebirth bezpieczny dla zapisu, świat 2 odblokowany.

> **Prompt (Etap 9):** `Implement rebirth (cost curve from econ_sim, reset rules in PLAN stage 9, permanent multiplier, confirmation dialog) and world unlocks every 3 rebirths (portal pool per world, plot theme swap via prop groups/material params). Persist. Commit.`

### ETAP 10 — Modele postaci
**Narzędzia:** generator obrazów (koncept) → **Meshy / Tripo** (image-to-3D; sprawdź licencję komercyjną planu) → **Blender 5.3** (`D:\AI\Apliakcje do ai\blender`, ja skryptem: czyszczenie, ~8–12k tris, skala, pivot na dole, 1 materiał 1024 px, FBX) → UEFN.
Animacja: na start **tanie ruchy w Verse** (podskakiwanie, kołysanie, obrót, „taniec” skalą) — 40 postaci na działkę × 6 działek to dużo; szkielety i prawdziwe animacje tylko dla Patryka-maskotki w Hubie.
**Szablon promptu (obrazek/3D):**
```
Stylized cartoon 3D game character, full body, <OPIS>, cute chunky proportions, big expressive eyes,
Fortnite-like art style, clean bold shapes, hand-painted PBR textures, bright saturated colors,
standing idle pose, feet on the ground, front view, centered, plain white background, no text, no logos
```
Patryk Kapusteczka `<OPIS>` = `a giant brown European hare sitting upright like a human, enormous tall ears with dark tips, fluffy white belly, big glossy cartoon eyes, calm proud expression, holding a fresh green cabbage in its front paws`.
- **Zrobione gdy:** 24 postacie + Patryk w grze, każda < 12k tris, wspólny styl, budżet pamięci OK.
- **STATUS: ZROBIONE (2026-12-20).** Zamiast Meshy/Tripo: proceduralne postacie z gładkich brył w Blenderze przez Blender MCP (`tools/blender_chars/`: `bt_kit.py` + `chars_w1.py` + `chars_w23.py`), wspólna paleta 8×8 (`T_BR_Palette`) i jeden materiał `M_BT_CharPalette` dla wszystkich 40 postaci (3.5–12k tris). Import do `/BT/Characters/SM_BR_<key>`, generator `tools/gen_verse_table.js` sam dodaje `MakeCharacterMesh` dla każdego klucza z plikiem FBX. Idle w Verse: ping-pong podskok + kołysanie (keyframed_movement_component), mocniejsze dla rzadszych.
- **Uwaga importu:** każdy ImportFile tworzy śmieciowy blueprint `SM_BR_<key>1` — usuń go. Materiał z importu Interchange (`M_Body`) NIE renderuje się w kliencie — używaj `M_BT_CharPalette`. `MakeXform` bierze rozmiar w cm (×0.01).

> **Prompt (Etap 10):** `Character pipeline. For every brainrot in data\brainrots.json write an image/3D prompt (template in PLAN stage 10, appearance from the research catalogue) into assets\characters\PROMPTS.md. When raw models appear in assets\characters\raw\ (glb/fbx from Meshy/Tripo), run tools\blender_cleanup.py headless (write it if missing: join, decimate to 10k tris, origin bottom-center, height per rarity 120-220 cm, bake single 1024 BaseColor+ORM+Normal, FBX), import to UEFN /BT/Characters as SM_BR_<id> (neutral ids), hook into the brainrot table, render a lineup with RenderLevelPOVs, iterate. Add Verse idle motion (bob/sway/rotate per rarity). Commit.`

### ETAP 11 — Grafika świata
- Działka = pływająca wyspa (trawa, krawędź, chmury pod spodem — mamy już styl z Pillars), taśma z animowanym materiałem, portal z wirem (Niagara/materiał), cokoły z podświetleniem w kolorze rzadkości.
- Hub: plac z fontanną-kapustą, sklep, ranking, Dex, maskotka.
- Niebo jasne, słoneczne; mgła lekka.
- **Zrobione gdy:** zrzut z gry wygląda jak z czołówki Discover.
- **STATUS: ZROBIONE (2026-12-20).** `tools/blender_world/` (`world_kit.py` + `world_plot.py` + `world_hub.py`), osobna paleta świata `T_BT_WorldPalette` (8×8, append-only). Assety w `/BT/World`: `SM_BT_Plot_W1/W2/W3` (wyspa: trawa / plaża / śnieg, płot, brama, mostek, taśma, portal, pady, dekoracje), `SM_BT_Hub` (plac, fontanna-kapusta, kiosk Dex, ołtarz Rebirth, cokół posągu), `SM_BT_Clouds`, `SM_BT_Pedestal`, `SM_BT_PedestalLocked`, `SM_BT_RarityRing`. Materiały: `M_BT_World`, `M_BT_Belt` (przewijany pas), `M_BT_Portal` (wir), `M_BT_Water`, `M_BT_Glow` + `MI_BT_Glow_*` (rzadkości, mutacje, lampy).
- **Zasada:** szare klocki zostają jako NIEWIDOCZNA kolizja (`Visible = false`), modele sztuki mają `Collidable = false`. Szara siatka podłogi usunięta z poziomu → `FallRescueLoop` teleportuje spadających. Experience Settings: pora dnia 11:00, mgła FOG2, światło INTENSITY6.

> **Prompt (Etap 11):** `World art pass: Blender scripts (tools\blender_*.py) for plot island, conveyor (UV-scrolling material), portal ring, pedestals (rarity emissive rim), hub plaza with cabbage fountain; materials in UEFN (master + instances), Niagara-free fallbacks if needed; sky/lighting setup. Before/after screenshots from fixed cameras. Commit.`

### ETAP 11A — Piętra i strefy wyspy (zatwierdzone 2026-12-20)
- Kupowane rozbudowy wyspy: 2. piętro z balkonem i schodami (więcej cokołów), strefa VIP na Mythic/Secret, ogród. Wyspa fizycznie rośnie.
- **Zrobione gdy:** min. 3 rozbudowy widoczne w grze, zapisane, zbalansowane w econ_sim.
- **STATUS 2026-12-20: ZROBIONE.** Nowy typ ulepszenia `zone` (Kind 5) wpięty w łańcuch ulepszeń:
  - Garden Island (60K, po Piggy Bank Boost 2): wyspa-przybudówka po stronie −Y z mostkiem, stawem, grządką kapusty i altaną; +10% przychodu.
  - Second Floor (2.9M, po Faster Portal 4): drewniany taras nad przednimi rzędami ze schodami; +12 cokołów (sloty 36..47).
  - VIP Island (150M, po Piggy Bank Boost 5): złota przybudówka po stronie +Y; 3 cokoły VIP tylko na Mythic/Secret, ×2 przychodu (sloty 48..50).
  - Zanim strefa zostanie kupiona, przerwy w płocie zamyka furtka z kłódką.
  - Modele: `tools/blender_world/world_zones.py` → SM_BT_ZoneGarden, ZoneVIP, Deck, ZoneGate, PedestalVIP. Kolizja to ukryte bryły graybox (RebuildZones).
  - Ekonomia: rebirth.baseCost 100B → 150B. econ_sim: rebirth 1 w 49.7 min, Mythic po 2.5 h, świat 2 po 3.9 h.
  - Sprawdzone w grze: 30 ulepszeń, 51 cokołów, taras i kolizja widoczne. Wyspy-przybudówki sprawdzone renderem w edytorze. Do sprawdzenia ręcznie: przejście po schodach i mostkach, zakup kolejnych stref.

### ETAP 13A — Deszcz brainrotów (zatwierdzone 2026-12-20)
- Co kilka minut nad wyspą gracza spadają monety / darmowe postacie; trzeba biegać i zbierać (aktywna rozgrywka, dobre na klipy).

### ETAP 13B — Parkour do sekretnej wyspy (zatwierdzone 2026-12-20)
- Trasa skakania z Huba w górę; na szczycie skrzynka (rzadka postać / mutacja), nagroda raz dziennie.

### ETAP 13C — Wydarzenia serwerowe (zatwierdzone 2026-12-20)
- Np. „Złoty Portal” 2 min lepszych szans dla wszystkich, wspólne cele serwera (np. 50 merge → nagroda dla wszystkich). Bez kradzieży.

### ETAP 12 — Dźwięki
Własne krótkie okrzyki/efekty (bez nagrań z TikToka): kupno, zebranie $, merge, mutacja, rebirth, okrzyk każdej rzadkości, „KA-PU-STECZ-KA!”.
Narzędzia: ElevenLabs Sound Effects / Stable Audio (licencja!), muzyka w tle: Suno (plan komercyjny) lub CC0.

> **Prompt (Etap 12):** `Write SFX + music prompts into assets\audio\PROMPTS.md (one per event and per rarity, <= 20 words, plus 2 background loops). When WAVs appear in assets\audio\, import to UEFN /BT/Audio, set up audio_player_devices, wire into tycoon_manager events, mix levels, commit.`

### ETAP 13 — Retencja
Nagroda dzienna (seria 7 dni), 3 questy dziennie, event tygodniowy po dacie, ranking na billboardzie, powiadomienie „wróć, skarbonka pełna” (tekst w grze).

> **Prompt (Etap 13):** `Add retention systems: daily reward streak (7 days, day boundaries from GetSecondsSinceEpoch, UTC), 3 daily quests from a quest pool, weekly event toggled by date (portal pool/mutation overrides), hub leaderboard billboard (top 10 by cash and rebirths among players seen on this server, stored in a persistable list), welcome-back screen. Persist. Sonnet review. Commit.`

### ETAP 14 — Sklep za V-dolce (uczciwy)
| Oferta | Typ | Cena | Uwagi |
|---|---|---|---|
| ×2 Kasa na zawsze | trwała | 400 | `ConsequentialToGameplay` |
| Auto-zbieranie | trwała | 200 | |
| +10 cokołów VIP | trwała | 300 | |
| Pakiet startowy (×2 kasa 30 min + Epic brainrot) | jednorazowa | 100 | tani wjazd |
| Wybrany Legendary (wybierasz z listy) | zużywalna | 250 | **deterministyczna** — bez losowania |
| Ekskluzywny „Złoty Patryk” (kosmetyczny wariant) | trwała | 500 | dochód = zwykły Patryk |
| Jajko Niespodzianka | losowa | 100 | `PaidRandomItem` + szanse % w opisie + blokady regionów |
| ×3 szybszy portal 15 min | zużywalna | 50 | |
Zasady: brak kół fortuny, brak „boostów szczęścia”, neutralne teksty przy `RestrictDirectPromptsToPurchase`, sklep w Hubie + przycisk w HUD.
**Wymaga:** Ty 18+ i Fortnite Developer Program. Rekomendacja: sklep gotowy na premierę (100% udziału do 31.01.2027).

> **Prompt (Etap 14):** `Implement the V-Bucks shop with /UnrealEngine.com/Marketplace (verify signatures in BuiltIn\UnrealEngine\UnrealEngine.digest.verse): entitlements/offers from PLAN stage 14 with correct flags and honest descriptions (odds for the random egg), hub shop stall + HUD button -> ShowOffersDialog, apply durables on join from GetPurchasedEntitlements, consume consumables, RestrictPaidRandomItems / RestrictDirectPromptsToPurchase handling. Test with the In-Island Transactions test panel. Sonnet review against Epic monetization guidelines. Commit.`

### ETAP 15 — Pierwsze 5 minut + branding
- Onboarding: strzałka/ścieżka „kup pierwszego brainrota → postaw → zbierz”, pierwszy Rare gwarantowany w 2. minucie, pierwszy Epic gwarantowany ~4. minuta.
- Logo „BRAINROT TYCOON” (styl komiksowy jak POWER PILLARS), miniaturka: Patryk + Tung Tung + Tralalero + złote monety, tytuł.

> **Prompt (Etap 15):** `Onboarding: guided steps with HUD arrow/highlight for the first purchase, place, collect; scripted luck (guaranteed Rare at ~2 min, Epic at ~4 min for new saves). Branding: logo (gen_logo.ps1 variant) and 1920x1080 thumbnail (renders of Patryk, Tung Tung, Tralalero on a plot + coins, composited by gen_thumbnail.ps1). Commit.`

### ETAP 16 — Testy i publikacja
**Przed publikacją:** na urządzeniu tycoon_manager ResetSaveOnJoin = false, DevStarterBrainrots = 0, DevStartUpgrades = 0, DevTestMerge = false, DevForceMutation = 0, DevStartRebirths = 0, DevTestRebirth = false (na wszystkich 6 urządzeniach), IncomeMultiplier = 1. Id postaci zawsze < 1000 (kodowanie zapisu). Zapis w sesji testowej znika po Push/StopSession, przeżywa tylko restart rundy.
Checklista: flagi DEV na wszystkich 6 menedżerach wyłączone (`DevShowcase`, `ResetSaveOnJoin`, `DevTestRebirth`, `DevStartRebirths`, `DevStarterBrainrots`…), solo (szybki test z mnożnikiem ×100 w trybie DEV), 2+ graczy, restart sesji (zapis), budżet pamięci, log bez błędów, przegląd kodu (Sonnet), wersja prywatna → koledzy → publiczna.

---

## 4. Ryzyka
| Ryzyko | Plan B |
|---|---|
| Wydajność: 6 działek × 40 postaci | limit cokołów, wspólne meshe/materiały, proste modele, mniej ruchu dla dalekich działek |
| Zmiana zapisu po publikacji psuje dane | pole `Version`, tylko dodawanie pól z wartością domyślną, testy migracji przed każdą aktualizacją |
| Prawa do brainrotów (spór Tung Tung Sahur) | neutralne nazwy assetów + jedna tabela nazw → podmiana; Patryk jest nasz |
| Za płytko na start (klony umierają) | wersja 1.0 dopiero z merge + mutacjami + Dex + rebirth + offline |
| „Hazard” w opinii graczy | tylko 1 losowa oferta z jawnymi szansami, reszta deterministyczna |
