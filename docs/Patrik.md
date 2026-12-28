# Patrik, cesta za Elohim

## Průvodce

Windows x64, Godot 4.7.2 Standard, renderer GL Compatibility. Spusťte Patrik.exe vedle Patrik.pck. Rozdělené balení se nejdřív rozbalí celé do jedné nové složky. Spojit.cmd z první části vyhledá díly, vytvoří plný ZIP a v PowerShellu porovná SHA-256. Až tenhle výsledný ZIP obsahuje hru.

**Nová cesta → Patrik** začíná u věčného ohně. Bílý kohout zadává pouť za čtyřmi pery. Hnědý plášť, slunce a plamen v dlani patří Janovi. Martina s růžovými vlasy a ladičkou najdete v Kruhu ticha. Oba mají v rozhovorech portréty z dodané ilustrace. Pohybují se a otáčejí ve stylizovaném 3D provedení.

| Klávesa | Použití |
|---|---|
| WASD, Shift | Chůze a běh |
| Stisk kolečka a tažení | Otáčení a sklon pohledu |
| Kolečko | Přiblížení, posun delších rozhovorů |
| F2 | Deník, úkoly, deset duší, místa, pět listů knihy a ozvěny |
| Tab | Přesun ke sledovanému cíli při běžné chůzi |
| Enter | Strážce úsvitu, obřad a rozeznění kamene |
| C | Příběhový dialog s Janem, Martinem či duší a práce s předměty |
| E u Jana, R u ohně | Rozhovor o světě a odpočinek |
| F4 | Pozastavit nebo obnovit skladbu. Hlasitost a posun jsou v nabídce Píseň pouti |
| F5, Esc | Rychlé uložení a nabídka |
| Ctrl+Shift+I | Editor běžných obyvatel. V samostatné hře funguje i F8 |

### Martin a Třetí tón

V deníku vyberte Martina a zvolte sledování s přesunem. Stiskněte C a otevřete Třetí tón. Po přijetí se automaticky sleduje první kámen. Na Borovém hřebeni hledejte zelený olivín, u Oltáře dvou měsíců namodralý křišťál a v Průchodu němých fialový ametyst. Každý reaguje vlastním tónem. U příslušného místa stiskněte Enter a vyberte ladičku. Po návratu k Martinovi otevřete Třetí tón a rozhodněte, co s ní uděláte. Oba závěry mají jiný zápis. V Janově druhé zkoušce proberte s Martinem také jednu ze tří odpovědí na jeho otázku.

### Jan, deset duší a pět plamenů

V deníku sledujte Jana. U ohně stiskněte C, vyberte repliku, přijměte úkol. U dalšího cíle použijte C. Po rozhodnutí si promluvte s Janem a uzavřete plamen vlastní odpovědí, připravenou replikou nebo mlčením. Každý ze dvou svědků místa má svůj příběh. Před rozhodnutím a po něm reagují odlišně. V deníku lze sledovat každého zvlášť. Návrat ke sledování Jana obnoví cíl z právě rozehrané zkoušky.

| Plamen | Místo a otázka | Čtení v deníku |
|---|---|---|
| Vnímání | Žernov, lucerna nad vodou. Co si Patrik k obrazu domyslel? | s. 9 |
| Pochybnost | Kruh ticha. Co zůstalo nevysvětlené po zkoušce ozvěny? | s. 7 |
| Soucit | Žernov, lavička. Kolik místa potřebuje druhý člověk? | s. 36 |
| Odpovědnost | Sýkořice, náhon. Komu po dešti přibyla práce? | s. 36 |
| Přítomnost | Trosky, poslední poleno. Co udělat právě teď? | s. 35 |

Úryvky jsou z prvního vydání knihy ELOHIM Jana Lajnera z roku 2026. Po uzavření plamene se u příslušného listu objeví volba, následek, Janův komentář i Patrikova odpověď. Janovy promluvy jsou nově napsané. Zápisky Ozvěny porovnávají volby s příběhem čtyř per. Po obou poutích obsahují také závěrečný rozhovor a původní expresivní závěr písně.

## Svět a technické změny

- Zůstala výšková data i souřadnice obcí, pěší síť a půdorysy domů. Trojité uzly, zvýrazněné věže, horninové žíly, obřadní zákoutí, lavička, náhon a zrcadlo tůně jsou výtvarná fikce. Hra nepředstavuje historickou rekonstrukci ani návod k hledání minerálů.
- V krajině přibyly skupiny erodovaných skal. Shader mísí pískovec, vrstvy a mech podle orientace povrchu. Krystaly mají vlastní geometrii, odlesky, animované žilkování a kolizi. Vegetaci, květiny, jiskry a svíčky seskupuje MultiMesh. Vybraná místa mají volný přístup. Cesta v lese používá sektorové načítání. Detail obcí je samostatná scéna.
- Deník převádí lokální souřadnice do společné mapy. Kompas reaguje na natočení kamery a ukazuje přímou vzdálenost v metrech. Cíl na přehledové mapě krajiny a rychlý přesun sdílejí jeden záznam. Přesun do obce může při prvním načtení delší dobu trvat.
- Ukládání uchovává pera jako celá čísla po převodu z JSON. Dále se ukládá vybraný cíl, postup ladičky a výsledek rozhovoru. Nová hra má svůj profil v uživatelské složce Godotu. Zálohujte ji před experimenty se staršími daty.
- Hudba zůstává mezi scénami. V dialogu se ztiší. Ze čtyř shodných MP3 a páté zvukově velmi blízké verze je přiložena jedna stereofonní stopa 48 kHz, délka 25 minut a 36 sekund. Vypnutí z menu počká na ukončení zvukových proudů.

## Soubory a úpravy

| Soubor pod game/ | Zodpovědnost |
|---|---|
| echo/main.gd, echo/interface.gd, echo/atlas.gd | Spouštění, vstupy, nabídky, dialogové okno, uložení a přehledová mapa |
| flames/chapter.gd, flames/Cesta.gd, flames/plameny.json | Umístění zkoušek, pravidla, duše, texty a čtení |
| pilgrimage/tracker.gd, pilgrimage/journey.gd, flames/pout.json | Výběr cíle, úkol ladičky, pera, reakce, ozvěny |
| echo/story.json, echo/witness.gd, pilgrimage/bird.gd | Rozhovory u ohně, Jan a Martin, oba kohouti |
| pilgrimage/sites.gd, pilgrimage/gems.gd, pilgrimage/parables.gd | Deset míst, žíly, uzly, drobné scény v obcích |
| echo/ruins.gd, echo/woods.gd, echo/landscape.gd | Hrad, rostliny a načítání terénu |
| pilgrimage/mineral.gdshader, pilgrimage/cliff.gdshader, echo/ground.gdshader, assets/ground.gdshader | Materiály minerálů, pískovce a obou terénů |
| pilgrimage/music.gd, Hudba/Patrik.mp3, pilgrimage/note.wav | Soundtrack a tóny |

Atmosféru přepíná L v krajině. Nastavení obsahuje kvalitu, vegetaci, dohlednost, stíny, mlhu a záři. Předvolby prostředí jsou v echo/ether.gd. Barvy žil se mění přes HUES v pilgrimage/gems.gd, barvy obřadů přes SITES v pilgrimage/sites.gd. Při přidání místa zvolte mapu, zkontrolujte výšku a volný přístup ze strany kladného Z. Upravte i rozsah výběru v tracker.gd a pravidla případného obřadu. Závislosti jsou uvedeny v ELOHIM-ZDROJE.md.

## Ověření během vývoje

Godot 4.7.2 stable na Linuxu x86-64, GL Compatibility, Mesa llvmpipe, snímky 1280 × 720, zvukový ovladač Dummy. Ověření proběhlo postupně na projektu a na vyexportovaných datech PCK. Po úpravě výchozích úhlů kamery se znovu kontrolovalo spuštění, přehrávání, Martin a odchod ze hry.

| Kontrola | Výsledek |
|---|---|
| Python unittest | 44 testů prošlo |
| flames/Test.gd | 32 kontrol pravidel |
| chapter.gd | Pět plamenů, ukládání a obnovení po každém, pět doplněných listů a otevření závěru |
| souls.gd | Přesun a rozhovor u všech deseti duší a obnovení výběru |
| patrik.gd | 84 kontrol, deset míst, kontakt se zemí, přístup, čtyři pera a ukládání |
| tone.gd | 20 kontrol včetně pořadí kamenů, odmítnutí vzdálené aktivace, obnovení postupu, čtvrtého tónu a ochrany proti opakování |
| smoke.gd, export_check.gd | 16 kontrol včetně F8, ohně, průchodu branou a schodů. Přímý start editoru otevřel 88 definic |
| spirits.gd | 88 obyvatel včetně 80 duchů. Kontrola pohybu, rozhovoru v obou obcích a ovládání kamery bez chyb |
| passage.gd -- --full | Celá trasa od Žernova k ohni, 6 552 metrů bez blokace |
| patrik_music.gd | Délka 1536 s, postup přehrávání, skok na 42 s, pauza, pokračování, přechod do hry |
| Grafický běh | Nabídka, přehrávač, portréty, deník, list, oheň, tři naleziště, obě obce a tůň |

Z kořene projektu spusťte `python -m unittest discover -s tests`. Z adresáře game po importu spusťte `godot --headless --script res://flames/Test.gd` a obdobně skripty v echo/tests. Testy používají vlastní herní pozice, proto je spouštějte v odděleném uživatelském profilu. Příkladem kontroly dat po dokončení exportu je `godot --headless --main-pack ../build/Patrik.pck --script /absolutni/cesta/echo/tests/tone.gd`. Nespouštějte souběžně s přepisem téhož PCK.

## Meze ověření

- Windows EXE není podepsaný a nebyl nativně spuštěn na Windows. Spustitelnost scén a skriptů v PCK byla ověřena Linuxovým Godotem. Zvuk byl kontrolován dekódováním a stavem přehrávače, poslech na reproduktorech a výkon herní grafické karty zůstávají k ověření.
- V jednom běhu začala kontrola během přepisu PCK a Godot havaroval při čtení měněného souboru. Po uzavření exportu stejný test prošel. Při nuceném velmi časném ukončení přes --quit-after se může objevit upozornění na zvukové zdroje. Běžné ukončení testuje exit_test.gd.
- Kompas ukazuje směr, obchůzku kolem překážek si hráč volí sám. Za zdí nebo pod korunou může při extrémním sklonu pohledu část obrazu zmizet. Změňte úhel kolečkem a tažením nebo obnovte pohled klávesou Z v krajině. Test trasy neprochází každý čtvereční metr ani všechny kombinace voleb.
