# Pět plamenů bytí • zpráva o vydání IV

## Přechod na nový scénář

Vstupem je dodaný scénář Patrik II a jeho referenční graf. Na rozdílné číslování hry a dokumentu dávejte pozor při výběru souborů pro nahrávání. Ve hře jde o čtvrtou vývojovou verzi. V této větvi má Ornithus možnost zůstat v jeskyni nebo odejít. Závěr dřívějšího kurníku se už nespouští.

- Prolog, pět kapitol a epilog mají 90 scén. Hra vede po 32 místech interakcí. Příběh přechází od hledítka a tří pozorování přes Martinův rytmus k mechanismu kurníku, sadům a rozhodnutí o jadérku.
- Nabídky u Jana doplňují rozhovory, čtyři pera Strážce úsvitu a nepovinné výpravy. U Jana lze získat radu a pokračovat od rozdělané činnosti. Zůstávají editor obyvatel, dílna, hudba a nástroje pro hlasy.
- Rytmus hraje po šesti dobách při 72 BPM, u improvizace se tempo řídí průměrem kroků. Při meditaci vypadne šestý úder třetího cyklu. Vizualizace dob a možnost přeskočení umožňují pokračovat bez zvuku. Haptiku hra nevyžaduje ani nepoužívá.
- Scénář v Dabing-IV obsahuje 207 mluvených replik hlavního příběhu a 5 Janových rad. Režijní řádky a deník nejsou určeny k nahrávání. Příklady názvů jsou ohen.intro.1.wav a world.free.0.wav. Ve hře je navíc katalog vedlejších dialogů. Balík neobsahuje nově namluvené hlasy.
- Referenční dokumenty a kód v scenar/pet slouží jako předloha pro sestavení, v běžící hře je řídicím prvkem GDScript. Názvy mluvčích a čísla stran jsou převzaté z předlohy. Nové zdroje placených služeb nejsou potřeba. Podklady krajiny, fonty a licence jsou uvedeny v docs. Hudba a výtvarné předlohy jsou z dodaného projektu.

## Kameny, kompas a předměty

Z Troskového nádvoří vede k Žernovu stezka dlouhá 6 552,38 m. Její lomená čára má 300 bodů. V byti/ways.gd se obrátí a z délek jednotlivých úseků se interpolují polohy po 500 m od 0 do 6 500 m. Na koncovém zbytku 52,38 m další kámen není. Kameny jsou dostupné od začátku. Malý model stojí stranou jízdní dráhy. Dosah se měří od bodu na stezce. Jména kamenů slouží herní orientaci.

Při přesunu se znovu kontroluje vzdálenost, výchozí stanoviště, číslo cíle, aktivní svět a to, zda hráč jde pěšky. V podzemí ani při sledování NPC nebo jízdě cesta není k dispozici. Jediná hráčská volba nového začátku vede k Janovi. Staré skoky z deníku, dvojklik v mapě obcí, přesun na souřadnice, Tab, N, Y či J jako zkratky byly v kampani zrušeny. Zůstalo načtení uložené pozice, sousední průchod mezi oblastmi, vchod a východ kurníku a testovací metody pro automatizaci.

Kompas promítá směr do os aktivní kamery. Vzdálenost je vzdušnou čarou k cíli. Šipka při přechodu mezi světy míří k průchodu, na dlouhé stezce dopředu po jejím průběhu a v podzemí za ohyb chodby. Poslední úsek vede směrem k předmětu. Kompas nepočítá objížďku každé zdi, plotu ani stromu. Mimo sledování ukazuje sever. Kliknutí na kámen mimo dosah nabídne sledování směru, hlavní úkol lze znovu vybrat v deníku.

Brašna má nejméně 20 polí. Při naplnění přibývají řady po pěti. Poloha zásobníku je v rpg.slots a počet v rpg.bag. K přesunu slouží tažení i tlačítko s následnou volbou pozice. Chráněné předměty nelze darovat, vyrobit ani spotřebovat cizím úkolem. Hledítko se objeví po interakci u vrby a odložením zmizí. Martin předává dvě paličky, běžné otevření jednu ponechá u západky. Při služebním průchodu zůstanou dvě. List záleží na rozhodnutí Ornithus. Jadérko zůstává u Patrika při volbě uschovat nebo posedět. Inventář zobrazuje i čtyři samostatná pera. Přihrádky a obsah přežívají uložení a načtení.

## Soubory a úpravy

- game/byti/state.gd, project.json a controller.gd řídí příznaky, výběr cíle, kontrolu pozice, předmětů a aktuální revize, odbočky, deník a vedlejší zakázky.
- game/byti/sites.gd, relic.gd, pulse.gd vytvářejí podobu míst, procedurální 3D modely, následky voleb a rytmy. Bag a slot v témže adresáři obsluhují brašnu, popisy jsou v game/rpg/content.json. Vlastní předmět bez speciálního modelu má náhradní krystal.
- game/echo/main.gd, interface.gd, atlas.gd a game/pilgrimage/tracker.gd obsahují začátek hry, navigaci a nabídky. Doplňující změny v game/world.gd, map_ui.gd, npc, wild, pilgrimage, flames a rpg sjednocují vstupy s kampaní.
- Editor.html používá lokální data. Měňte texty, rady, popisky, polohy a cíle. Připravené S01 až S03 umožňují vlastní menší výpravy se zadavatelem a kroky. Neaktivní úkoly se nezobrazují. Příkaz pro převod exportu je v README. Změnu polohy ověřte fyzicky v příslušné oblasti, souřadnicová kontrola sama nedokáže zjistit, zda se objekt ocitl za plotem.
- game/rpg/lines.json je společný katalog pro přiřazení nahrávek. tools/byti.py a tools/recording_pdf.py sestavují data a podklady. Pro PDF je zapotřebí Arial ve Windows nebo DejaVu Sans v Linuxu.
- Nový klíč patrik.fiveFlames verze 1 ukládá historii voleb. Po načtení se platnost ověří přehráním historie bez opětovného udělení odměn. Sloty byti-pout a byti-ohen v uživatelském profilu mají poslední zálohu. Dřívější rozhodnutí z kampaně III se kvůli odlišným větvím nepřevádějí. Před novou hrou si zálohujte rozehranou IV.

## Provedené kontroly

Linux v cloudu, dva přidělené procesory, AMD EPYC 9V74, Godot 4.7.2 Standard, GL Compatibility a softwarové Mesa llvmpipe. Kontroly používají dočasné uživatelské profily. Nespouštějte je nad osobními pozicemi.

- Python unittest discovery v tests dokončil 54 testů bez chyb. Referenční skript Node i Godot graph prošly 900 cest, všech 90 scén a každou definovanou volbu. Jde o pokrytí hran. Kombinací voleb je víc.
- Nad Windows balíčkem spuštěným v linuxovém Godotu prošlo 11 sad. Ways ověřil 80 kontrol startu, rozestupů, skutečných příjezdů, odmítnutí skoku mimo dosah, mřížky, modelů a obnovy. Byti s větví 3 prošel 327 kontrol, včetně použití z brašny, podzemí, dopisu, jadérka, přerušení a epilogu. Graph testuje celý graf, fox chůzi a jízdu, editor_byti úpravy a ochranu uložených dat, export_check otevření editoru a návrat, workshop vlastní obsah. Mix prošel 16 kontrol, patrik 101 a firetalk 515. Passage prošel venkovní lomenou čáru s nulou blokací a ověřil kolizi ohně.
- Testy byti používají u vzdálených míst pomocné přemístění dostupné z testovacího skriptu. Průchod podzemím, přejezdy mezi kameny a průchod venkovní stezkou se ověřují vlastními pohybovými testy. Nejde o ruční odehrání každé možnosti pěšky přes obě oblasti.
- Grafický běh větve 4 v rozlišení 1152 × 648 dokončil 315 kontrol. U obrazů jsem kontroloval čitelnost dialogů, kompas, tůň, bicí, sad, podzemí a konec hry. Grafická kontrola vydaného PCK v 1280 × 720 po synchronizaci testu s prvním obrazem prošla 49 kontrol včetně kliknutí v atlasu. Softwarový ovladač nepodporoval změnu V-Sync. Přímé měření na Windows, poslech na skutečné zvukové kartě a záruka 60 FPS zůstávají mimo tento test.
- V průběhu ověření jsem opravil posun po startu při nulovém pohybu, staré zkratky cestování, duplicitní deklaraci v testu a časování testu prvního vykreslení. Potvrzeno bylo také otevření 88 definic v editoru, uložení v jeskyni a pokračování po závěru. Při prvním načtení detailní mapy může být delší prodleva.

### Opakování kontrol

Příklad pro Linux z kořene projektu po importu v Godotu. Každý běh má vlastní profil. Vyhodnoťte i případné chyby ve výstupu.

```sh
python -m unittest discover -s tests
node scenar/pet/test.mjs
cd game
for name in ways byti graph fox editor_byti workshop mix patrik firetalk; do
  XDG_DATA_HOME="$(mktemp -d)" BRANCH=3 godot --headless --main-pack ../build/Patrik.pck --script "$PWD/echo/tests/$name.gd" || exit 1
done
XDG_DATA_HOME="$(mktemp -d)" godot --headless --main-pack ../build/Patrik.pck --script "$PWD/echo/tests/passage.gd" -- --full
XDG_DATA_HOME="$(mktemp -d)" godot --headless --main-pack ../build/Patrik.pck --script "$PWD/echo/tests/export_check.gd" -- --open-npc-editor
```
