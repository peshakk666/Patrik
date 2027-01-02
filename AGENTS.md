# Žernov

Projekt používá Python 3 a GDScript pro Godot 4. Příkazy v README se spouštějí z adresáře s tímto souborem.

- Zdrojem pravdy pro převod souřadnic je tools/geo.py. Výšky jsou v metrech Bpv. Udržujte společné vzorky na hranicích sektorů.
- Zachovejte stabilní ID ČÚZK a OSM. Odhady patří do metadat budovy. Při změnách generátoru ověřte i starší soubory v lokální cache.
- Ručně vytvořené scény patří do game/custom. Generátor pracuje pouze s výstupními adresáři a explicitně vybranými vstupy.
- Před předáním spusťte Python testy a fyzikální test Godotu podle README. Syntetické vstupy mají místo v tests.
- Velká zdrojová data a vygenerovanou mapu uchovávejte mimo Git. Změny formátu zaznamenejte v docs/rozhodnuti.md.

## Obyvatelé
Výchozí geografická a grafická verze je V8. Pěší graf se peče příkazem `python -m tools.village` po změně vstupů. Ruční obyvatele uchovávejte v game/custom/residents.json. Pro test dveří použijte izolovaný Godot user adresář a game/tests/smoke_npc.gd. Manuální i vygenerovaná jména jsou fiktivní.


## Editor V10

Změny definic validujte v game/npc/definitions.gd. Výchozí definice, lokální uživatelské úpravy a běhové pozice mají samostatný životní cyklus. Graf dialogu a formulář odpovědí sdílejí jediný koncept. Náhled používá stejný Person jako obec. Smoke test editoru spouštějte v izolovaném uživatelském adresáři s přepínačem `-- --npc-editor` a podruhé bez něj. Podrobnosti jsou v docs/V10-editor.md.


## V11

Vstup do vývojářského režimu spravuje game/npc/editor_entry.gd i při běžném spuštění. Testujte F8 s parametrem i bez něj. Podoba domu se vybírá podle stálého ID v game/assets/v11/house_style.gd. Po změně materiálů spusťte game/tests/smoke_houses.gd. Distribuce obsahuje importní nastavení nových textur kvůli mipmapám.

## ELOHIM

- Vstupem je game/echo/elohim.tscn. Původní world.tscn načítá main.gd ve stejném projektu. Nepřepisujte game/custom, data hráče ani starší soubory V11. Archiv původní V11 je návratový bod.
- V krajině platí X = E − 516356, Z = 5596086 − N, Y = Bpv − 472. V11 má vlastní referenci. Při přechodu použijte ORIGIN. Změny rastru ověřte v tools/build.py a landscape.gd včetně měřítka, triangulace a švu.
- Pro novou mapu používejte python tools/build.py. Necommitujte data/raw, .godot, build ani velké vygenerované rastry. Měňte verzi uložené pozice pouze s bezpečnou migrací. ID trosky.svedek.01 je vyhrazené.
- Před vydáním zopakujte testy v docs/ELOHIM.md s izolovanými uživatelskými daty. Testy zapisují pozice. Ověřte CLI editoru, titulní scénu v grafice, mapu, dialog, průchod bránou, Windows export a licence. Neměřte výkon grafiky v headless režimu.

## ELOHIM III
- Příloha je archivovaná v predloha. Jediným vstupním projektem vydání je game/project.godot. Pro změny kapitoly upravujte game/flames. Herní save obsahuje memory.flames. Nezaměňujte pořadí zkoušek ani ID ve vydaných pozicích.
- V režimu pilgrimage přidává npc/procession.gd duchy do stávající simulace. Vyhrazená řada duch-0001 a další má vlastní model i náhled, ale společnou navigaci, editor a perzistenci. Zachovejte ruční definice a nepřepisujte uživatelská data při testu.
- Nové testy s odděleným user:// popisuje docs/ELOHIM-III.md. Při kontrole vstupu používejte vždy novou událost myši a počkejte na fyzikální snímek. Souřadnice kapitoly jsou lokální pro příslušnou scénu, převod mezi scénami používá ORIGIN.

## Patrik, cesta za Elohim

Aktuální základ je game/project.godot. Pro vydání používejte Godot 4.7.2 Standard a exportní profil Windows Desktop. Výstup má dvojici Patrik.exe a Patrik.pck. Předlohy v predloha/ a predloha-patrik/ jsou archivní kopie.

- Pilgrimage, plameny, běžné vztahy obyvatel a editor mají odlišné formáty uložení. Zachovejte pořadí čtyř per, pěti zkoušek, dvojic duší a deseti obřadů. Nové indexy přidávejte na konec nebo migrujte data.
- Převod mezi mapami využívá echo/main.gd ORIGIN. Před přidáním kamene ke stezce ověřte mapu průchodu, navigační graf obce a sklon. Objekty obce vázejte na lokální výšku.
- Ponechte v exportu flames/*.json, echo/map, generovaná data, obrázky, písmo, MP3 a note.wav. Zkontrolujte export přes --main-pack podle docs/Patrik.md. Zvukový test bez parametrů načítá dodanou skladbu. Parametr za -- slouží pouze pro cestu k náhradní MP3.
- Testy zapisují pozice. Použijte oddělený profil. Při úpravě čtení porovnejte citace s vydáním Jan Lajner, ELOHIM 2026. Držte je oddělené od vlastních rozhovorů.

## Patrik II • rozšíření RPG

- Změny stavu hry provádějte přes game/rpg/core.gd. Paměť rpg a wilderness rozšiřujte aditivně. V game/wild/index.gd zachovejte pořadí mýtin. Index 28 je přechod do jeskyně. Propustnost a připravenou pozici spřežení zkoušejte v obou soustavách.
- Balíček musí obsahovat rpg/*.json, wild, dabingový manifest a původní média. Respektujte ID replik, včetně číselných voleb. Po změně scénáře spusťte python tools/voices.py a porovnejte ID s minulou verzí. Nepřibalujte soukromé nahrávky a lokální modely bez ověření práv.
- Hru zkoušejte s novým uživatelským adresářem. Testy mix, coop, fox a workshop přepisují data testovacího profilu. Před uvolněním Windows sestavení opakujte i nad výsledným balíkem. Nepřepisujte otevřený PCK. Zkontrolujte štítky atlasu se zapnutým rendererem.
- Správu hudby ponechte v pilgrimage/music.gd. Ztišení, frontu a obnovu replik spravuje rpg/voice.gd. K otevírání atlasu a brašny používejte vstupní obsluhu v echo/main.gd, aby se stisk nezpracoval ve dvou vrstvách.

## Patrik III • Jan a pouť
- Postup a zdroje viz docs/Jan.md. Neupravujte ručně sestavené lines.json a rozhovory.json. Použijte scenar/, příběhová JSON a python tools/voices.py. Nové ID udržte stabilní a zachovejte archiv scenar/v2.json.
- Texty q a e pocházejí z knihy. Úryvky s označením s odkazují na píseň. Úpravy herních vět nesmějí změnit označené zdroje. Nevkládejte celé soukromé PDF do balíku.
- Ponechte jeden stav plamenů, jeden stav per a jeden záznam o kurníku. Uchovejte kompatibilitu starých pozic. Doprovod nesmí přidělit druhé pírko ani nechat Ornithus ožít.
- Vedle dosavadních testů spusťte firetalk, chapter, patrik a coop. V coop vyzkoušejte i hodnoty proměnné prostředí BRANCH hand, door a edge. Pro každý test nastavte vlastní XDG_DATA_HOME v Linuxu.

## Patrik IV • původní pravidla kampaně

- Vstupem je game/echo/elohim.tscn. Předchozí pokyny pro III používejte jen pro nezměněné subsystémy. Hráčská cesta začíná u Jana v echo/main.gd na START. Zkratky v testovacích skriptech nesmějí být propojené s uživatelským rozhraním.
- Scénář v scenar/pet/quest.json je předloha. Pro nové vydání vycházejte z editovaného game/byti/project.json a pracujte na kopii. Neměňte ID mluvčích, voleb a uzlů. Knižní citáty zachovejte. Nikdy nezaměňujte instrukce režie za dabing.
- Stav hry mění byti/state.gd až po kontrole polohy, předmětů a revize v byti/controller.gd. Výbavu příběhu obnovujte z platných voleb. Ukládejte pouze ID v rpg.slots a množství v rpg.bag. Nová kampaň má předponu byti-.
- Cestovní kameny používají délku stezky v UTM, kompas stejnou geometrii. Souřadnice obcí posouvejte právě jednou o ORIGIN. Podzemí má vlastní osu hloubky. Ověřte vždy první a poslední kámen, hranici světů a oba režimy kompasu.
- Před vydáním postupujte podle docs/Patrik-IV.md. Pro každý test použijte samostatný profil. Do distribuce nepatří uživatelská data, lokální mezipaměť, vývojářské klíče, volné zdrojové rastry ani záznamy testů.

## Patrik V • scénář 2

- Pro kampaň má přednost scenar/pet/START.md. Výchozí konfigurace je defaults.json, upravitelná project.json ve stejné složce. game/byti/project.json sestavuje tools/byti.py. Pole ref vždy rozbal přes první výskyt. Ověř 90 scén, 146 voleb a 200 nahrávek včetně pěti rad.
- Pro herní události volej State.apply_event po ověření hry v controller.gd. _step slouží pro tento přechod a obnovu. Překreslení UI a kroky S nesmí znovu spustit hlas scény. Změny ID a pořadí vyžadují migraci. Staré byti- pozice jsou pouze pro čtení. Ukládej do byti2-.
- S01 až S03 ponech vypnuté. Zkušební úkoly patří do testů s vlastní složkou uživatele. Nepřipojuj dřívější plameny jako další cestu k postupu. Pouť peří a příběhy obyvatel zůstávají samostatné.
- Spusť kontroly podle docs/Patrik-V.md. Před exportem ověř obnovu volby u vzdáleného objektu, návrat pro radu, alternativy scén 48 a 80 a průchod po epilogu.

## Patrik VI • Svět za závojem

- Zachovej jméno aplikace kvůli user://. Nové funkce připojuj k hlavní scéně echo/elohim.tscn. Přednost mají aktuální testy a postupy v docs/Patrik-VI.md. Při testech používej vlastní prázdnou složku XDG_DATA_HOME. Pro migraci smíš kopírovat jen syntetický výsledek staré testovací sady.
- Plameny čti z byti/state.gd, pera z pilgrimage/journey.gd. Nepřidávej druhou sadu příznaků. Nové otisky přidávej ve veil/spiritual_objects.gd s trvalým klíčem, herní oblastí, místní polohou, úrovní, názvem a textem. Ve stavu observatory.veil ukládej výsledky akcí. Do pozice neukládej uzly, vstupy, přechodové ani fyzikální stavy.
- Pro automatické doporučení používej tracker.suggest. select_goal je určen pro výslovný výběr. Režimy T musí obsluhovat stejně kompas i značky. Žádné volání cestovních testů z herního ovládání.
- Zrak nesmí přepisovat Engine.time_scale, mluvené hlasy ani nastavení zvuku hráče. Ověř v Compatibility rendereru, při vypnutých efektech, s ovládáním držet i přepínat a v nové i obnovené hře.

## Patrik VII • Labyrint vědomí

- Vstupní scéna a jméno aplikace zůstávají stejné. Pro ovládání má přednost docs/OVLADANI.md. Běžné akce přidej do labyrinth/bindings.gd v obou rozloženích. Nápovědu získávej přes keys.key. Potvrzení nesmí zároveň spustit druhou akci.
- Deník v labyrinth/logbook.gd je odvozený pohled. Při čtení historie nepouštěj vedlejší účinky, dabing ani nové přechody. Problém oprav u zdroje, pokud se objeví nepřijatý úkol nebo se bez hráče obnoví navigace.
- V labyrinth/maze.gd neměň pořadí stávajících míst P a jejich indexy v záznamech stone_. Ověř nové průchody proti TRACKS, kolizím a výškám v castle.gd. Výhled se musí zavřít zpět do ortografické kamery. Vzdálené kulisy nejsou fyzický povrch.
- Na Linuxu spusť bash tools/test_vii.sh. Pro export použij VI_PACK s absolutní cestou k PCK. Používej izolovaný profil i pro ruční měření. Výsledky a rozsah testů zapisuj do docs/TEST-REPORT.md. Předešlé návody zůstávají pro stará vydání.

## Patrik VIII • Ozvěny krajiny

- Zachovej pořadí wild/index.gd a vazbu na odpovídající řádek wild/stories.json. V poli 28 vede interakce přes západku. Pole 0, 2 a 31 používají scénické detaily v wild/motif.gd. Rozlišuj seen, visits, found a meetings. Návštěva není odměna a setkání nesmí spotřebovat základní akci místa.
- Obě nové výpravy používají rpg/content.json, rpg/core.gd a rpg/echoes.gd. Přechody potvrzuj přes event se správným místem a předmětem. Nepřidávej druhého Martina. Při změnách migrace ověř uložené verze 1 i 2 bez přístupu k profilu hráče.
- Nové repliky upravuj v scenar/ozveny.json. Zachovej klíče kraj.* při regeneraci katalogu a oddělené listy Dabing-VIII. Needituj ručně odvozený katalog hlasů.
- Spusť bash tools/test_viii.sh. Úplná sada obsahuje i VII. Ověř obě větve BRANCH a při výměně PCK zopakuj dotčené sady s absolutní cestou v VI_PACK. Na přenos mezi verzemi použij bash tools/qa_viii/migrate.sh stary.pck novy.pck. Před měřením vypni ostatní vykreslovací testy.

### Oprava 8.0.1

- Při úpravě hlavního menu, mapy, vstupů a uložení spusť také `bash tools/test_viii.sh playability`. Je součástí úplné sady. Používej výhradně nový testovací profil. Test záměrně vytváří neplatné soubory.
- Simulaci v pauze a nápovědě zastavuje `interface.suspend`, klávesy do světa přeposílá vrstva UI a při návratu obnoví běh `book.detach`. Ověř Enter, Esc, H i změny záložek.
- Neměň název složky user://. Záloha patří ke konkrétnímu slotu. Nikdy automaticky nenahrazuj neznámou verzi. Vstup do podzemí vykresluj v souřadnicích povrchu, navigaci uvnitř v lokálním prostoru.

## Patrik VIII 8.0.2
- `wilderness.claimed` ukládá samostatné předměty. Starou pozici bez tohoto klíče inicializuj kopií `found`, nikdy z množství v brašně. Setkání 32-2 nech opakovatelné a odměnu jednorázovou.
- Podzemní navigaci počítej přes `tracker.cave_leg`. Zachovej náhled deníku bez změny zaměření kompasu.
- Nové testy `returns` a `approaches` jsou součástí úplné sady VIII. Pro ukázku bubnu použij `DRUM_DEMO=/tmp/Buben.wav bash tools/test_viii.sh mix`. AudioStreamWAV musí zůstat v PCM bez komprese.

## Patrik VIII 8.1.0
- Při změnách geometrie obcí opravte společný zdroj v `tools/lany.py` nebo `tools/tisovka.py`. Přepočtěte celý malý balík `game/lany` příkazem `python -m tools.lany` a zkontrolujte `tests/test_lany.py`. V5–V7, questové stromy a původní výšky se nepřepisují. Dodržte pořadí dekorací, platnost indexů závisí na něm.
- Ponechte `lany/*.bin` a `lany/*.json` ve Windows exportu. Proveďte testy `tisovka` a `lany` i nad PCK. Před obnovou z 8.0.2 viz `docs/qa/lany/README.md`. Ukázky tras jsou pouze v testovacích skriptech.

## IX · Paměť krajiny
- Sedm výprav přidává záznamy `path_*` do stávajícího `rpg/content.json`. Neměň původní ID míst, definic ani záznamů `rpg.log`. Výprava, náhodný zápis, staré setkání a jednorázová odměna jsou čtyři nezávislé události. Vždy ověř vzdálenost, oblast a pěší režim. Při pouhém zobrazení stránky neměň postup nebo vybrané sledování.
- Při obnově sektoru vytvářej následky z `rpg.choices`, zápisy z `wilderness.recollections`, značky z `wilderness.marks`. Hráčovy souřadnice značek jsou globální X/Z. V atlasu se nic neteleportuje. Při psaní v LineEdit musí být klávesy atlasu neaktivní.
- Vlákno přípravy terénu pracuje s daty odpojeného uzlu. Mesh, MultiMesh a strom scény měň až na hlavním vlákně. Před předáním obci nebo uvolněním vždy dokonči či zastav přípravu. Změny sleduj ve `tools/qa_ix/vstup.gd`.
- Spusť `bash tools/test_ix.sh`. Pro rychlou kontrolu této kapitoly použij `bash tools/test_ix.sh memory_ix controls_ix`. Ověř také export s `VI_PACK` a syntetickou migraci podle `docs/TEST-REPORT.md`. Kontrolní snímky pořizuj jen s novým XDG profilem a vlastní složkou IX_SHOTS.

## IX · Sedm hlasů 9.1

- Původní `rpg.log` a `choices` jsou autoritou pro dokončení a větev. Další návrat nevytváří druhý úkol. Čas posouvej pouze v aktivním venkovním světě. Do `heard` zapisuj ID v pořadí poslechu. Formát JSON při zápisu třídí klíče slovníků.
- Výjevy se vytvářejí a uvolňují s místem v `wild/field.gd`. Každé má nanejvýš jeden uzel Navrat. Při čtení knihy, přehrání náhledu nebo otevření mapy neuděluj odměnu a nepřepínej sledování.
- Projdi `bash tools/test_ix.sh homecomings_ix memory_ix controls_ix`. Ověř obě větve každé výpravy a čtení starší pozice přes `tools/qa_ix/navraty.gd` podle testovacího reportu. Žádné skutečné pozice hráče. Snímky pořídí `tools/qa_ix/sedm_hlasu.gd` s vlastním profilem a IX_SHOTS.

## IX · Plynulost a průchody 9.2–9.3

- Pro změny terénu spusť `bash tools/test_ix.sh terrain_ix lany approaches`. Zachovej diagonálu výškového pole, přesnou půlmetrovou síť Tisovky a fyzické okolí hráče i sledované postavy. Po změně scény zahoď neinstalovanou výzdobu. Z pracovního vlákna nepřidávej uzly do živého stromu.
- Pro opravy úkolů spusť `bash tools/test_ix.sh consistency_ix workshop recovery_ix`. Opakuj `recovery_ix` s BRANCH 0, 1, 2, 4, 5, 6, 7. Při odevzdání ověř počet každé položky i místo a fázi ještě před první změnou. Při přechodu mezi světy ulož až výslednou polohu.
- `bash tools/test_ix.sh endurance_ix` měří zrychlenou simulaci vzdálených obyvatel. Pro blízké použij samostatně `tools/qa_ix/obec.gd`. Každé měření spouštěj s novým dočasným profilem podle docs/TEST-REPORT.md. Časy jednotlivých operací nepřepočítávej na FPS.

## IX · Obraz a zvuk 9.4–9.6

- Zachovej GL Compatibility. Světlo obce upravuj v game/weather.gd. Volba atmosféry nesmí posouvat čas úkolů a obyvatel. Vynucený déšť má přednost. Hladinu, kameny a terén kontroluj i ve vykreslené hře, protože režim headless nezachytí chybu kompilace grafického programu na GPU.
- Spusť `bash tools/test_ix.sh spirits lighting_ix polish_ix mix` a při změně grafiky porovnej záběry podle docs/qa/ix6/README.md. Pro kontrolu zvukových smyček použij v grafické relaci skript tools/qa_ix/smycky.gd s dočasným profilem, VI_ISOLATED=yes a zvukovým ovladačem Dummy.
- Ověř nové i původní ovládání myši. Tlumení výšky kamery se týká jen zobrazení. Pro interakce, zakrytí postavy a stín pod pařáty používej skutečnou polohu postavy.
