# Ekonomia BRAINROT TYCOON (etap 4)

Źródło prawdy: `data/brainrots.json`, `upgrades.json`, `rebirth.json`. Verse generowany do `BrainrotTycoon/Content/brainrot_data.verse`.

## Postacie

| id | key | nazwa | rzadkość | cena | dochód/s | waga |
|---|---|---|---|---|---|---|
| 1 | C01 | Fiorino Toscano | Common | 25 | 1 | 11 |
| 2 | C02 | Pepperino Pizza | Common | 32.5 | 1.4 | 11 |
| 3 | C03 | Udin Din Din Dun | Common | 42.3 | 1.8 | 11 |
| 4 | C04 | Espressona Signora | Common | 54.9 | 2.5 | 11 |
| 5 | C05 | Ta Ta Ta Ta Sahur | Common | 71.4 | 3.3 | 11 |
| 6 | R01 | Lirili Larila | Rare | 150 | 6.3 | 4.5 |
| 7 | R02 | Boneca Ambalabu | Rare | 200 | 8.4 | 4.5 |
| 8 | R03 | Trippi Troppi | Rare | 250 | 11.4 | 4.5 |
| 9 | R04 | Glorbo Fruttodrillo | Rare | 330 | 15.4 | 4.5 |
| 10 | R05 | Odin Din Din Dun | Rare | 430 | 20.8 | 4.5 |
| 11 | R06 | Bombombini Gusini | Rare | 560 | 28 | 4.5 |
| 12 | E01 | Brr Brr Patapim | Epic | 1500 | 68.2 | 2 |
| 13 | E02 | Chimpanzini Bananini | Epic | 2000 | 92 | 2 |
| 14 | E03 | Cappuccino Assassino | Epic | 2500 | 120 | 2 |
| 15 | E04 | Frigo Camelo | Epic | 3300 | 170 | 2 |
| 16 | E05 | Tric Trac Baraboom | Epic | 4300 | 230 | 2 |
| 17 | E06 | Capitano Cornetto | Epic | 5600 | 310 | 2 |
| 18 | L01 | Ballerina Cappuccina | Legendary | 2500000 | 130000 | 1.125 |
| 19 | L02 | Bombardiro Crocodilo | Legendary | 3300000 | 170000 | 1.125 |
| 20 | L03 | La Vaca Saturno Saturnita | Legendary | 4200000 | 230000 | 1.125 |
| 21 | L04 | Bobrito Bandito | Legendary | 5500000 | 310000 | 1.125 |
| 22 | M01 | Tralalero Tralala | Mythic | 400000000000 | 24000000000 | 0.7 |
| 23 | M02 | Tung Tung Tung Sahur | Mythic | 520000000000 | 32000000000 | 0.7 |
| 24 | SEC01 | Patryk Kapusteczka | Secret | 1000000000000000 | 83000000000000 | 0.001 |

Szanse portalu (suma wag): 55 / 27 / 12 / 4.5 / 1.4 / 0.001 %. Patryk ma celowo ~0.001% (zamiast 0.1% z planu), bo przy 0.1% pojawiałby się co ~1 h gry; teraz oczekiwane ~40 h gry (ok. 6 tygodni po 1 h/dzień), mniej z Lucky Portal.

Rebirth: koszt n-tego = 1e11 * 3^n (gotówka zarobiona w bieżącym runie), mnożnik x1.5 na rebirth, reset gotówki/brainrotów/ulepszeń. Ulepszenia: 26 w łańcuchu (pedestały 10->40, szybszy portal x0.9, szczęście x1.15, bank x1.25).

## Wyniki symulacji (mediana 21 seedów, 10 h)

| kamień milowy | wynik | cel |
|---|---|---|
| pierwszy Epic | 4.9 min | 3-5 min |
| pierwszy Legendary | 17.3 min | 12-18 min |
| pierwszy rebirth | 54.3 min | 45-60 min |
| pierwszy Mythic | 2.99 h | 2-3 h |
| Patryk | ~43 h gry oczekiwane (ceny 1e15) | tygodnie |

Pełny wydruk:

```
BRAINROT TYCOON economy sim: 21 seeds, 10 h, median values

min   cash      income/s   pedestals  best rarity   rebirths
1     15        5.0        10         Common        0
3     91        61         16         Rare          0
5     2.6K      369        19         Epic          0
10    299K      5.4K       25         Epic          0
15    2.4M      11.7K      28         Epic          0
30    4.2B      15.8M      37         Legendary     0
45    43.9B     85.5M      37         Legendary     0
60    20.6K     2.6K       22         Legendary     1
90    34.6B     78.9M      37         Legendary     1
120   943K      12.6K      28         Legendary     2
180   18.9M     3.1M       37         Mythic        3

Milestones (median):
first Rare         2.4 min        (21/21 seeds)  
first Epic         4.9 min        (21/21 seeds)  target 3-5 min
first Legendary    17.3 min       (21/21 seeds)  target 12-18 min
first Mythic       2.99 h         (21/21 seeds)  target 2-3 h
first Secret       9.57 h         (2/21 seeds)   target weeks
first Gold merge   1.5 min        (21/21 seeds)  
first Diamond      4.6 min        (21/21 seeds)  
rebirth 1          54.3 min       (21/21 seeds)  target 45-60 min
rebirth 2          117.7 min      (21/21 seeds)  
rebirth 3          2.99 h         (21/21 seeds)  
rebirth 4          3.86 h         (21/21 seeds)  
rebirth 5          4.58 h         (21/21 seeds)  

Secret: p per offer at end state = 1.38e-3 %, interval 2.62 s, luck x1.52
Expected play time to first Secret offer: 42.7 h (= 43 h; at 1 h/day = 6.1 weeks)
```

## Jak uruchomić ponownie

```
node tools/econ_sim.js [seedy=15] [godziny=10]
node tools/gen_verse_table.js
```

Po zmianie JSON-ów uruchom oba. Plik .verse nie jest edytowany ręcznie.

## Etap 8: merge, mutacje, Brainrotdex

Dane: `data/mutations.json` (brainrots.json i upgrades.json bez zmian).

- Merge: 3 takie same id i tier -> 1 o tier+1 (max 2), mnoznik dochodu x1 / x5 / x25. Mutacja wyniku = ta o najwyzszym mnozniku z trzech.
- Mutacje przy spawnie z portalu: Frozen x2 (3%), Rainbow x3 (1%), Fire x4 (0.3%). Cena oferty = baza x mnoznik mutacji; dochod = baza x tier x mutacja.
- Brainrotdex: +1% calkowitego dochodu za kazde unikalne id kiedykolwiek kupione (max 24 = +24%), przezywa rebirth.
- Sim: gracz kupuje oferte wg tych samych regul co wczesniej (cena x mnoznik), sprzedaz = 50% faktycznie zaplaconej sumy.

Wyniki (mediana, 15 seedow): Epic 4.7 min, Legendary 15.6 min, rebirth 1 47.3 min, Mythic 2.57 h, rebirth 2 97 min. Secret nadal ~43 h gry (ok. 6 tyg. przy 1 h/dzien). Dex przyspiesza ekonomie o ok. 10-15%, wiec szanse mutacji sa celowo niskie (start 4/1.5/0.5% dawal rebirth 1 w 46.3 min, tuz przy dolnej granicy).

## Etap 9 - swiaty

- Swiat = najwyzsze w, dla ktorego rebirthy >= `worldRebirths[w-1]` (rebirth.json: [0, 5, 20]). Pula portalu = wszystkie brainroty z `world` <= swiat (kumulatywnie). Verse: `BtWorldRebirths`.
- Swiat 2 (plaza, id 25-32) i swiat 3 (snieg, id 33-40): po 2 Rare, 2 Epic, 2 Legendary, 2 Mythic; bez nowych Secret. Cena i dochod = x3 (swiat 2) i x9 (swiat 3) wzgledem wybranych postaci swiata 1 tej samej rzadkosci, wagi takie same. Generator: `node tools/add_worlds.js [m2=3] [m3=9]`.
- Sim (mediana 15 seedow, 48 h): swiat 2 po ok. 3.9 h (rebirth 5), swiat 3 po ok. 10.8 h (rebirth 20) - w celu 3-5 h / 8-15 h.
- Reszta celow bez zmian (Epic 4.7 min, Legendary 15.6 min, rebirth 1 47 min, Mythic 2.6 h). Secret: w symulacji 48 h pojawil sie w 9/15 seedow (mediana 26,5 h) (wiecej ofert w puli).
