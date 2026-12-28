# Patrik, cesta za Elohim • Lišky a Platónův kurník

Hratelná vývojová etapa II pro Windows 10/11 x64. Projekt používá Godot 4.7.2 Standard. Hra funguje bez sítě. Přehled ovládání je v hlavní nabídce i během pauzy. Před instalací si uchovejte předchozí ZIP a zálohujte uživatelský profil. Rozbalte do nové složky, ponechte vedle sebe Patrik.exe a Patrik.pck a spusťte Patrik.exe.

## Prvních pět minut

1. **Nová cesta → Probuzení v Sýkořicích**. Pod Jabloní dvou ocasů otevřete brašnu klávesou I. Prozkoumejte jabloň přes Enter. U blízké Studánky liščích stop začíná úkol Žízeň kořenů. Vodu v brašně přineste zpět.
2. **K** přivolá na volné místo spřežení a usadí vás na vůz. Řiďte pomocí W, S, A, D. Mezerník brzdí, U rozsvítí světla, O zapíská, X vůz srovná. Zastavte a stiskněte znovu K, než otevřete deník nebo něco seberete. Z obce se na lesní cestu dostanete přes Y, do obce přes J. Původní auta v obci mají G a změna počasí používá Shift + K.
3. **M** otevře Atlas poutníka. Táhněte levým tlačítkem a měňte měřítko kolečkem. Klikněte na značku nebo použijte tlačítka pro hráče, celou mapu a sledovaný cíl. Názvy se zobrazují podle prostoru. Pohyb hráče při práci s mapou stojí.
4. **F2** otevře Deník pouti. Zvolte Živou krajinu pro přehled míst, případně Platónův kurník. Můžete sledovat cíl, zobrazit ho na mapě nebo se k němu přenést. Tab je rychlý přesun k právě sledovanému cíli. U obyvatel obce se zobrazuje jejich poloha.
5. U vstupu označeného krystaly stiskněte **Enter** a potvrďte sestup. První řetěz ukrývá klíč. V dolní síni oslovte Ornithus. Po rozhovoru následujte její kroky. Když se vzdálíte, počká. Předčasný odchod je možný a po návratu lze pokračovat. Uložení funguje přes F5 i během průzkumu a doprovodu. Rozhovor lze obnovit od příslušného uzlu příběhu, nikoli od konkrétního zvukového vzorku.
6. K původním úkolům se dostanete ze stejného deníku. C v krajině slouží Janovi, Martinovi a deseti duším. Enter aktivuje obřad, ladičku a příběh čtyř per. V obci použijte u dveří nebo postavy pravé tlačítko. H vyvolá Ovládání. V samostatné hře funguje F8 pro obyvatele. V editoru Godotu může stejná klávesa zastavit běh, použijte Ctrl + Shift + I.

## Co se změnilo

- **Cesta a krajina.** Obce a trasa mají společný seznam 52 interaktivních míst, z toho 14 v detailních obcích a 38 ve volné krajině. Osm variant scenérie, obřadní kruhy, studánky, zahrady, světla, traviny, setkání zvířat a duší. U některých událostí hra uloží výsledek losování. Návštěvy, nálezy a odměny mají vlastní stav. Mýtiny se objevují do 62 m a mizí za 82 m. Rozdílné hranice omezují opětovné načítání. Povrch kombinuje původní materiály a novou procedurální mapu lišejníku 1024 × 1024.
- **Brašna.** Množství, symboly, typy, popisy, klíče, listiny, unikáty a sbírky. Odebrání běžného předmětu je oddělené od předání v úkolu. Číslo fáze se zvýší teprve po kontrole všech požadavků. Jednorázová odměna se vydá při posledním přechodu. Píšťalka zůstává i po načtení starší pozice.
- **Deník.** Stav, příběh, splněné kroky, aktuální zadání, požadavky a odměna. Další kroky jsou skryty kvůli pointě. Předchozí linky čtyř per, plamenů, Třetího tónu, obřadů a vesnických zakázek mají své dosavadní uložení. Na něj se napojuje nový deník, atlas i značky. Nad vybranými zadavateli se zobrazuje značka. Jeden cíl má prioritu.
- **Platónův kurník.** Jedenáct fází od objevení vchodu přes hledání klíče a rozhodnutí v komnatě až po návrat na povrch. Komnata, přízračné slepice, okovy, siluety, oheň, lokální zvuk, 3D portrét a jednorázová závěrečná scéna. Kurník využívá za běhu sestavený samostatný strom uzlů. Povrch se odpojí a zůstane v paměti. Při výstupu se obnoví kamera, posluchač a poloha před vchodem. Jeskyně se uvolní. Doprovod je skriptovaný podél zakřivené chodby. Směr chůze respektuje natočení kamery.
- **Opravy z testování.** Uzavření atlasu přes M se dříve propsalo do obecní mapy a následně blokovalo přivolání lišek. Vstup nyní pohltí otevřené rozhraní. C uvolňuje I pro inventář. Texty ovládání rozlišují obce, krajinu a jízdu. Test hlasů používá platný PCM WAV. Export PDF přijímá i uložený soubor studia včetně oddílu edits.

## Mapa a licence

Atlas používá stejnou projekci UTM 33N jako svět. K souřadnicím obcí přičítá posun (2644, −3864) m. Pro atlas se nepřesouvaly domy ani komunikace. Z místních výřezů © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright), ODbL 1.0, vzniklo 24 pojmenovaných sídel nebo částí, 259 orientačních objektů, 127 záznamů pojmenovaných cest a 1 014 linií komunikací. Jedna ulice může mít více úseků. Vrstvu domů tvoří také 286 obrysů detailní oblasti podle původních podkladů ČÚZK, CC BY 4.0.

U 1 252 adres v širším výřezu existují v OSM zároveň číselné addr:conscriptionnumber a ref:ruian:addr. Atlas je ukazuje na adresních bodech. Nejde o adresu dosazenou podle nejbližšího domu. Aktuálnost nebyla kontrolována proti živému registru RÚIAN. U chybějících adres se číslo nedoplňuje. Vymyšlené názvy míst zůstávají oddělené. Podrobnosti jsou v ELOHIM-ZDROJE.md. Databáze je ve zdrojích v game/rpg/atlas.json. Pro novou extrakci použijte stejné výřezy m00, m10, m01, m11 z tools/build.py a area.osm, potom python tools/atlas_points.py. Velké původní výřezy se nedistribuují. Při běžném hraní se nic nestahuje.

## Tvorba obsahu

V Nastavení zvolte **Dílna**. Dvojklik otevře existující vlastní záznam. Nový předmět pojmenujte, zvolte typ, symbol a popis. Při tvorbě značky zadejte metry X a Z v soustavě velké mapy, název, charakter původu a popis. Při otevření z krajiny se předvyplní poloha. Pro skutečné údaje zachovejte zdroj OSM. Autorský název místa a zcela vymyšlený bod mají vlastní kategorie.

Pro nový úkol vyplňte jméno, příběh, kategorii a případnou návaznost. Přidejte jednotlivé cíle, vyberte místo, odevzdávané předměty, repliku a odměnu. Vstup do jeskyně obsluhuje vlastní příběh. Ostatních 51 míst lze použít v Dílně. Uložte, vyberte úkol v deníku a na místě stiskněte Enter. Dílna kontroluje hranice, cykly závislostí, vazby na předměty a repliky. Neplatný soubor je chráněn před zápisem. Změnu kroků v aktuálně rozehraném úkolu blokuje. Pro novou variantu založte novou definici.

Obyvatele, bydliště, rozvrhy a vesnické zakázky spravuje původní editor, viz V10-editor.md. Jeho evidence obyvatel je sdílená napříč cestami. Před úpravami zálohujte celý profil při vypnuté hře.

## Hlasové studio

1. V balíčku **Dabing** je společný Patrik-dabing.pdf, 26 rolových PDF, repliky.csv v UTF-8 se středníkem a repliky.json. Soubor obsahuje 324 předem připravených vět a voleb. Scénář včetně závěru jeskyně prozrazuje děj. Nahrávku pojmenujte ID repliky, např. coop.meet.wav. Doporučený je PCM WAV, podporovány jsou i MP3 a Ogg Vorbis.
2. V **Nastavení → Hlasy a dabing** zvolte roli, řádek a Přiřadit soubor. Pro dávku zvolte Importovat více nahrávek podle ID. Duplicitní nebo neznámé položky zkontrolujte ve zprávě a import.txt. Ve složce dabing je aktivní soubor i poslední nahrazená verze s příponou .bak. Předběžný poslech nespouští úkol. Chybějící zvuk nechá titulky.
3. Zvolte hlasový profil a upravte text, přednes a režim hudby. Uložte text a profil. Výška tónu v Godotu mění i délku nahrávky. Zisk se nastavuje nezávisle. Rychlost syntézy se předává místnímu serveru. Styl je režijní poznámka pro dabéra nebo poskytovatele, který ji umí využít. Piper v dodaném adaptéru pracuje s rychlostí. Nepředstírá řízení emocí.
4. **Zvuk** má samostatné ovladače celkové hlasitosti, hudby, řeči, efektů, prostředí a rozhraní. Výchozí útlum během nahrávky ponechává 15 % aktuálně zvolené úrovně hudby. Lze zvolit pozastavení nebo zachování úrovně, globálně i pro konkrétní repliku. Při přeskoku a ukončení se uvolní hlas a vrátí uživatelská úroveň. Hudbu dál přehrává původní přehrávač. Přes F4 ji hráč může zastavit.
5. Nový export ve zdrojovém projektu vyžaduje Python s ReportLab a font Arial nebo DejaVu Sans. Příkaz `python tools/voices.py` obnoví výchozí manifest i adresář Dabing. Pro vlastní znění použijte `python tools/voices.py "cesta/ke/studio.json"`. Přepíše dokumenty Dabing, zachová původní herní manifest a u replik zkontroluje nahrávky ve složce studia. Proto vlastní scénáře před dalším exportem uložte samostatně.

### Volitelná místní syntéza

Hra funguje bez serveru. Pro syntézu nainstalujte v samostatném prostředí `python -m pip install piper-tts`. Získejte povolený český model .onnx s odpovídajícím souborem .onnx.json. Soubor models.json může obsahovat `{"default":"C:/hlasy/model.onnx"}`. Spusťte `python tools/hlasovy_server.py --models models.json`. Ve studiu nastavte shodný název modelu, uložte profil, stiskněte Vytvořit zkoušku a Poslech. Schválit zkoušku nahradí aktivní záznam. Dávka Chybějící v roli vytváří místní kandidáty s příponou .zkouska.wav. Zkontrolujte a schvalte je jednotlivě.

Jiný místní poskytovatel může přijímat POST na http://127.0.0.1:18761/tts s JSON poli text, model, speed a style. Odpovědí je PCM WAV. Klíče do projektu nepatří. Volba --test-tone vrací zvuk struny pro ověření přenosu. Model, placená služba a herecký dabing nejsou součástí tohoto sestavení.

## Architektura a soubory

| Část | Implementace |
|---|---|
| Start, návrat, vstup, rozhraní | game/echo/main.gd, interface.gd, atlas.gd |
| Propojení původních dějů a zvuku | game/pilgrimage/tracker.gd a music.gd |
| Výpravy, jízda a výtvarná vrstva | game/wild/field.gd, glade.gd, team.gd, fox.gd a index.gd, tools/clearings.py, forest_assets.py |
| Úkoly, brašna, deník, převod dat | game/rpg/core.gd, content.json, workshop.gd |
| Samostatný prostor | game/rpg/cave.gd, portrait.gd, coop.json |
| Atlas | game/rpg/atlas.json a tools/atlas_points.py |
| Režie a nahrávky | game/rpg/voice.gd, studio.gd, lines.json, tools/voices.py, recording_pdf.py a hlasovy_server.py |
| Kontroly | tests/test_patrik_ii.py, game/echo/tests/coop.gd, workshop.gd, fox.gd, cartography.gd, glades.gd, mix.gd, voice_adapter.gd a grafické průchody |

Vše v uživatelském profilu je oddělené od distribuovaných definic. Ve Windows hledejte složku `%APPDATA%\Godot\app_userdata\Patrik, cesta za Elohim`. Pozice pout.json používá dočasný soubor a předchozí verzi .bak.json. Nové sekce rpg a wilderness se při chybějících klíčích inicializují. Číslo fáze, brašna, volby, sledování a místní stav se ukládají do pozice. Hra si pamatuje i jízdu. Nastavení zvuku je v ether.json. Definice Dílny jsou v tvorba.json se zálohou, profily a vlastní texty v dabing/studio.json. Vymazání herní pozice není potřeba. Nepřenášejte staré soubory Žernova V11 přímo přes pozice Patrika.

## Provedené zkoušky

Testovalo se v Linuxu pomocí Godotu 4.7.2 Standard. Import i export Windows Desktop skončily úspěšně. Herní data z Windows PCK načítal Godot na Linuxu přes --main-pack se samostatnými testovacími profily. Kontroly probíhaly při vývoji a po exportu. Všechny výsledky jsou z vývojové sestavy nebo odpovídajícího exportu. Nativní EXE nebylo ve Windows spuštěno.

| Test | Výsledek |
|---|---|
| Python unittest | 48 testů prošlo, včetně mapových ID, položek, vazeb dialogů a exportu |
| Původní fyzika a kapitola | Terén, stěna, teleport do Sýkořic a kontakt po přesunu v pořádku. Plameny 32 kontrol |
| Spuštění a návrat z editoru | 88 definic obyvatel, 1 756 uzlů obce, po návratu lze otevřít dialog. 16 kontrol původního světa včetně ohniště |
| Původní pouť | Automatické sledování celé stezky 6 551,99 m, žádné zablokování. Čtyři pera 84 kontrol, Třetí tón 20, duše 10. Kontrola dat i čtení skladby prošly |
| Lišky | Po opravě M prošlo 15 kontrol včetně zatáčení, brzdy, odmítnutí sesednutí při jízdě a obnovy v sedle |
| Mýtiny | Skript navštívil všech 52 míst, nejvýše 3 současně načtená v tomto průchodu, ověřen druhý úkol se studánkou |
| Kurník a brašna | 24 kontrol včetně pauzy, zavření I, ochrany píšťalky, předčasného odchodu, uložení v jeskyni, přerušení doprovodu, návratu a jednorázového zakončení. Opakovaná návštěva bez obnovení postavy |
| Dílna | 8 kontrol včetně vytvoření předmětu, značky, dvou kroků, odmítnutí cyklu a chybějících vazeb, vydání odměny a obnovení |
| Mapa | V grafickém průchodu 1280 × 720 při měřítkách 0,081 / 2 / 6,2 bylo umístěno 9 / 9 / 11 popisků bez průniků jejich obdélníků. Ověřen výběr cíle. Výsledek platí pro testované pohledy |
| Zvuk | 16 kontrol na testovacím PCM včetně sliderů, uložení, importu, duplicit, náhrady, náhledu, relativního útlumu, návaznosti, obnovení, pauzy, změny scény a titulků bez nahrávky. Ověřen lokální přenos se zkušebním tónem |
| Dokumenty | 324 ID nalezeno v textu výsledného PDF. Ověřen i export změněného textu a detekce nahrávky z testovacího profilu |

Pro zopakování ve zdrojovém balíčku spusťte `python -m unittest discover -s tests`. Po importu Godot projektu spusťte z game například `godot --headless --script res://echo/tests/coop.gd`. Pro kontrolu exportu zadejte parametr `--main-pack ../build/Patrik.pck` a absolutní cestu k testovacímu skriptu. Pro fyziku použijte `godot --headless --script ../tests/smoke.gd`. Vždy použijte čistý testovací profil, protože skripty mohou zapisovat pozice, editor a zvukové předvolby. Test cartography potřebuje pro kontrolu vykreslení běh bez --headless.

### Výkon

Softwarové OpenGL Mesa llvmpipe LLVM 19.1.7, virtuální AMD EPYC 9V74, limit dvou CPU, rozlišení 1920 × 1080, bez hardwarové 3D akcelerace. V krátkých vzorcích při pořizování snímků trvalo vykreslení 7 snímků lesa 18,073 s (0,39 sn./s, 557 vykreslovacích volání, statická paměť Godotu 283 MiB) a 9 snímků komnaty 17,106 s (0,53 sn./s, 499 volání, 285 MiB). Jde o čas softwarového vykreslení s přípravou scény, bez odhadu pro herní grafickou kartu. Paměť nezahrnuje celý proces ani GPU. Spuštění první obce je stále náročné.

## Hranice této etapy a další postup

1. **Windows a uložení.** Prověřit první spuštění na čistých Windows 10 a 11, načtení kopií různých starších pozic, kombinace kláves editoru i obnovu po chybě zápisu. Dlouhodobá zkouška úniků, profilování GPU a test všech kombinací ovládacích prvků zbývají. Cíl 60 FPS nelze potvrdit.
2. **Obsah.** Dílna umí lineární uživatelské kroky na zvolených místech a jejich návaznosti. Doprovod, alternativní konce a složitější události zatím řeší konkrétní příběhy. Kategorie úkolu sama nepřidá nové chování. Neúspěch má stav v datech, chybí obecné autorské spouštěče. Dalším krokem je editor větvení, přímých vazeb na nové značky a libovolnou budovu, společná validace s obyvateli a přenos stavů mezi verzemi kroků. Nad všemi budoucími postavami se značka sama nevytvoří.
3. **Dabing.** Nahrát první rozhovor, porovnat kvalitu lidského a licencovaného českého hlasu a doladit útlum poslechem. Tady byl použit ovladač Dummy. Přirozenost řeči, vlastní Piper model a fyzické reproduktory nebyly zkoušeny. Katalog pokrývá připravené repliky a odpovědi. Uživatelské vstupy, dynamické věty a budoucí NPC nemají automaticky kompletní dabing. Část starších vět používá přiřazení podle znění, shodné řetězce je nutné postupně napojit na explicitní ID. Při změnách starších vět zachovat pořadí číslovaných voleb.
4. **Geografie a podzemí.** Před další aktualizací porovnat adresní body s novou verzí registru. V dalších jeskyních oddělit trasy a průchodnost do samostatně editovatelných dat. Současné stíny a siluety jsou výtvarná stylizace. Povrch se při sestupu neuvolňuje celý.
