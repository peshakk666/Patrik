# Technická rozhodnutí a ověření

## Rozsah a souřadnice

Generátor obalí referenční body obou sídel, přidá 500 m okolní krajiny, dalších 200 m rezervy a zaokrouhlí hranici směrem ven na 100 m. Současný obdélník měří 1 800 × 2 700 m. Uživatel může zadat vlastní hranici v UTM 33N. Část zastavěného území okolních sídel spadá do obdélníku také.

Výpočet používá EPSG:32633 a transformaci s pořadím délka, šířka. Střed mapy má E = 519 000 m a N = 5 599 950 m. Herní polohu dostaneme jako X = E − 519 000, Z = 5 599 950 − N. Y zůstává nadmořskou výškou Bpv. Jedna jednotka je jeden projektovaný metr. Mřížkový sever má v oblasti od zeměpisného severu malou úhlovou odchylku příslušnou UTM.

Python transformuje GIS data přes PROJ. Teleport v Godotu používá lokální lineární aproximaci projekce kolem středu mapy. Pro konfiguraci jiné, výrazně větší lokality je třeba přeměřit její chybu. Oba referenční body jsou zahrnuty v testu přesnosti.

## Reliéf, cesty a voda

Společných 901 × 1 351 vzorků Float32 čte Godot přímo. Sektor má až 64 × 64 dvoumetrových buněk a sousedé sdílejí okraj. Trojúhelníky mají stejnou diagonálu jako interpolace výšek v Pythonu. Normály používají vzorky globální mřížky i na hranách sektorů. Kolize vznikají ze stejné geometrie. Aktivní jsou sektory kolem kamery a pod hráčem.

Mapové materiály používají tři bezešvé rastrové vrstvy s výchozím pixelem 0,5 m. Povrchy cest a křižovatek se kreslí přímo na reliéf. Navigační geometrie a identita uzlů zůstávají ve vektorovém souboru network.json. Most má samostatnou mostovku s kolizí, sklon vychází z výšek nájezdů. Propustky mají dvě ústí a skrytou podzemní část toku. Rozměry mostních konstrukcí i propustků jsou odhadnuté. Voda sleduje povrch DMR, hydrologický výpočet hladin a model dna zatím chybí.

## Budovy a vegetace

INSPIRE BU má přednost při prostorovém překryvu. Překryv vyšší než 30 % menší plochy spojí objekt OSM s nejvíce překrytým půdorysem ČÚZK. Jde o geometrickou heuristiku, například ve složitém zemědělském areálu může přiřadit značky sousední části stavby. Přesná hranice mapy ořezává i půdorysy na okraji. Zdrojová výška nebo údaj o podlažích mají přednost před odhadem. Pole attributes, osm_fields, manual_fields a estimated rozlišují převzaté hodnoty, uživatelské přepisy a odhady. Typ domu, proporce a rozměr určují tvar, seed volí barevnou variantu. Sedlová střecha sleduje delší osu orientovaného obdélníku. Komplikované přístavby jsou zjednodušené. Implementované základní tvary jsou sedlový, plochý, pultový, valbový a stanový. V této oblasti ve zdrojích údaj o tvaru střechy chyběl u všech exportovaných budov.

Každý dům je samostatný Node3D s metadaty geo_id. Stěny, základy a střecha mají samostatnou kolizi. Dveře jsou zatím vizuální prvek, interiér má vlastní uzel. Okna a dveře mají omezenou vykreslovací vzdálenost. Sdílené materiály a prostorově seskupené MultiMesh instance omezují náklady vegetace. Ochranné pásmo 2,5 m pokrývá šířku největší koruny kolem budov, vody a cest. Hustota určuje počet kandidátů před prostorovým filtrem.

## Ověřené výsledky pro přiložené podklady

| Veličina | Hodnota |
|---|---:|
| Testovací výřez | 256 × 256 m, 36 budov, 4 sektory |
| Plná mapa | 4,86 km², 330 sektorů |
| Modely budov | 286, z toho 272 půdorysů ČÚZK a 14 doplňujících OSM |
| Délka oříznutých os komunikací | 18,581 km |
| Společné uzly OSM na komunikacích | 51 |
| Mosty / propustky | 2 / 4 |
| Výškový rozsah | 294,552–414,204 m Bpv |
| Chybějící výška / počet podlaží / tvar střechy | 286 / 118 / 286 |

Report pro každý běh kontroluje unikátní ID, odchylku hranic po převodu do herních souřadnic, opakované souřadnice společných uzlů a transformaci tam a zpět. Testy dále ověřují sektorové hrany a skutečné kolize v běžící scéně. Sdílený uzel znamená návaznost zaznamenanou v OSM. Rozdělené sítě lesních cest nebo slepé ulice mohou být správné. Přesnost převodu se vztahuje ke vstupní geometrii. Úplnost skutečného stavu v terénu nebyla ověřena místním šetřením.

Godot 4.7.2 stable načetl zdrojovou scénu i vyexportovaný balík PCK v režimu headless na Linuxu. Testovací skript zkontroloval kontakt hráče s terénem, stěnu domu a dosednutí po teleportaci. Grafický výkon a nativní Windows EXE nebyly měřeny.

## Regenerace

Každá vrstva má otisk vstupů. Změna mřížky vyžaduje úplnou generaci. Generátor sestaví novou verzi v dočasném adresáři, validuje ji a přepne adresář výstupů. Souběžné zápisy blokuje soubor .generated.lock vedle výstupu. Po tvrdém ukončení procesu tento soubor odstraňte až po ověření, že už žádná generace neběží. Vlastní scény a přepisy leží mimo pracovní adresář generátoru.

## Výtvarná aktualizace

Terén kombinuje původní mapové masky s opakovatelnými detailními texturami v metrickém měřítku. Materiály budov mají UV souřadnice vypočtené z roviny každého trojúhelníku. Komíny, okenní křídla, dřevěné dveře, omítka a pálená krytina používají lokální textury, které lze znovu vytvořit příkazem `python -m tools.art`. Jde o výtvarnou interpretaci povrchů. Listnaté koruny používají sdílený fasetovaný model s probarvenými vrcholy a deterministickým natočením. Hráč má členěný model s batohem a animací končetin podle směru a rychlosti pohybu.

## NPC v dodané verzi V8

Stav obyvatel sdílí kalendář V8. Statická navigace je samostatný derivát geometrie mapy. Při blízkém pohybu rozhoduje fyzika scény. Důvody, ověření, konfiguraci a limity popisuje [report V9](V9-obyvatele.md).


## V10 a ruční úpravy obyvatel

Verzovaný JSON uchovává definice a seznam odstraněných výchozích ID. Herní pozice verze 2 uchovává živý stav a snímek aplikovaných definic pro sloučení po restartu. Verze 1 se načítá se starými výchozími hodnotami. Všechny obrazovky editoru pracují nad kopií vybrané definice. Změny vzhledu používají stejný model a shader jako scéna. Režim úprav povoluje explicitní uživatelský argument. Projekt zachovává původní aplikační název Godotu kvůli nalezení starších pozic.


## V11 a vzhled staveb

F8 i viditelné tlačítko vstupují do jediného vývojářského editoru na vyžádání. Stávající síť pěších cest a geometrie budov dál určují polohu vchodu i tvar domu. Samostatné povrchy stěn a štítů umožňují přiřadit rozdílné sdílené materiály při zachování téhož kolizního tvaru. Náhled referencí posloužil při návrhu vlastního procedurálního materiálu.

## ELOHIM

Dvě rozlišení výšek (2 m pro V11 a 3 m pro rozšíření) přepojuje lokální transformace UTM a přepnutí scén. Tím se zachovají ruční půdorysy, kolize, vozidla a navigace obyvatel V11. Nová krajina používá výšku z týchž dvou trojúhelníků jako vykreslená síť. Překážky řeší tělesa na vrstvě 1, terén pro fyzikální dotazy má vrstvu 16. Schody mají vlastní diskrétní profil. Vizuální a skutečnou polohu tras kontrolují testy passage a guide. Podrobnosti viz ELOHIM.md.

## Patrik II

Venkovní lokace používají převod předchozí hry, kurník je samostatně sestavená podzemní scéna s lokální dráhou. Pozastavený povrch zůstává v paměti. Při návratu se jeskyně uvolní. Editor, pozice a základní data mají oddělené úložiště. Stavové přechody úkolů podle událostí ověřují pořadí a potřebné předměty. Spřežení využívá podvozek stávajícího vozu. Zvuk používá jediný hudební proud, oddělený hlas a relativní útlum. Transportní rozhraní pro lokální dabing je volitelné.

## Patrik III
Rozhovory u ohně doplňují stávající kapitoly. Cesta.gd dál rozhoduje o podmínkách a dokončení plamene. Pohled na tůň, zvukové srovnání, naslouchání a změny v sadu obsluhuje zkousky.gd. Stav pokusů, osobní odpovědi a výpravy patří do memory.jan. Zákrok v komnatě po závěru je součástí rpg.choices a nemění původních jedenáct fází. Dabing využívá původní frontu. Kniha a píseň mají samostatné odkazy, aby i při úpravě hry zůstal dohledatelný původ věty. Podrobnosti viz Jan.md.

## Patrik VIII · obnova cesty 8.0.1

Soubor světa zůstává ve formátu 1. Volitelný údaj `serial` rozliší dva zápisy v téže sekundě. Pohled na obec je v `village_view`, měřítko jeskyně v `memory.rpg.cave.zoom`. Příběh dál ověřuje přehrání historie v `byti/state.gd`. Pomocný modul `echo/save_files.gd` před výměnou kontroluje obsah nového souboru a zachovává dvojici pozic pro každý druh uložení. Nečitelný soubor lze bezpečně odsunout po obnově jeho zálohy. Záznam s vyšší neznámou verzí se nezmění.

Scénu pozastavuje i běžná nabídka přes Esc. Ovládání v pauze přebírá vrstva rozhraní a hudební přehrávač zůstává dostupný. Vnější atlas promítá podzemní cíle na vstup do kurníku. Kompas pod zemí vychází z místního tvaru chodby.

## 8.1.0 · Jabloňové lány

`game/lany/map.json` obsahuje příslušnost ke gridu, obrysy s otvory, říční profily, změny navigace a potlačené dekorace. Přepočet je offline. Dva proudy zlib jsou pole float32 little-endian. Záznam stromu má 5 čísel (X, Z, varianta, měřítko, úhel v radiánech). Buňka koryta má 51 čísel (index, 25 dvojic výška a maska). Původní síť 2 m zůstává mimo kapsy s jemnější sítí. Kódování čtou `grove.gd` a `channel.gd`. Polohu herního světa vkládá atlas jednou přes ORIGIN. Uložené pozice zůstávají ve stejném formátu. Vlastní body, vizuální efekty a oznámení u břehu nepřidávají příběhové příznaky.
