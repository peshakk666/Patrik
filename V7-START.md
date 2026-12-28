# Žernov V7 – Živé cesty

Kompletní zdrojový Godot projekt pro Godot 4.3 a novější. Rozbalte celý archiv do nové složky, v Godotu vyberte Import, otevřete `game/project.godot` a stiskněte F5. Python není ke hraní potřeba. V7 zachovává původní geografii a všechny herní vrstvy V6. Při prvním spuštění může vytvoření všech vizuálních sektorů trvat déle a zvyšuje nároky na paměť. Začněte na střední kvalitě.

## Viditelnost

V6 měla u skupin objektů pevné vzdálenostní limity a redukovala počty instancí podle kvality. V7 používá 96m lokální renderovací dávky s vypočtenými AABB a nezkracuje počty domovních detailů, zahrad, plotů nebo rekvizit. Všech 330 terénních sektorů má stálou geometrii v původním rozlišení 2 m. Trsy trávy a pole mají stejné rozmístění v dálce i zblízka; mění se geometrická složitost, nikoli počet. Stromy používají vzdálenější zjednodušené koruny, s hysterezí. Kvalita ovlivňuje hlavně detail geometrie, stíny, částice, dohled a počet detailně animovaných zvířat. V dálce je stále ořez kamery, přirozená okluze, mlha a viditelnost podle velikosti na obrazovce. Nejde o garantovanou hodnotu FPS.

## Vozidla

36 ovladatelných vozidel, po šesti exemplářích: hatchback, sedan, kombi, pick-up, dodávka a terénní vůz. Parkovací pozice jsou fiktivní, vybrané při okrajích existujících komunikací. První vůz stojí přibližně 4,6 m od výchozí pozice. Na minimapě a velké mapě jsou zlaté značky vozidel. Vozidlo má karoserii, kola, disky, okna, světla a syntetický zvuk motoru. Jízdní model je arkádový CharacterBody3D, nikoli simulátor odpružení či převodovky. Vstup je přes blízkost, vystoupení při zastavení hledá bezpečný bod. Vozidla mají kolize s terénem, stávajícími budovami, ploty, blízkými kmeny a dalšími vozidly; respektují masku vody a hranice mapy. Zaparkovaná auta se sama nepohybují. Žádné interiéry, AI doprava, destrukce, ukládání parkovacího stavu nebo zvuk konkrétního skutečného motoru. První pohled je kamera nad kapotou.

| Klávesa | Funkce |
|---|---|
| G | Nastoupit do nejbližšího auta nebo vystoupit po zabrzdění |
| W / S | Plyn, zpátečka (zpomalení před změnou směru) |
| A / D | Zatáčení |
| Mezerník | Brzda v autě, skok pěšky |
| U | Světlomety |
| X | Obnovit poslední zaznamenanou bezpečnější pozici auta |
| V | Izometrie, třetí osoba / pohled za autem, první osoba / pohled nad kapotou |
| M / N | Velká mapa / minimapa |
| F6 / F7 | Grafická kvalita / automatická kvalita |
| H | Úplná nápověda |

Při řízení je teleport zakázán; před teleportem vystupte. Volná kamera F je dostupná pěšky. Všechna ostatní ovládání V6 zůstávají.

## Živá vesnice

- 650 segmentů zahradních plotů dostalo fyzické překážky; otevřené průchody zůstaly volné. Kolize stromů jsou načítány kolem hráče a vozu. Ostatní malé rekvizity a zvířata nemají fyzikální kolize.
- 1 425 dalších květin a keřů podél zahrad, 260 stylizovaných zahradních luceren reagujících na den a noc.
- 170 motýlů, 65 ptáků s animovanými křídly a drahami letu; motýli v noci a zimě nejsou aktivní. Kouř vybraných komínů, pohyb prádla ve větru.
- Původních 605 zvířat má nyní nepřerušovanou fázi trasy a vzdálené zjednodušené modely. Nejde o navigační AI.
- Barevné kreslené střešní krytiny byly napojeny i na hlavní plochy střech, nejen přesahy.

## Testování

Z kořene projektu: `python -m unittest discover -s tests -v`. Nová dekorativní vrstva: `python -m tools.v7_art`. Data `game/generated/` zůstala byte-for-byte shodná s V6. V7 přidává samostatnou vrstvu `game/assets/v7/` a upravuje GDScript, materiály a vykreslování. Všechny přidané objekty a typy vozů jsou herní fikce.

Na počítači s Godotem spusťte:

```
godot --headless --path game --editor --import --quit
godot --headless --path game --script res://tests/smoke_vehicle.gd
godot --headless --path game --script res://tests/smoke_v7.gd
godot --path game
```

Godot v prostředí tvorby nebyl dostupný, pokus o stažení selhal. Proto nejsou tyto běhové testy spuštěné. Není ověřena kompilace GDScriptu a shaderů, skutečné vykreslení, fyzická jízda ani FPS. Python testy ověřují data a statické vazby, nikoliv chování enginu.
