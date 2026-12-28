# Patrik, cesta za Elohim V
## Pět plamenů bytí • scénář 2

Nová cesta začíná u Jana na Troskách. První výpravu přijmi přímo u ohně. Až tě kompas dovede k tůni, po rozhovoru s Binah ještě přejdi k vrbě. Pohledy od vrby, z brodu i od kamene se započítají až na místě. V deníku můžeš naplánovanou akci změnit. Rada u Jana se vrací ke stejnému úkolu i po načtení.

### Co je v této verzi

- V hlavní linii je 90 scén a 146 časově a místně navazujících voleb. Prolog, pět plamenů a epilog vedou přes jednoho Jana. Volné rozhovory, Pouť peří, cestovní kameny, spřežení, mapa, kompas a obyvatelé obcí zůstávají dostupní. Dřívější data ve flames slouží mj. pro postavy a výpravy. Vstup do hlavní kampaně vede přes byti.
- Úvodní větu pronese Jan, v závěru ji přebírá Patrik. Při dalším průchodu stejným uzlem zůstávají dostupné volby. Nahrávka se znovu nepouští při překreslení okna, změně vedlejšího úkolu ani po návratu z epilogu. O novou radu můžeš požádat opakovaně.
- Scénář lze upravovat v offline editoru. Změny nabízených objektů se přenesou do hry po sestavení. Uchovávej vlastní poslední export editoru i zálohu předchozího. Vzorové S01 až S03 nejsou zadání od autora a zůstávají vypnuté.
- Pro lampu, misku, kolo, kameny, stromy, aktéry a další cíle používá adaptér 37 fyzických bodů včetně prostorových variant. V jeskyni se zohledňuje poloha Ornithus. Po doběhnutí k východu počkej na ni. Scéna 48 proběhne uvnitř, i když se rozhodne zůstat. Ve scéně 80 si ji Patrik vybavuje u ohně. Pokud odešla s ním, může ji u ohně skutečně potkat. Při rozhodování o jadérku vede kompas k půdě, k Ornithus nebo ke kuřeti podle tvé volby.
- Deník rozlišuje dostupný úkol, průběh, předání a dokončení. Skryté úkoly se neukazují. Podmínky v poli when platí současně. Stav se odvozuje z historie voleb. Odměna se zapíše při prvním přechodu do dokončeného stavu. Uzavření pátého plamene a navazující přechod do epilogu už nehlásí tutéž odměnu dvakrát.

### Podklady a dabing

Z obou dodaných HTML stránek jsou převzata shodná data. Příloha neobsahovala samostatné moduly JavaScriptu a JSON, proto je v projektu také obnovený zdroj, adaptér a testy. Vygenerovaný SCENAR.md odpovídá původnímu souboru po bajtech. Při dalších úpravách počítej s tím, že texty v project.json mohou mít před předlohou přednost.

V adresáři Dabing-V je společný scénář a osm hlasových listů. Celkem je třeba 195 samostatných replik a pět Janových rad. Dvanáct dalších výskytů sdílí záznam s první variantou ve skupinách scén 31–34, 50–51 a 79–80. Pole used_by v CSV a JSON uvádí místa použití. Poznámky k režii a texty deníku se nenahrávají. Starší varianty souborů zůstávají na disku. Převodník používá první cestu, viz scenar/pet/aliases.json.

Nahraj vždy jeden soubor na ID podle sloupce audio, nejlépe WAV mono 48 kHz. Před exportem vlož soubory pod game/vo a nech Godot provést import. U hotové hry použij cestu vo pod uživatelským adresářem hry nebo přiřazení v hlasovém editoru. Ruční přiřazení v user://dabing má nejvyšší prioritu, následuje user://vo a importovaný res://vo. Fungují také OGG Vorbis a MP3. Uživatel neposkytl mluvené hlasy pro těchto 200 položek. V tomto balíčku jsou titulky, původní hudba a efekty. Tóny v testech slouží jen pro kontrolu zvukového systému.

### Úpravy a ověření dat

V kořeni projektu spusť po instalaci závislostí z requirements.txt následující příkazy. Nahraď cestu vlastním exportem. Pokud neměníš konfiguraci, vynech argument za byti.py.

```sh
python tools/byti.py cesta/k/project.json
python -m unittest discover -s tests
cd scenar/pet
node export.mjs
python web.py
node test.mjs
node integration.test.mjs
node web.test.mjs
node --input-type=module -e "import {create} from './runtime.mjs'; create()"
node play.mjs
```

Poslední příkaz je volitelný. Použij Node od 22.12. Vložení upraveného JSON do složky hotové hry nezmění PCK. Export proveď podle README. Projekt IV s polem objects převáděj přes Python na kopii. Při změnách doplň objekty do skutečné scény i registru. Přiřazení cíle mimo dané místo, neplatná ID, záměna Jana, změna druhu akce, editace citace nebo chybná závislost způsobí chybu při sestavení.

### Ukládání a zdroje

- Hra čte platné pozice výchozího vydání IV s předponou byti- v případě, že daný slot byti2- ještě neexistuje. Starý soubor se nepřepisuje. Všechna rozhodnutí, inventář a odměny kampaně se ukládají do jedné pozice přes dočasný soubor a zálohu. V případě neplatného uložení hra odmítne přepsání. Před ručními zásahy do profilu vždy zálohuj celý adresář.
- Při vypnutí či přeskládání aktivního vedlejšího úkolu se nekompatibilní pozice odmítne. Pro vlastní rozehrané šablony IV bez podpisu kroků je nutná individuální migrace. Starší příběhy před IV se automaticky nepřevádějí. HTML, příkazová řádka a Godot mají oddělené ukládání.
- Změny ve hře jsou v game/byti/state.gd, controller.gd, sites.gd, project.json, game/echo/main.gd, game/rpg/voice.gd a lines.json. Zdrojové předlohy jsou v scenar/pet, záloha převodních dat IV v scenar/archiv4. Převod a PDF jsou v tools/vazby.py, byti.py a recording_pdf.py. Testy jsou v tests, game/echo/tests a scenar/pet. Informace o mapě, hudbě a licencích zůstávají v docs. V této změně nepřibyly cizí modely ani placené služby.

### Co bylo vyzkoušeno

| Zkouška | Výsledek |
| --- | --- |
| Referenční JavaScript a Godot graph | Každý prošel 900 variant. Pokrytí 90 scén a všech 146 statických voleb. Bez chyby. |
| Node 24.22.3 | Export, samostatný start, textový vstup, tři testovací úkoly, opakované rady, zneplatnění tlačítek, načtení, epilog i simulované nedostupné úložiště prošly. |
| Python | 61 kontrol včetně vazeb, starší konfigurace, chráněných citací a dabingu prošlo. |
| Chromium | Automatizovaně načten obsah stránek. Změna scény ve všech 90 případech, záložky, úprava českého textu, stažení a načtení JSON a první volba ve hře prošly. |
| 3D hra | Skriptované průchody zahrnuly všech pět voleb u stínu, odchod i setrvání Ornithus, všechny možnosti jadérka, přerušení poslechu, návrat pro radu a uložení. Grafický průchod na Mesa llvmpipe 1152 × 648 prošel 339 kontrolami. |
| Exportovaný Patrik.pck na Godotu 4.7.2 pro Linux | graph, byti (348 kontrol), ways (80), editor_byti, mix (19), fox a export_check skončily úspěšně. Otevřel se editor obyvatel s 88 definicemi. |
| PDF | Ověřeno přesně jedno uvedení každé cesty k nahrávce ve společném PDF a odpovídajícím listu role. |

Příkaz pro zopakování příběhové zkoušky je `godot --headless --path game --script res://echo/tests/byti.gd`. Používej vždy čistý testovací profil. Pro změnu průchodu nastav proměnnou prostředí BRANCH například na 0, 1, 2, 3, 4, 5, 6, 7 či 9. Spouštění testů přímo nad herním profilem může měnit pozice. Pro export_check přidej za název skriptu `-- --open-npc-editor`.

Testovací skript se mezi vzdálenými stanovišti přesouvá přímo. V jeskyni používá pohyb postavy. Samostatná kontrola cestovních kamenů projela všech 14 bodů i návrat. Nebyl ručně projit každý metr terénu ani vyzkoušena každá kombinace voleb. Grafická kontrola probíhala na Linuxu, bez dostupného V-Sync. Chromium v této relaci blokovalo přímé file URL, test proto načetl lokální obsah stránky v paměti. Chování úložiště ověřuje také web.test.mjs. Nativní EXE pro Windows x64 bylo sestaveno, přímo ve Windows nebylo spuštěno.
