# ELOHIM III · Průvod duchů

## Jak začít
Rozbalte celý Windows ZIP do nové složky a spusťte ELOHIM.exe vedle ELOHIM.pck. Pokud máte rozdělené vydání, rozbalte všech šest ZIPů do jedné nové složky. V ní spusťte Spojit.cmd z prvního dílu. Skript složí ZIP a porovná SHA-256. Až pak rozbalte výsledný ZIP. Při návratu ke starší verzi obnovte také zálohu uživatelské složky. Nové vydání používá stejnou složku jako první ELOHIM.

- V Nové cestě zvolte Žernov nebo Sýkořice. Při prvním načtení se staví celá detailní obec. U ducha stiskněte pravé tlačítko a vyberte Oslovit. Zvolte otázku k jeho vzpomínce. H zobrazí ovládání obce. Y vás pěšky přenese na stezku k hradu. J v krajině otevře obec.
- Na Troskách táhněte stisknutým kolečkem ve vodorovném a svislém směru. Kolečkem přibližujte. Z srovná natočení, sklon i zoom. Otáčí se herní kamera. Atlas na M zůstává orientovaný na sever.
- Pro příběhovou kapitolu vyberte Kdo klepe potřetí. U Jana stiskněte I, vyberte otázku a přijměte úkol. Tab přejde k cíli, I spustí zkoumání i rozhovor s blízkou duší. V druhé zkoušce nejprve oslovte Martina. Po každé volbě se vraťte k ohni a odpovězte. Po zavření rozhovoru se postup uloží. E u ohně zachovává samostatný rozhovor se Svědkem.
- Obvyklá složka pozic je %APPDATA%/Godot/app_userdata/ELOHIM. Zálohujte ji před prvním spuštěním. Historie pěti zkoušek je součástí paměti cesty. Samostatný HTML a Godot prototyp z přílohy nepřenáší rozehraný stav do této hry.

## Změny
- echo/main.gd reaguje na tažení stisknutým prostředním tlačítkem v režimu hry. Ukládá sklon, starým záznamům doplní bezpečnou hodnotu. Zachována jsou Q a E, interakce a přiblížení.
- echo/footfalls.gd, echo/soundscape.gd a tools/resonance.py nahrazují staré opakované údery dvanácti krátkými mono vzorky. Výběr ze čtyř variant pro každý ze tří povrchů neopakuje předchozí variantu. Délka kroku je funkcí rychlosti. Stání, přemístění skokem na mapě a jízda nespouštějí zvuk bot. V obci rozlišujeme cestu a nezpevněný terén. Hlasitost určují Zvukové efekty, v obci B ztlumí zvuky.
- echo/village_magic.gd, lantern_glow.gdshader a materiály prostředí dávají Žernovu zlaté lucerny a fialový soumrak, Sýkořicím tyrkysové světlo a chladnou mlhu. Dva zavěšené symboly, záře luceren, třpyt a podsvícená okna doplňují původní domy. Osvětlení přechází mezi oběma oblastmi. V nastavení lze vypnout mlhu nebo záři. Původní půdorysy, cesty a výškopis zůstaly zachované.
- npc/procession.gd vytváří 80 duchů se stabilními ID a šesti tématy vzpomínek. NPC používají stávající síť cest, režim vzdálené simulace, editor a systém rozhovorů. Jsou rozděleni mezi dvě oblasti a během dne se pohybují. Kolemjdoucím uhýbají, hráči fyzicky neblokují cestu. Pláště se vlní a postavy se při rozhovoru otáčejí. Osm původních obyvatel zůstává lidských. Počet duchů změníte v game/npc/settings.json volbou spirits. Před snížením počtu zkontrolujte ručně definované vztahy na odstraňovaná ID.
- F8 nebo Ctrl+Shift+I otevře editor. Při spuštění uvnitř vývojového prostředí Godot může F8 zachytit příkaz Stop. Použijte druhou kombinaci nebo Spustit-NPC-editor.cmd. Duchové s ID duch- mají zvláštní náhled. Barva oděvu, šířka a výška mění jejich model, účesy a běžné civilní oblečení jsou skryté pod pláštěm. Doplňky a odstín záře určuje ID.
- game/flames propojuje logiku a dialogy z přiložené samostatné kapitoly se skutečnou mapou. Deset příběhových duší a Martin jsou odděleni od generované populace. Jana představuje Svědek. Stanoviště jsou fikční, některé činy u předmětů jsou textové volby. Interiéry se nenačítají. Archiv předlohy je samostatně v predloha. Původ dat uvádí ELOHIM-ZDROJE.md.

## Ověření tohoto vydání
Použit Godot 4.7.2 Standard na Linuxu. Testy zapisují pozice. Pro opakování vždy použijte prázdnou testovací složku pro uživatelská data. Skripty Godotu se spouštějí z game příkazem godot --headless --script res:// následovaným příslušnou cestou bez mezery.

| Kontrola | Výsledek |
|---|---|
| python -m unittest discover -s tests z kořene | 44 z 44 po doplnění vstupních dat V11. Zdrojový ZIP obsahuje vzorky area.osm a buildings.gml pro test překryvů. |
| echo/tests/smoke.gd | 16 z 16, včetně ohniště, schodů, brány, uložení, F8 a návratu přes hranici. |
| echo/tests/spirits.gd | 0 selhání. Syntetické vstupní události přes Godot ověřily pohyb kamery se stisknutým kolečkem, bez něj a návrat Z. Ověřen rytmus chůze a klid. |
| Obce ve stejném testu | 88 obyvatel. V Žernově bylo 37 aktivních duchů, 6 do 15 m. V Sýkořicích 22 aktivních, 8 do 15 m. Během 150 fyzikálních snímků se o více než 35 cm posunulo 9 a 12 postav. Ověřen rozhovor a odpověď na vzpomínku v každé obci. |
| flames/Test.gd a echo/tests/chapter.gd | 32 kontrol logiky. V reálné scéně dokončeno 5 z 5 zkoušek včetně uložení a obnovy. Zopakováno s exportovaným PCK. |
| echo/tests/passage.gd -- --full | V exportovaném PCK překonáno 6 551,99 m po dálkové trase do nádvoří bez zablokování. Ověřen kontakt s ohništěm. |
| echo/tests/export_check.gd -- --open-npc-editor | V exportovaném PCK otevřen editor s 88 definicemi, návrat do menu, mapa a dialog. |

Vykreslení GL Compatibility proběhlo při 1280 × 720, Mesa llvmpipe LLVM 19.1.7, CPU AMD EPYC 9V74, limit dvou CPU. Čtyři úvodní snímky v Žernově trvaly celkem 8,28 s a v Sýkořicích 5,13 s. Počty vykreslovacích volání byly 1 303 a 1 636. Jde o krátkou kontrolu softwarového vykreslování během dalších testů, která neodhaduje FPS na grafické kartě. Byly zkontrolovány snímky obou obcí a detail ducha. Opraveno překrytí hráče, umístění znamení nad autem a kontrast údajů o mapě.

Windows x64 EXE je nepodepsaný export. Nativní Windows, fyzická myš, poslech přes reproduktory a výkon na herní grafické kartě nebyly ověřeny. Delší načtení detailní obce je synchronní. Vzdálená mapa Pouť nezobrazuje plný počet duchů. Uložený stav obyvatel sdílejí různé cesty. Změny rozvrhů mohou ovlivnit počty v jednotlivých místech. Zbylá omezení staršího základu jsou v ELOHIM.md.
