# Žernov V6 — Živé království

Kompletní zdrojový Godot 4.3+ projekt navazující na V5. Rozbalte celý ZIP, importujte `game/project.godot` a stiskněte F5. Python není ke hraní potřeba. Původní data ve `game/generated/` jsou beze změny. Fiktivní dekorace jsou samostatně v `game/assets/v6/`. Nejde o přesné údaje o skutečných zahradách, plodinách ani zvířatech.

## Co je nové
- Osm druhů zvířat s vlastními stylizovanými modely, animovanými končetinami, hlavou a ocasem. Trasy se aktivují pouze v okolí kamery (limit 12/26/45 zvířat podle kvality). Lesní zvěř zrychlí v blízkosti hráče, zvířata střídají chůzi a zastavení. Nejde o navigační AI, zvířata nemají fyzikální kolize a nemohou opustit předem připravenou trasu.
- Zahrady s brankou (otevřený průchod), třemi typy dřevěných plotů, zeleninovými záhony, rajčaty, zelím, salátem, mrkví, květinami a vesnickými rekvizitami. Ploty jsou grafické, nikoli fyzikální překážky. V husté zástavbě se nové zahrady přidají pouze tam, kde je ověřeno volné místo.
- Kukuřice a pšenice na skutečných zemědělských plochách. Druh plodiny je fiktivní. V blízkosti hráče se načítají 3D rostliny v řádcích, v dálce materiál pole. Jaro má nižší vzrůst, podzim zlaté odstíny a zima strniště.
- Nové kreslené fasády, tašky a břidlice, příčky oken, rozšířené parapety a kování dveří. Stávající tvar a kolize domů zachovány. Bohatší vegetace, nové kapradiny, byliny, houby, keře a vylepšená geometrie trávy a větru.
- Zachovány původní režimy kamery, počasí, roční období, den a noc a mapy. Mapa má nově barevně odlišená pole.

## Ovládání
WASD pohyb, Shift běh, mezerník skok, V kamera, Q/E rotace, kolečko zoom, F volná kamera, M mapa, N minimapa, J roční období, K počasí, L posun času, F6 grafická kvalita, F7 automatická kvalita, H nápověda. Na slabších PC začněte nízkou kvalitou (F6 přepíná). Změna kvality ovlivní počty zvířat, trávy a plodin.

## Testování a regenerace
Z kořene projektu: `python -m unittest discover -s tests -v`. Nová vrstva: `python -m tools.v6_art` (vyžaduje závislosti v requirements.txt). Při běžné regeneraci se V6 peče automaticky po V5.

Engine testy na počítači s Godotem:
```
godot --headless --path game --editor --import --quit
godot --headless --path game --script res://tests/smoke_v6.gd
godot --path game
```
V prostředí, kde vznikla V6, nebyl dostupný Godot a přístup ke stažení nefungoval. Nebyla tedy ověřena kompilace GDScriptu/shaderů, skutečný vizuál ani výkon. Datové testy jsou uvedeny v V6-TESTY.txt. Není to AAA produkční grafika ani plně otestované sestavení hry; je to procedurální stylizovaný projekt s novými modely a systémy.
