# ELOHIM · technický report vývojové verze

## Hratelná oblast

Převzatý ZIP Žernov V11 byl porovnán po rozbalení s dodanými třemi částmi. Obsah souhlasí. SHA-256 kompletní předlohy je `be38cfa958628daeae1f2eae7515dde73d0403aee51c51211a833cf865e92319`. Pro návrat použijte tuto původní kopii v samostatné složce. Herní úpravy v game/custom i původní mapa jsou zachované.

Hlavní prostor je detailně zpracované nádvoří, lesní přístup a blízký kruh. Cesta pod Troskami trvá při běžné chůzi asi tři čtvrtě minuty. Vlastní model hradu používá nepravidelné kužely, odlišně široké věže, střílny, ochoz Baby, severní bránu a rozpadlé hradby. Na nádvoří je přístupná malá vyhlídka nad 15 schody. Kolem ohně obíhá zlatá linka. Plameny jsou čtyři překřížené plochy se shaderem, prostorové jiskry, kouř, žhavý základ a kolísavé světlo. Na blízké kameny a látku dopadá přímé světlo.

Svědek má vyhrazené ID `trosky.svedek.01`, vlastní scénový objekt a ručně napsané odpovědi. Kapuce se otáčí za hráčem, plášť se vlní, během řeči se mění pohyb hlavy a ruky. Vedle prvního dialogu lze mlčet, sedět, meditovat, uložit vzpomínku a ptát se na minulost. Déšť v rozhovoru ovlivní mlhu, meditace oblohu, kruh zpomalí příběhové hodiny. Volby, úroveň vědomí a fragmenty zůstávají v pozici. Zatím jde o malé důsledky. Neexistují boje, survival ani multiplayer.

Ve vrstvě obce zůstaly systém domácností, dveře, rozvrhy, vztahy, úkoly, editor, počasí, vozidla a mapové UI V11. Osm výchozích obyvatel má nové přezdívky, oděvy a repliky. Ruční definice mají přednost. Samostatná scéna V11 nadále používá svůj původní počet. F8 v samostatné hře otevírá editor a výroba přenosného EXE odstraňuje závislost na klávese Stop ve vloženém okně Godotu. Ctrl+Shift+I a tlačítka umožňují práci, i když hostitel F8 zachytí. Příčina původního ukončení hry na konkrétním Windows nebyla reprodukována.

## Souřadnice, terén a kolize

Rozšířený výřez má 5 184 × 7 104 m, přibližně 36,83 km². Výška pochází z DMR 5G. Pole 1 729 × 2 369 vzorků má třímetrový krok, sektory stranu 96 m a 32 × 32 buněk. Absolutní výška terénního rastru po lokálních zásazích je 257,06 až 486,58 m. Věže a čedičové kužely se renderují zvlášť. Mimo původní detailní scénu je 2 188 jednoduchých půdorysů budov z OSM. Obě sady se překrývají, jejich počty nelze sčítat. Původní síť V11 v obcích má krok 2 m. Bod přechodu na jihozápadě je poblíž 518325 E a 5598650 N. V rámci překryvu se liší detail povrchu.

Sousední sektory sdílejí vzorky hran a stejné výpočty normál. Viditelný terén je triangulovaný, fyzikální vrstva 16 obsahuje síť pro dotazy. Hráč je kapsle na vrstvě 2 s horizontálním pohybem move_and_collide proti vrstvě 1. Výšku bere z totožné interpolace trojúhelníků a profilu schodů. V obci platí fyzika V11 včetně skákání. Strmé skály a zdi jsou pevné. Přístup k ohni vede po trase z OSM s upraveným zakončením. Nádvoří nahrazuje jeden objekt OSM 1030634022 a upravuje sklon severního vstupu. Skalní kruh, podrost, světla, dotvořené zalesnění okolí přístupu a Svědek jsou fikce.

Vzdálenost sektorů omezuje množství načtených objektů. Blízké sektory mají přednost. MultiMesh dávkuje kmeny, koruny a byliny, vzdálenější porost přebírá zjednodušená geometrie kolem 115 m, nejjemnější tráva končí kolem 105 m. Kamera ořezává zeď na paprsku k hráči. Šumový průhled korun chrání postavu a ohniště.

## Nastavení a rozšiřování

- V Nastavení zvolte jednu ze čtyř kvalit a potom upravte hustotu, poloměr 1–4 sektory, stíny, mlhu a záři. Potvrďte tlačítkem Použít a vrátit se. Předvolby se ukládají do user://ether.json. Hudba, ruchy a efekty mají vlastní směšování v nové krajině. V obci zůstává původní zvuková logika s připojenou hlasitostí prostředí.
- L v krajině přepíná svítání, den, dva soumraky, měsíční noc, hustou mlhu a magickou noc. Hodnoty jsou v ether.gd. GL Compatibility používá výškovou a vzdálenostní mlhu, vlastní oblohu a průsvitné paprsky. Plná volumetrika a SSAO nejsou zapnuté.
- Výchozí hranice a hustota jsou v game/echo/config.json. Bounds zmenšujte pouze uvnitř výřezu se zachováním trasy a všech startů. Sektorové zobrazení může přesahovat herní limit na okraji. Změna velikosti zdrojových rastrů vyžaduje současnou úpravu tools/build.py, landscape.gd, atlas.gd a ground.gdshader. Hodnota motes násobí počet částic. Umístění zvláštních míst určuje ruins.gd. Zdroje a dialogy v editovatelných datech načítá main.gd.
- Osobní úpravy jsou v user://obyvatele-editor.json. Průběžná simulace V11 používá samostatný soubor village-….save. Příběhové pozice verze 1 jsou pout.json, ohen.json a záloha pout.bak.json. Čas a stav obce jsou společné pro všechny příběhové pozice. Hra obnoví polohu, oblohu a paměť. Neobnovuje přesný snímek fyziky ani rozpracovanou větu.
- Při doplnění replik v story.json odkazujte v poli odpovědí na existující klíče, volba sit spouští odpočinek. Pro nové NPC v obci použijte vývojářský editor a uložte postavu. Nezasahujte do vyhrazené identity Svědka.

## Ověření

Godot 4.7.2 stable, Linux x86-64, Python 3.12. Testy spouštějte s izolovanými uživatelskými daty. Testy zapisují pozice. Před prvním spuštěním nechte naimportovat grafiku a zvuky.

| Provedená kontrola | Výsledek |
|---|---|
| Kontrola CRC všech čtyř vstupních ZIPů, porovnání souborů | bez rozdílu |
| python -m unittest discover -s tests | 44 prošlo |
| Původní editor V11 bez argumentu | 5 kontrol bez selhání |
| smoke_v8, smoke_houses a smoke_npc nad původní scénou v projektu | 6 655 kontrol V8, 286 domů, 0 hlášených selhání NPC |
| smoke_editor s --npc-editor | 65 kontrol bez selhání |
| echo/tests/smoke.gd | 16 kontrol, otevření editoru, přepnutí vrstev, kontakt s ohněm, schody, brána, dialogy, paměť, načtení |
| echo/tests/check_data.gd | 7 atmosfér, nastavení, záskok na zálohu a odmítnutí šesti vadných záznamů |
| echo/tests/passage.gd -- --full | Nová vrstva, 300 bodů, 6 551,99 m simulované chůze, 0 blokací a kontakt s obrubou ohně. |
| echo/tests/guide.gd | Automatická chůze z lesa cca 167 m a z kruhu cca 205 m. Na dlouhé trase přibližně 6 538 m díky zkrácení zatáček. |
| Godot Windows Desktop export a načtení výsledného PCK linuxovým Godotem | V exportovaných datech otevřen editor s osmi obyvateli, návrat do menu, mapa a rozhovor. |
| Grafický běh | Zkontrolovány snímky menu, lesa, hradu, ohně, rozhovoru, mapy a nastavení. Na softwarovém X11 nebyla dostupná změna VSync. |

Při ověřování se opravilo zablokování u brány a kamenného kruhu, zbytečná odbočka trasy, překrytí prahu domem, přepálená půda, průhled korun, správa zvuku při odpojení scény a validace pozic. Kolizi ohně testujeme po synchronizaci fyzikálního snímku. Přechod z V11 byl testován zvlášť od průchodu novou mapou. Nebyl projit každý metr uvnitř původní detailní obce.

### Výkon

AMD EPYC 9V74, limit dvou CPU, paměťový limit 8 GiB. Bez hardwarového GPU. OpenGL 4.5 Compatibility, Mesa 25.0.7, llvmpipe LLVM 19.1.7. V testu bench.gd při 1920 × 1080 a střední kvalitě se po třech zahřívacích snímcích měřilo deset snímků na každém místě. Vývojové měření před závěrečnou úpravou LOD a průhlednosti.

| Místo | Čas 10 snímků | FPS | Vykreslovací volání |
|---|---:|---:|---:|
| Les | 31,197 s | 0,32 | 431 |
| U ohně | 22,906 s | 0,44 | 845 |

Cíl 60 FPS zůstává neověřený. Extrémně pomalé softwarové vykreslování neposkytuje předpověď pro hráčovu grafickou kartu. Na Windows je potřeba otestovat EXE, zvuk, F8, různé ovladače a delší hraní.

### Zopakování

```sh
python -m unittest discover -s tests
godot --headless --path game --import
godot --headless --path game --script res://echo/tests/smoke.gd
godot --headless --path game --script res://echo/tests/check_data.gd
godot --headless --path game --script res://echo/tests/passage.gd -- --full
godot --headless --path game --script res://echo/tests/guide.gd -- --full
godot --headless --path game --script res://tests/smoke_editor.gd -- --npc-editor
godot --path game --resolution 1920x1080 --script res://echo/tests/bench.gd
```

## Zbývající práce

- Krajina je hratelná, avšak detail mimo hrad, lesní přístup a původní obec je výrazně nižší. U vzdálených domů jsou výšky a střechy odhadované. Nejsou zpracované všechny multipolygony, detailní břehy, lávky, samostatné vodní objemy ani všechny ploty v rozšíření. Některé rostliny, balvany a drobné dekorace jsou průchozí.
- Kamenné věže jsou nepřístupné. Další skalní města, průzkumné jeskyně, siluety a svatyně nejsou rozmístěné po celé mapě. Vlastní mystické skalní útvary nepředstavují zaměřené pískovcové památky.
- Úroveň obyvatel se načítá synchronně. Otevření editoru nebo přechod do obce může na pomalejším počítači chvíli trvat. Další krok je rozdělit načítání V11 do menších dávek, sjednotit obě reprezentace obce po jednotlivých sektorech a doplnit měření dlouhých průchodů i ve vyšších kvalitách.
- Hrad je omezen dohledem a výškovým profilem. Neexistuje plynulý vzdálený horizont přes celý region. Zlepšení výhledu, stínů, průsvitnosti při zakrytí kameny, fyziky na krajích schodů a zvuku na skutečných reproduktorech zůstává předmětem dalších testů.
