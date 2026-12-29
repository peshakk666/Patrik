# Ověření verze VII

### Výchozí stav a prostředí

Výchozí revize 3bc52bd byla před změnami ověřena sadami graph, veil, byti, ways, fox, editor_byti, mix, smoke, patrik, glades a export_check. Všechny skončily s kódem 0. Profily pro zkoušky vznikly v izolovaných složkách. Pro obnovu byl použit pouze syntetický průchod. Žádné skutečné uživatelské pozice se nepoužily.

Testovací stroj měl Linux Debian 13, procesor AMD EPYC 9V74, limit dvou CPU a 8 GB RAM. Godot 4.7.2 Standard, GL Compatibility, Mesa llvmpipe 25.0.7, OpenGL 4.5, virtuální displej, zvuk Dummy. Grafiku vykresloval procesor. Cílová platforma je Windows x64.

### Skutečně provedené zkoušky

| Oblast | Výsledek |
|---|---|
| Příběhový graf | 900 průchodů, 90 scén, žádná vynechaná hrana, 0 chyb |
| Kampaň byti | Větve 0, 1, 2 prošly 350, 348 a 342 kontrolami včetně uložení a obnovy. Pro vzdálená místa používá test pomocné přesuny. |
| Ovládání a deník | 72 kontrol bez chyby. Pozastavení, návrat, nepřijatý úkol, přepis rozhovoru, návrat z mapy, konflikt a druhá klávesa po načtení, režimy navigace, pět světel, uvolnění bodu u zdi. |
| Rozměry UI | 1280 × 720, 1366 × 768, 1600 × 900, 1920 × 1080 a 2560 × 1440. Testováno rozložení sedmi záložek v Godotu s logickým plátnem 1440 × 810. Vizuální snímky 1280 × 720 a 1600 × 900. |
| Hrad a labyrint | 29 222 kroků přes move_to a kolize, 3 061,89 m bez uváznutí. Obě hradní větve nahoru i dolů ve dne i v noci, vstup na první nádvoří, cesta do kruhu, zkratka, všechny trasy TRACKS, vyhlídka, jeskyně a návrat k ohni. Detekce blokace po třech krocích bez postupu. |
| Dosavadní cíle | footpaths dosáhl 37 objektů, 9 631 kroků, 722,43 m. Zahrnuje plánování obchůzek a různé výchozí body. Samostatný passage prošel souvislou pěší trasu podle GIS 6 551,99 m bez blokace. |
| Schopnosti | veil 105 kontrol, s připravenou starší pozicí 107 včetně ochranné kopie. Skok asi 0,67 m, krátký přelet 3,65 m. Test v předvolbě VI včetně vypnutí a obnovy navigace. |
| Kameny a inventář | ways 84 kontrol včetně rozestupů 14 kamenů, cestování, předmětů, změny slotu, obnovy a ochrany před zahozením |
| Další systémy | smoke 16, patrik 101, mix 19 kontrol. fox prošel rozložení VI i test běhu v VII, jízdu, brzdění, navigaci a obnovu v sedle. Prošly glades, editor_byti a otevření editoru s 88 definicemi. |
| Regrese mimo Godot | 61 testů unittest. V scenar/pet prošly test.mjs, integration.test.mjs a web.test.mjs včetně offline scénáře a návratů. |

### Opakování a paměť

Při 36 otevřeních menu bylo po 12., 24. a 36. návratu stejně uzlů. V samostatné sérii cycles_vii proběhlo 12 cyklů se všemi čtyřmi předvolbami a postupně 12 volbami počasí. V každém cyklu hra cestovala mezi prvním a posledním kamenem tam i zpět, přesunula se ke Katedrále, aktivovala zrak, otevřela záložku, uložila stav, načetla ho a vrátila se k ohni. Kontrola proběhla po ustálení na nízké kvalitě. Počet uzlů ve stromu byl vždy 4 207. Hlášená statická paměť Godotu byla 949–963 MB. Čítač uzlů mimo strom kolísal mezi 31 777 a 33 020 při různých nastaveních obce a opakovaně se vracel ke stejné hodnotě. Zkouška nezaručuje absenci úniku při mnohahodinové hře.

### Měření před a po

Rozlišení 960 × 540, nízká předvolba, stejné čtyři pohledy, tři snímky na ustálení a dalších osm po skutečném vykreslení. Před změnou běžela VI ze zdrojů, po změně VII z výsledného PCK ve stejném linuxovém Godotu. První čas zahrnuje vytvoření scény a spuštění kampaně. Hodnoty paměti jsou OS.get_static_memory_usage v desetinných MB. Sektor měří synchronní přesun a dokončení fronty terénu. Všechny dvojice jsou VI → VII.

| Místo | FPS | Průměr ms | Nejpomalejší ms | Paměť MB | Vykreslovací volání | Sektor ms |
|---|---:|---:|---:|---:|---:|---:|
| Oheň | 3,86 → 6,21 | 259 → 161 | 328 → 192 | 282 → 290 | 509 → 517 | 0 → 0 |
| Les | 4,73 → 5,77 | 211 → 173 | 246 → 191 | 290 → 297 | 211 → 215 | 209 → 256 |
| Martin | 4,00 → 5,28 | 250 → 189 | 317 → 240 | 290 → 299 | 436 → 466 | 62 → 79 |
| Krajina | 5,67 → 8,76 | 177 → 114 | 207 → 144 | 289 → 298 | 101 → 116 | 55 → 145 |

Vytvoření hry trvalo 6,839 → 8,119 s. Poslední dva sloupce ukazují vyšší cenu nové geometrie. Výsledky FPS jsou malé vzorky ovlivněné vytížením hostitele a mezipamětí. Nelze je přenést na běžnou GPU ani z nich dovodit garantované zrychlení. V grafickém prostředí ovladač nepovolil změnu V-Sync. Nezjistili jsme chybu překladu shaderů.

### Co zkoušky odhalily

- První trasa končila o zeď u východních schodů a u krystalu Katedrály. Po změně koridorů a umístění překážek byl celý test chůze zopakován.
- Na původních panoramatech se pod horizontem ukazovaly pruhy a u druhé brány zeď zakrývala dění. Doplněn je hrubší terén, upravená obloha a lokální průhled materiálem. Snímky vedly i k použití stejného průhledu ve starším Martinově kruhu. V některých úhlech stále zůstává viditelný rastr, části ozdob a překryv siluet. Pomůže otočení pohledu.
- Konflikt odpočinku a meditace po pátém plameni byl opraven. Znovu prošly smoke a veil. V VII už běh se Shiftem nespustí nástroj obce místo běžné akce. Vyzkoušeno otevření schopností a přepnutí minimapy.
- Při ukončení části běhů veil vypsal Godot varování o dvou instancích ObjectDB. Opakování s podrobným výpisem a běžné ukončení exit_test nad posledním PCK proběhly bez varování. Příčina není prokázána a varování nebylo vypnuto.

### Distribuce a omezení

Windows Desktop export vygeneroval PE32+ x86-64 a samostatný PCK. Na Linuxu bylo pomocí --main-pack v průběhu sestavení ověřeno načtení scény, editor, trasy, nabídka, příběh, schopnosti, inventář, spřežení a zvukové události. Po poslední úpravě materiálu u Martina prošly znovu smoke, labyrinth, codex, veil, byti s větví 0, export_check, graph, footpaths, passage, ways, fox, editor_byti a mix. Snímky z poslední kontroly pocházejí i z tohoto PCK. Dálkový záběr hradu a pohled za druhou branou jsou kontrolní perspektivní kamery uvnitř scény. Běžné hraní je ortografické, kromě vyhlídek.

Zde nebyl k dispozici Windows ani Wine. Nativní EXE, skutečný zvuk a jeho směrování, fyzická klávesnice ve Windows, všechny ovladače grafiky a dlouhá hráčská sezení zůstávají k ověření. Rozložení všech dialogových panelů v každém rozlišení a každý bod v otevřené krajině nebyly ručně prověřeny. Automatické průchody užívají skutečné kolize, avšak dávkují pohyb mezi fyzikálními snímky. Všechny volby dialogu ověřuje graf, ne ruční proklik každé větve.

### Reprodukce na Linuxu

```sh
godot --headless --path game --import
bash tools/test_vii.sh
BRANCH=1 bash tools/test_vii.sh byti
BRANCH=2 bash tools/test_vii.sh byti
VI_PACK="$PWD/build/Patrik.pck" bash tools/test_vii.sh codex labyrinth export_check
python -m unittest discover -s tests
(cd scenar/pet && node test.mjs && node integration.test.mjs && node web.test.mjs)
```

Pro grafické měření vytvoř prázdný adresář pro snímky a nový profil. Použij běžící displej.

```sh
export DEST="$(mktemp -d)"
VI_ISOLATED=yes XDG_DATA_HOME="$(mktemp -d)" XDG_CONFIG_HOME="$(mktemp -d)" godot --path game --audio-driver Dummy --resolution 960x540 --script res://echo/tests/bench_vii.gd
```
