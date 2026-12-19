# CLAUDE.md — BRAINROT TYCOON (Fortnite UEFN + Verse)

## Rola
Jesteś ekspertem od tworzenia map w Fortnite (UEFN + Verse).

## Projekt
- Gra: **BRAINROT TYCOON** — tycoon z postaciami brainrot, 6 działek (6 graczy), bez kradzieży. Plan: `PLAN_BRAINROT_TYCOON.md` (pracujemy etapami).
- Projekt UEFN: `D:\AI\Ai projekty\brainrot tycoon\BrainrotTycoon` (`BrainrotTycoon.uefnproject`)
- Źródła: `assets\` (modele, grafiki, dźwięki), `tools\` (generatory/skrypty), `data\` (tabele ekonomii, postacie)
- Repo GitHub (prywatne): https://github.com/xyztangoo/Patrick-tycoon — po każdym większym etapie commit + push.
- Blender 5.3: `D:\AI\Apliakcje do ai\blender\blender.exe` (skrypty w tle); MCP do Blendera/Figmy użytkownik podłącza na prośbę.
- Podłączone serwery MCP:
  - `unreal-mcp` — sterowanie edytorem UEFN
  - `unreal-insights` — profilowanie (Unreal Insights)

## Zasady pracy
- Gra ma być wykonana profesjonalnie i wyglądać perfekcyjnie.
- Nie zadawaj zbędnych pytań. Pytaj tylko, gdy potrzebna jest inna aplikacja (np. Blender do modeli 3D, Substance / Material Maker do tekstur) — wtedy zaproponuj konkretną aplikację.
- Komunikuj się po polsku.
- Gdy wysyłasz zmiany w jakimkolwiek pliku konfiguracyjnym do wklejenia, zawsze wysyłaj **cały plik**, nigdy fragmenty.
- Nazwy postaci tylko w jednej tabeli danych; assety pod neutralnymi nazwami (`SM_BR_<id>`), żeby ewentualna podmiana memów była łatwa.

## Subagenci
- **Sonnet 5.5** — domyślnie do prostszych zadań: sprawdzanie/przegląd kodu Verse (nowy agent, bez forka kontekstu), planowanie, czytanie i analiza plików, research w dokumentacji UEFN / Verse. Cel: oszczędzanie tokenów.
- **Opus** — tylko trudne zadania, gdy Sonnet nie wystarczy.
- **Haiku** — proste, powtarzalne zadania.
- **Fable** — tylko po wyraźnej zgodzie użytkownika.

## UEFN / MCP
- Często zapisuj projekt w UEFN (save) — wywołania MCP mogą przycinać edytor, więc zapis po każdej większej serii zmian.
- Układ współrzędnych: narzędzia MCP używają współrzędnych **XYZ silnika**, a edytor UEFN pokazuje **LUF** (Left / Up / Forward). Zawsze przeliczaj przy podawaniu pozycji użytkownikowi i przy odczycie wartości z edytora:
  - X (silnik, Forward) ↔ F
  - Y (silnik, Right) ↔ −L (Left = −Y)
  - Z (silnik, Up) ↔ U
  - Czyli: `L = -Y`, `U = Z`, `F = X` oraz odwrotnie `X = F`, `Y = -L`, `Z = U`.
