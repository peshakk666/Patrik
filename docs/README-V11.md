# Žernov – Open World RPG

Prozkoumatelná mapa Žernova a Sýkořic v okrese Semily, generovaná z DMR 5G, budov ČÚZK a OpenStreetMap. Součástí distribučního ZIPu je plná mapa i zdrojové soubory pro její reprodukci.

## Domy a vývojářský režim ve V11

Po spuštění hry stiskněte **F8** nebo klikněte vlevo dole na **Vývojářský režim · F8**. Tím vstoupíte do editoru obyvatel i po běžném F5. Vložené herní okno Godotu může mít F8 vyhrazenou pro zastavení projektu. V něm použijte tlačítko nebo **Ctrl+Shift+I**. Změny postavy ukládá tlačítko **Uložit postavu**. Tlačítko **Zavřít** vrací hru do běžného režimu.

Domy mají podle půdorysu a typu kombinace omítky, roubení, prkenných štítů a kamenných soklů. Sedlové střechy dostaly hřebenové krytí a část vchodů stříšku se štítkem. [Změny ve V11](docs/V11-domy.md) · [Ovládání editoru NPC](docs/V10-editor.md)

## Spuštění na Windows 10/11

1. Rozbalte celý ZIP do zapisovatelné složky.
2. V Godotu 4.7.2 stable (Standard) zvolte **Import** a otevřete soubor **game/project.godot**.
3. Po prvním importu stiskněte **F6** v otevřené scéně world.tscn nebo **F5** pro spuštění projektu. Start leží u komunikace v Žernově. Přibalenou mapu lze prozkoumávat offline, bez instalace Pythonu.

| Ovládání | Akce |
|---|---|
| WASD, Shift | Chůze vzhledem ke kameře, běh |
| Q / E, kolečko | Rotace a velikost ortografického pohledu |
| H | Nápověda ovládání |
| F, WASD, R / C | Volná kamera, posun, výška |
| 1–5 | Viditelnost budov, vegetace, silnic, vody, plotů |
| T, Enter, Esc | Teleport, potvrzení, zavření pole |

Teleport očekává zeměpisnou šířku a délku ve WGS84. Pro Žernov zadejte `50.5567994, 15.269739`, pro Sýkořice `50.5461111, 15.2658333`. HUD ukazuje UTM hráče a výšku terénu pod ním.

## Generování

Ověřeno na Pythonu 3.12. Ve Windows PowerShellu v kořeni projektu spusťte následující příkazy. Přímé volání interpretu funguje i při zakázané aktivaci skriptů.

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\python -m pip install -r requirements.txt
.\.venv\Scripts\python -m tools.generate fetch
.\.venv\Scripts\python -m tools.generate generate --sample
.\.venv\Scripts\python -m tools.generate generate
```

Na Linuxu použijte `python3 -m venv .venv` a `.venv/bin/python`. Balíčky rasterio, pyproj a Shapely obsahují v běžné instalaci z binárních balíčků potřebné GIS knihovny.

`fetch` zkontroluje cache v data/raw. Přepínač `--refresh` vyžádá nová data. Vzorek 256 × 256 m kolem Žernova se vytvoří v data/processed/sample. Plný svět se uloží do game/generated. Vedle hry najdete také **preview.png**, **report.json** a **network.json**. Síť obsahuje původní ID uzlů, metrické souřadnice, oříznuté linie, povrch a značky OSM včetně směrovosti.

V config/world.json lze měnit `bounds_utm` v pořadí západ, jih, východ, sever, krok výškové sítě, velikost sektoru, seed, hustotu vegetace a aktivní vrstvy. Prázdné hranice aktivují výpočet z referenčních bodů obou sídel. Šířka a výška musí být násobkem kroku. Po změně hranic spusťte fetch a úplnou generaci. Konfiguraci lze vybrat pomocí `--config cesta.json`.

```powershell
.\.venv\Scripts\python -m tools.generate generate --only buildings
.\.venv\Scripts\python -m unittest discover -s tests -v
godot --headless --path game --script ../tests/smoke.gd
```

Pro poslední příkaz použijte skutečnou cestu k binárce Godotu, pokud není v PATH. Dostupné vrstvy jsou terrain, buildings, roads, land, water, vegetation a fences. Při dílčí generaci se přepočítají také vrstvy se změněnými vstupy. Nízká kvalita (`quality: "low"`) omezuje počet současně načtených sektorů a vypíná sluneční stíny. Velikost textur lze snížit změnou `texture_m` na 1 a úplnou regenerací.

## Ruční úpravy

V game/custom/overrides.json použijte klíč odpovídající poli id v buildings.json nebo zdrojovému ID OSM s předponou n, w či r. Hodnoty mohou upravit atributy zdroje, skrýt prvek pomocí hide nebo nahradit budovu scénou. Příklad struktury s ilustračním ID:

```json
{"BU.123456":{"height":7.8,"roof:shape":"gabled","style":"ochre","scene":"res://custom/dum.tscn"}}
```

Model má počátek na terénu v reprezentativním bodě budovy (`anchor`). Kolizi vlastního modelu vytvořte v jeho scéně. Vlastní doplňky mapy lze umístit do game/custom/additions.tscn. Procedurální dům zpřístupňuje pojmenované uzly Roof, Door a Interior pro budoucí interakce. Dostupné barvy fasád mají názvy cream, white, ochre a timber.

## Výstupy a zdroje

- [Technická rozhodnutí a omezení](docs/rozhodnuti.md)
- [Zdroje, licence a ruční import](docs/zdroje.md)
- [Náhled mapy](game/generated/preview.png)
- [Validační report](game/generated/report.json)

Pro samostatnou distribuci EXE nainstalujte exportní šablony shodné s verzí Godotu, vytvořte v kořeni adresář build a v **Project → Export → Windows Desktop** vyberte **Export Project**. Preset přibaluje i binární pole výšek. Projekt byl spuštěn v Godotu na Linuxu, test na Windows a měření FPS konkrétní grafické karty zůstávají otevřené.

## V9 · obyvatelé Žernova a Sýkořic

Po importu projektu v Godotu spusťte F5. Pravým tlačítkem v dosahu obyvatele otevřete rozhovor. Před vchodem vyberte zaklepání nebo zvonek. Doma mají lidé větší šanci otevřít večer kolem 21 hodin. Klávesa L přidává tři hodiny. V10 zpřístupňuje tyto vývojářské nástroje po spuštění s přepínačem `-- --npc-editor`. Přiložený pěší graf dovoluje hrát bez Pythonu.

Výchozích 30 fiktivních obyvatel, česká jména, časové rozvrhy a aktivační vzdálenosti upravíte v game/npc/settings.json. Ruční přiřazení, výkonnostní výsledky a známá omezení popisuje [report V9](docs/V9-obyvatele.md).
