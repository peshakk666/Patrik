# Žernov V10 · Editor obyvatel

Ve V11 otevřete editor také při běžném spuštění přes F8, Ctrl+Shift+I nebo tlačítkem vlevo dole.

## První spuštění

Ve Windows rozbalte projekt a otevřete **Spustit-NPC-editor.cmd**. Pokud Godot není v PATH, vyberte rozbalený soubor Godotu 4.7.2 Standard. Spouštěč nejdřív importuje prostředky. V otevřené hře stiskněte **F8**. Stejná klávesa vrací hráče do obce. Pro běžnou hru otevřete v Godotu **game/project.godot** a stiskněte **F5**.

Z terminálu v adresáři se souborem README fungují stejné dva kroky:

```sh
godot --headless --editor --path game --import
godot --path game -- --npc-editor
```

## Vytvoření obyvatelky a jejího domova

1. V levém sloupci zvolte **Nová**. Dostanete fiktivní postavu s novým ID a výchozím rozvrhem. **Duplikovat** zkopíruje vlastnosti vybrané postavy pod novým ID.
2. V **Identitě** vyplňte jméno a povolání. Ve **Vzhledu** vyzkoušejte účes, brýle, odstín pleti a vzor látky. Tažením po modelu jej otočíte, kolečkem přiblížíte. Nabídka pod podstavcem přehrává stejná gesta jako obyvatelé venku.
3. V **Místech** zvolte u bydliště **Vybrat na mapě**. Pohled shora lze posouvat pravým tlačítkem a měnit jeho měřítko kolečkem. Přejeďte přes střechu. Zvýrazní se dům a u přístupového uzlu se objeví značka. Kliknutím vyberete bydliště, Esc se vrátí bez výběru. Bydliště přijímá obytné typy s připojeným vstupem. U volného času můžete kliknout i do blízkosti pěší trasy.
4. V **Rozvrhu** vyberte den a použijte **Upravit rozvrh tohoto dne**. Například zkraťte odpolední návštěvu a vložte do vzniklé mezery půlhodinu fotografování. Nastavte cíl, procentní šanci, nejdelší možný odklad v minutách a náhradní činnost. Neobsazený čas patří pobytu doma. Čas přes půlnoc rozdělte mezi dva dny. Při překryvu nebo nedosažitelném cíli editor vysvětlí důvod odmítnutí zápisu.
5. Posuvníky **Osobnosti** ovlivňují například zájem o fotografování, návštěvy, nabídky pomoci, odmítnutí nebo toleranci k opakovanému klepání. Ve **Vztazích** vyberte druhou osobu a potvrďte **Nastavit vzájemný vztah**. Oba konce vazby se zapíší společně.
6. **Uložit postavu** použije koncept na živého obyvatele. **Vrátit změny** obnoví poslední otevřenou definici. Při zavírání rozpracované postavy nebo přepnutí na jinou se editor zeptá, zda má koncept zahodit.

## Rozhovory, úkoly a zvuk

V záložce **Dialogy** vyberte událost nebo větvený rozhovor. Události mají vlastní text a volitelný soubor WAV, Ogg Vorbis nebo MP3. Zvuk zní z místa mluvčího. Při přenosu definice na jiný počítač přeneste nahrávku a vyberte ji znovu. JSON obsahuje odkaz na soubor.

Větvený rozhovor sestavíte z uzlů. Název uzlu se v rozhovoru nabízí jako téma, repliku pronese obyvatel. Odpovědi můžete spojovat tažením z pravého portu k levému portu cílového uzlu nebo výběrem v nabídce **Další uzel**. Odpověď bez dalšího uzlu rozhovor ukončí. Minimální vztah k hráči omezuje vstup do uzlu. Uzly lze přesouvat a dvojklik otevře jejich pole.

V **Úkolech** zvolte zadavatele výběrem postavy v seznamu. Přidejte úkol, vyberte cíl a odměnu. Podporovaný cíl zahrnuje rozhovor, návštěvu konkrétní lokace, předání nebo vyzvednutí předmětu, doručení zprávy a návrat k zadavateli. Návaznost vyberte ze starších úkolů téhož zadavatele. Každý zadavatel může mít právě jeden rozpracovaný úkol. U doručení musí předmět vlastnit zadavatel, u vyzvednutí cílová postava. Výchozí testovací předmět je **pohlednice**. Při přijetí vlastního úkolu hra rezervuje odměnu z peněz zadavatele. Běžící úkol si uchovává přijaté zadání.

## Chování v obci

Pokud je někdo doma, reaguje jako ve V9. Když doma nikdo nepřijde otevřít, klepání nebo zvonek může zaslechnout obyvatel venku do 38 metrů. Hra vybere dostupného místního obyvatele podle jeho bydliště, vzdálenosti, trpělivosti a právě vykonávané činnosti. Vyrazí po skutečné trase ke vchodu. Je-li hráč přímo v cestě, může rozhovor začít z malé vzdálenosti s přímým výhledem. Priorita aktivity alespoň 80 chrání venkovní činnost před tímto vyrušením. Při odchodu hráče od vchodu se obnoví denní plán.

Četba, fotografování, cvičení a zahradničení mají vlastní venkovní pózy a mohou využít místo přiřazené postavě. Výchozí procházky se střídají s těmito aktivitami podle dne a osobnosti. U ručně vybraného dne se používá jeho přesný rozpis.

**Ladění** ukazuje stav, pozici, počet bodů trasy a poslední chybu cesty. Odtud lze sledovat obyvatele kamerou, přenést hráče, zviditelnit graf či blízké kolize, zaklepat, spustit rozhovor s aktivní postavou a měnit čas. Sledování končí dalším F8. U člověka uvnitř budovy kamera ukáže jeho lokaci. Vyhodnocení konceptu rozvrhu používá čas a den z panelu. Zrychlení a změna denní doby mění živou simulaci.

## Uložení a přenos

- Výchozí obyvatele sestavují stávající seed, geografické vstupy a game/custom/residents.json.
- Editor ukládá změněné definice, nová ID a odstraněné výchozí postavy do **user://obyvatele-editor.json**. Zapisuje přes dočasný soubor. Před zápisem uchová jednu předchozí verzi všech úprav v souboru **.bak**. **Obnovit zálohu** platí pro celou obec. Při poškození souboru editor blokuje další zápis až do obnovy.
- **Exportovat** zachytí koncept jedné postavy jako čitelný JSON. **Importovat** ho načte ke kontrole. Existující ID upraví stejně označenou postavu až po uložení. Odkazované postavy a místa musí v cílové obci existovat.
- Aktuální poloha, probíhající činnost, paměť, výdělek, inventář a úkoly patří do samostatné herní pozice. Hra umí číst původní pozice V9. Při sloučení nových definic podle ID zachovává postup hráče. Před návratem ke starší verzi hry si uložte kopii původní herní pozice.
- Adresář uživatelských dat najdete v editoru Godotu přes **Project → Open User Data Folder**.

## Implementace a ověření

**definitions.gd** spravuje koncepty, kontrolu odkazů, zálohy a ruční vrstvu. **editor.gd**, **picker.gd**, **portrait.gd** a **conversation_graph.gd** tvoří grafické rozhraní. **person.gd** a **cloth.gdshader** jsou společné pro postavu v obci i v náhledu. **village.gd** a **menu.gd** provádějí rozvrh, pohyb, reakce, řeč a úkoly. Sledovací kamera používá **world.gd** a dočasné sektory kolizí v **terrain.gd**. Nové modelové detaily, animace i shader vznikly v projektu. Geografická data a licence popisuje docs/zdroje.md.

Test **game/tests/smoke_editor.gd** pracuje se skutečnou scénou, ručními definicemi a ukládáním. Spouštějte ho s odděleným uživatelským adresářem pro testy. Běh s argumentem `-- --npc-editor` ověřuje vývojářské nástroje, druhý běh bez argumentu kontroluje běžný režim.

V headless měření při 60 fyzikálních krocích za sekundu jsme odečetli čas metody obyvatel během 120 snímků. Zátěž závisí na poloze a počtu venkovních modelů.

| Obyvatel | Maximum aktivních modelů | Medián aktualizace | 95. percentil | Čtyři dny oddělené logické simulace |
| ---: | ---: | ---: | ---: | ---: |
| 30 | 17 | 2,58 ms | 4,25 ms | 0,20 s |
| 100 | 18 | 3,11 ms | 6,88 ms | 0,71 s |
| 250 | 18 | 3,17 ms | 9,94 ms | 1,78 s |
| 500 | 36 | 7,01 ms | 40,90 ms | 3,80 s |

Měření proběhlo na sdíleném linuxovém stroji. Čas metody obyvatel nezahrnuje vykreslení celého světa. Při 500 obyvatelích některé aktualizace překročily dobu jednoho snímku při 60 FPS. Pro další vývoj má smysl rozdělit přepočty rozvrhu a tras více obyvatel do několika fyzikálních kroků a změřit husté náměstí přímo na cílovém počítači.

Náhled vzhledu byl vykreslen v Godotu 4.7.2 v rozlišení 1280 × 720. Automatická kontrola pokrývá obě varianty spuštění, editaci a vrácení konceptu, výběr střechy, překryvy a cíle, živý model, změnu domácnosti, oboustranné vazby, propojení dialogových uzlů, šest druhů úkolů včetně výplaty, příchod zvenku na zaklepání, přenos přes JSON, odstranění a obnovu, herní pozici a restart. Přehrávání vlastních zvukových nahrávek poslechem, systémový výběr souboru na Windows a vizuální průchod všemi 272 vchody zůstávají k ručnímu ověření.
