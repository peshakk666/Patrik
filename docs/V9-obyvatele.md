# Živá obec ve verzi V9

## Východisko a spuštění

Základem je uživatelský archiv Zernov-RPG-V8-Nebe-a-strechy.zip. Verze V8 má vlastní počasí, kalendář s denní dobou, tři režimy kamery, detailní střechy, zahradní ploty se vstupy, zvířata a provozuschopná auta. Obyvatelé využívají tento čas, reliéf a stávající dveře. První spuštění čistě rozbaleného projektu vyžaduje import prostředků v editoru. Pro terminál použijte `godot --headless --editor --path game --import` a poté `godot --path game`.

Před vchodem otevřete pravým tlačítkem nabídku klepání a zvonění. U osoby otevře stejná nabídka rozhovor. F8 zobrazí seznam a vyhledávání podle jména, stavu a domu. Vyberte osobu, použijte **K obyvateli** a podle potřeby posuňte čas klávesou L. V menu lze zobrazit síť cest v okruhu 180 m, vybranou trasu, tvary kolizí v okruhu 14 m nebo nastavit zrychlení času. Během rozhovoru jsou pohybové vstupy hráče zablokované.

## Simulace a grafika

Identitu, vzhled, osobnost, inventář, zaměstnání, vazby, zůstatek peněz, vztah k hráči a posledních 24 významných rozhovorů uchovává logický záznam. Hra rozmisťuje domácnosti podle dostupných obytných půdorysů u obou sídel. Shodný seed, vstupy a konfigurace reprodukují stejné postavy. Názvy osob vznikají nezávisle na geodatech. Obydlení, pracovní místa, časový plán i zvonky jsou součástí herní fikce.

Pěší graf má 4 573 uzlů a 272 dosažitelných vchodů všech typů včetně pracovišť. Je odvozen z oříznutých os OSM. Na přístupových úsecích využívá lokální vyhledávání kolem půdorysů, zahradních plotů a vybraných typů stromů. Trasy obsluhuje Godot AStar2D v lokálních metrech. Výška a pohyb venku jsou trojrozměrné. Blízké postavy používají kapsli, gravitaci, přichycení ke svahu, reakci na zablokování a opakovaný pokus o trasu. Dálkové trasy postupují po hranách v půlsekundovém intervalu. Uvnitř budovy se uvolní tělo i model. Hranice pro vytvoření a uvolnění modelu jsou 64 a 82 metrů.

Program podporuje pracovní den, víkend, důchodce, práci mimo obec, nákup, návštěvu domácnosti a procházku. Přechod do domu doprovází krátké zastavení a gesto. Zdivo zůstává uzavřené. Po zaklepání systém vybírá přítomného obyvatele, čeká na odpověď, kontroluje kapslí prostor před vstupem a současnou instanci postavy. Odpověď ovlivňuje spánek, denní počet zaklepání, trpělivost, vztah a reputace. Pro volání jiného člena rodiny musí rozhovor probíhat u jeho domu.

Modulární oděvy, odstíny vlasů, účesy, brýle, batohy, vousy a čepice používají vlastní jednoduchou geometrii. Délka kroku vychází ze skutečné rychlosti těla. Večerní rozsvěcení oken se místně liší, u vybraných vstupů přibyla mosazná tlačítka. Model rázu krajiny, vegetaci, střechy a oblohu poskytuje přiložená V8.

## Úkoly, uložení a konfigurace

V rozhovoru lze převzít vzkaz, vyzvednout u jiného člověka pohlednici nebo navštívit konkrétní vstup. Zpět u zadavatele se vyplatí odměna a změní vztah. Předání pohlednice mění inventář všech zúčastněných. Zaměstnání poskytuje jednoduchou mzdu při příchodu, nejvýše jednou za herní den.

Soubor game/npc/settings.json obsahuje počet obyvatel, seed, jména, barvy, vzdálenosti a dva výchozí rozvrhy. Záznam `[980,"WANDERING"]` spouští procházku v 16:20 s osobním časovým posunem. Pole schedule_week a schedule_rest lze přepsat pro jednotlivou postavu. Pole remote_pace volitelně mění násobek dálkové chůze, výchozí hodnota je 9. V game/npc/dialogs.json jsou témata, podmíněné větve s odpověďmi, předměty, odměny a zadání úkolů.

Vlastní definice patří do game/custom/residents.json. Pro výběr budovy v kořeni projektu použijte:

```sh
python -m tools.village --homes
python -m tools.village --assign moje-editorka ID_Z_VYPISU Alena
```

Hodnota u people.moje-editorka může dále obsahovat last, nick, age, sex, home, work, hair, outfit, clothing, footwear, traits, relations a osobní rozvrh. ID shodné s procedurálním, například obyv-0001, přepisuje odpovídající postavu. Nové ID přidá dalšího člověka. V objektu households lze pod ID obytné budovy uvést například `{"members":["moje-editorka"],"capacity":2,"type":"pár"}`. Kapacita doplní zbývající explicitní místa. Při vlastní konfiguraci ponechte v objektu traits všechny osobnostní klíče, které hra používá.

Pro změnu dveří zadejte v objektu doors pod ID budovy position jako lokální [X,Y,Z] středu dveří, angle jako úhel kolem Y v radiánech a front jako bezpečný bod [X,Z]. Po změně geometrie spusťte `python -m tools.village` s balíčky z requirements.txt. Náhradu umístěte do stěny skutečného půdorysu. Automatická generace mapy nezasahuje do ručních definic.

Uložení běží každých 45 s, při zavírání okna a tlačítkem v F8. Ukládá se do user://village-*.save. Slot vychází ze seedu, počtu, geografické mřížky a ručních definic. Zápis jde přes dočasný soubor a přejmenování. Neznámá verze se nepřepíše. Uložení zachovává obyvatele, trasy, den, čas, počasí, úkoly, peníze a inventář. Po načtení se uzavře rozehraný rozhovor. Stav vozidla a polohu hráče tento slot neukládá.

## Kontroly a měření

Ověřeno v Godotu 4.7.2 stable na Linuxu. Po importu prošla základní scéna samotné V8 a integrační kontrola se třemi obyvateli. Produkční konfigurace obsahuje 30. Testy V4–V8 pokryly terén, teleportaci, mapu, dekorace, vegetaci, vozidla, ovládání kamery, oblohu a střechy. Starší samostatný test vozidla prošel s varováním o neuvolněných objektech při ukončení testovacího procesu.

Python sada obsahuje 44 úspěšných testů. Přibylo ověření, že vchody vedou k jedné dosažitelné síti a hrany mají odstup od plotů. Tři starší testy kontrolních součtů po importu mylně pokládaly *.import za geografická data. Oprava vynechává výhradně metadata importéru a dál kontroluje původní mapové soubory.

Test smoke_npc.gd ověřuje stabilní generování, překážku v místě objevení, klepání a jeho časový zámek, odpověď, rozhovor, úkol s odměnou, prázdný dům a spící obyvatele, uložení, obnovení, ochranu proti neznámé verzi, rozdíl víkendu a pracovního dne a přechod mezi lokální a vzdálenou simulací.

| Obyvatelé | Vytvoření populace | Čtyři dny logických přechodů | Nejvíc modelů v krátkém testu | Medián aktualizace NPC | 95. percentil |
|---:|---:|---:|---:|---:|---:|
| 30 | 3,1 ms | 136 ms | 17 | 2,42 ms | 3,40 ms |
| 100 | 5,0 ms | 506 ms | 18 | 3,05 ms | 3,96 ms |
| 250 | 7,7 ms | 1 230 ms | 18 | 3,02 ms | 4,72 ms |
| 500 | 14,1 ms | 2 524 ms | 36 | 6,37 ms | 9,12 ms |

bench_population.gd vybírá hodinové cíle během 96 herních hodin a zrychleně prochází trasy bez renderu. bench_active.gd měří čas v aktualizační metodě obyvatel po 120 skutečných fyzikálních snímků u výchozí pozice hráče. Výsledky nezahrnují vykreslení a celé náklady fyzikálního serveru. Nejde o garanci FPS nebo výkonu v davu 500 viditelných modelů.

## Soubory a otevřené body

- game/world.gd propojuje V8 se simulací, vstupy a ukládáním. game/npc/village.gd řídí stavové přechody, vstupy do budov, trasy, peníze a perzistenci.
- game/npc/population.gd vytváří identity a domácnosti. game/npc/person.gd používá geometrii a animace. game/npc/menu.gd poskytuje rozhovory, úkoly a vývojářské nástroje.
- tools/village.py a game/npc/navigation.json propojují dveře s cestami. game/tests a tests/test_village.py obsahují kontrolní scénáře. game/assets/window.gdshader upravuje večerní vzhled.
- Nové tvary a zvuky klepání a zvonění vznikly pro projekt. Nové externí assety ani AI služby nebyly použity. Licence původních zdrojů jsou v docs/zdroje.md.

Pro další vývoj má největší hodnotu delší průchod hrou v grafickém režimu na cílovém Windows PC, hlavně setkávání několika lidí v úzké brance a dynamické překážky po přesunutí vozidla. Každý jednotlivý dům nebyl ručně prošlý. Pohyb na dálku zjednodušuje rychlost a dočasné překážky. Interiéry, otevírání dveřního křídla, hledání skutečných sedadel a komplexní ekonomika nejsou součástí této verze. Gesta, telefonování a odpočinek jsou stylizované pózy. Čtyřdenní test ověřuje logické přechody; nešlo o čtyři dny nepřetržitého grafického hraní.
