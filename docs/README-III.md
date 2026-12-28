# Patrik, cesta za Elohim

Hratelná vývojová verze pro Godot **4.7.2 Standard**. Vznikla z dodaného Žernova V11. Původní detailní obce zůstaly ve scéně `game/world.tscn`. Nová hlavní scéna `game/echo/elohim.tscn` přidává cestu k Troskám, hrad, Svědka, věčný oheň a české menu.

## Patrik III • U ohně po návratu

Spusťte **Nová cesta → Než vzniklo slovo**. U Jana otevře **E** rozhovory a **C** kapitolu. K posvátnému kohoutovi a čtyřem perům vede také start **Patrik**. **F2 → Platónův kurník** vás zavede k Ornithus. Po dokončení se vraťte do prázdné komnaty. Po čtyřech perech a čtvrtém svazku čeká u ohně ještě jeden rozhovor.

V [průvodci vydáním](docs/Jan.md) je návod k sedmi výpravám, přehled testů, zdrojů a omezení. Zdrojový projekt a samostatný balík scénářů obsahují **Dabing/Jan.html**, společný scénář a sešity jednotlivých herců. Předchozí pokyny níže popisují zachované funkce starších verzí. V případě rozdílů má přednost průvodce verze III.

## Patrik II • Lišky a Platónův kurník

**Nová cesta → Probuzení v Sýkořicích**. Pod jabloní najdete stříbrnou píšťalku. Venku stiskněte **K**, spřežení řiďte pomocí **WASD** a brzděte mezerníkem. Po zastavení sesedněte pomocí **K**. Původní vůz zůstal v obcích na **G**, počasí je nyní na **Shift + K**.

- **I** otevře a zavře brašnu. **C** patří příběhovým setkáním na cestě. **H** nebo **Esc → Ovládání** zobrazí přehled.
- **M** otevře atlas. Táhněte myší, přibližujte kolečkem, vybírejte značky. **F2** otevře deník, **F5** uloží hru.
- Pro rychlou cestu za Ornithus vyberte pěšky **F2 → Platónův kurník → Přesunout se k cíli**. U vstupu stiskněte **Enter** a potvrďte sestup. V jeskyni použijte **Enter** u prvního řetězu.
- V **Nastavení** najdete zvuk, Dílnu a Hlasy a dabing. Scénáře jsou ve zdrojovém balíku v adresáři `Dabing`. Hra je s českými titulky, vlastní nahrávky jsou volitelné.

[Report Patrik II, úpravy hry a dabing](docs/Etapa-II.md)

## Spuštění na Windows 10 a 11

- **Hotová hra pro x86-64**. Rozbalte celý archiv, ponechte vedle sebe `Patrik.exe` a `Patrik.pck` a spusťte EXE. Hra funguje offline. Godot, Python ani původní ZIP nejsou potřeba. Sestavení není digitálně podepsané.
- **Zdrojový projekt**. Rozbalte jej do nové složky. V Godotu 4.7.2 importujte `game/project.godot`, nechte doběhnout první import textur a stiskněte F5. Ve Windows lze také spustit `Spustit-ELOHIM.cmd` a vybrat soubor Godotu. F6 nad world.tscn spustí samostatnou starší obec.
- **Editor obyvatel**. V samostatné hře použijte F8, Ctrl+Shift+I nebo tlačítko vpravo dole v menu. Při vývoji může editor Godotu zachytit F8 jako příkaz Stop. Použijte Ctrl+Shift+I, případně `Spustit-NPC-editor.cmd`. Při startu z cesty se po zavření editoru na místo vrátíte. Při prvním přechodu se načítá celá obec, vyčkejte. [Práce v editoru](docs/V10-editor.md).

## Příběhy u ohně

Zvolte **Nová cesta → Patrik**. Bílého kohouta oslovíte klávesou **Enter**. Hrajete za malého Patrika se zeleným šátkem. Všechny příběhy můžete projít v jedné uložené hře.

- **F2** otevře deník. Vyberte příběh, duši nebo obřadní místo. Sledování ukazuje směr a přímou vzdálenost. **Tab** přesune Patrika ke sledovanému cíli. Ve výběru se dá rolovat kolečkem.
- **C** osloví Jana, Martina a deset duší nebo prozkoumá příběhový předmět. **Enter** aktivuje obřad, ladičku nebo rozhovor se Strážcem úsvitu. Ve vozidle nejdřív vystupte.
- **Třetí tón** najdete ve F2 u Martina. Přesuňte se k němu, stiskněte C a vyberte stejnojmenný úkol. U tří nalezišť použijte Enter a vyberte ladičku. Po návratu si vyberte, jak Martinovi odpovíte.
- **Listy z knihy ELOHIM** ve F2 párují úryvky s volbami a Janovým vysvětlením. V **Ozvěnách** po získání čtyř per a pěti plamenů najdete rozhovor o závěru písně.
- **F4** pozastaví nebo obnoví přibalenou skladbu. V hlavní nabídce **Píseň pouti** najdete také posuvník přehrávání. Při výběru vlastní MP3 má vaše nahrávka přednost. Pro návrat k dodané skladbě přesuňte při zavřené hře soubor `patrik-song.mp3` z uživatelské složky jinam.

[Změny, výsledky testů a omezení](docs/Patrik.md)

## Kam se vydat za duchy

V **Nová cesta** zvolte **Žernov · Zlatý průvod** nebo **Sýkořice · Tyrkysová stráž**. U postavy stiskněte pravé tlačítko a vyberte Oslovit. Zlatý kruh označuje hráče. V detailních obcích žije 80 duchů vedle 8 původních obyvatel. Volba Pouť vede po samostatné dálkové trase, do detailních obcí z ní vstoupíte pomocí J.

V kapitole **Kdo klepe potřetí** stiskněte u ohně **C**, promluvte s Janem a přijměte úkol. **Tab** přesune hráče k cíli, **C** umožní jednat s předmětem či duší a **Esc** zavře rozhovor. Po rozhodnutí se vraťte k Janovi. Pět zkoušek je volitelných. V hlavním světě zůstává u Svědka původní dialog na E.

Na Troskách i v obcích držte **prostřední tlačítko myši** a táhněte. Vodorovný pohyb otáčí pohled, svislý jej naklání. Kolečko mění přiblížení. Na Troskách obnoví původní pohled **Z**. Hlasitost kroků upravíte v Nastavení pod efekty.

[Archiv předchozího vydání III](docs/ELOHIM-III.md)

## Lesní cesta bez rychlého přesunu

Zvolte **Nová cesta → Pod Troskami**. Stiskněte **V** a sledujte světelnou stopu. WASD automatickou chůzi přeruší. U ohně promluvte s postavou pomocí **E**. Jestliže chcete u ohniště sedět, stiskněte **R**. Po meditaci se změní obloha. Rozhovor o dešti ovlivní mlhu. Do kruhu mezi skalami se dostanete také volbou Kamenný kruh.

| Ovládání v krajině | Akce |
|---|---|
| WASD, Shift | Chůze, běh vzhledem ke kameře |
| Q a E, kolečko | Rotace a plynulý zoom. V dosahu Svědka má E přednost pro rozhovor. |
| M | Mapa, stezka, zobrazení vzpomínek, přepínač světelné stopy |
| V | Následovat pěší trasu. Z libovolného místa mimo stezku může přímé napojení blokovat překážka. |
| L | Přepnout atmosféru. Trvalou předvolbu uložte v Nastavení. |
| J | Přesun do detailní obce V11 |
| Esc, F5 | Nabídka, rychlé uložení |
| F8, Ctrl+Shift+I | Editor obyvatel |

Volba **Pouť** začíná na cestě v Žernově a vede přes Sýkořice přibližně 6,55 km k ohni. **Žernov** otevře detailní vrstvu V11. V ní fungují pravé tlačítko u obyvatel a dveří, H pro přehled ovládání, M pro nový atlas a G pro stávající vozidla. Pěšky klávesou **Y** přejdete na lesní stezku. Při chůzi po silnici na jihozápadě mapy lze přejít i na stejném místě v UTM. Během přesunu se mění scéna. Čas a stav obce mimo tuto scénu stojí.

## Soubory a další vývoj

Pozice jsou v `user://`, na Windows obvykle v `%APPDATA%/Godot/app_userdata/Patrik, cesta za Elohim`. Hra je oddělená od V11. Původní uložené pozice ani vlastní definice ze staré uživatelské složky automaticky nekopíruje. Postavy přenášejte exportem a importem v editoru, po záloze obou složek. Nová cesta zakládá nový příběh. Obyvatelé a jejich vztahy mají společnou průběžnou pozici pro všechny cesty.

- [Archivní technický report první verze](docs/ELOHIM.md)
- [Data a licence](docs/ELOHIM-ZDROJE.md)
- [Původní dokumentace V11](docs/README-V11.md)
- [Geografická metodika V11](docs/zdroje.md)

Po instalaci závislostí z `requirements.txt` lze novou krajinu znovu připravit příkazem `python tools/build.py` v kořeni projektu. Stažení při první obnově vyžaduje internet. Zazálohujte předem game/echo/map. K běžnému hraní nic negenerujte.
