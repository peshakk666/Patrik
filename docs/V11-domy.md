# Žernov V11 · Domy a otevření editoru

## Jak otevřít editor obyvatel

Ve spuštěné obci stiskněte **F8**. První stisk vytvoří editor a přepne hru do vývojářského režimu. Další stisk otevřený editor zavře, u rozpracované postavy nabídne zahodit změny. Tlačítko **Vývojářský režim · F8** najdete vlevo dole nad autorským údajem mapy. Toto tlačítko a klávesová zkratka **Ctrl+Shift+I** fungují i při spuštění přes F5. V režimu zachycené myši uvolní kurzor Esc.

Godot může při vývoji zpracovat F8 jako příkaz k zastavení běžící hry, zejména ve vloženém herním okně. V takovém okně použijte tlačítko nebo alternativní zkratku. Samostatnou hru s vývojářskými nástroji spustí ve Windows přiložený soubor **Spustit-NPC-editor.cmd** s Godotem 4.7.2 Standard. Dřívější argument `-- --npc-editor` dál umožňuje vytvořit editor už při startu. V10 při běžném startu editor vůbec nevytvořila a obsluha F8 byla přímo v tomto chybějícím objektu. V11 má vstup do režimu připojený k běžící herní scéně.

## Domy v obci

Barevnost a členění vycházejí ze studia dodaných modelů **house-2** a **medieval-house-3**. První model kombinuje sedlovou střechu s okenními římsami a kamennou podezdívkou. Druhý má výrazný vchod, dřevěné členění a malou předsazenou stříšku. Pro Žernov vznikly nové materiály a detaily odpovídající velikosti původních staveb. Archiv **wooden-house-from-jacowlan-polandlow-poly.zip** přesahoval 32 MiB podporovaných přenosem. Roubená varianta je vlastní návrh.

- Omítané domy získaly slonovinový, pískový, tlumený zelený nebo narůžovělý nátěr. Dřevěné varianty mají vodorovné roubení či svislé bednění. Kamenný sokl má vlastní kresbu spár a reliéf.
- Materiál trojúhelníku ve štítu lze kombinovat s fasádou spodního podlaží. Dřevěné štíty s dostatkem místa mají větrací otvor s lamelami.
- Na sedlových střechách se krytí hřebene vytváří jen podél sdílené vodorovné hrany dvou klesajících rovin. Krytiny zahrnují pálenou tašku, tmavší keramiku, břidlici, šindel a falcovaný plech. Ploché střechy používají plech.
- Varianty vchodů kombinují rovnou nebo sedlovou stříšku s dřevěnými dveřmi. Denní a noční textura oken navazuje na existující systém rozsvěcení. Krajina u vody má tlumenější trávu, koruny stromů a odlesky.
- Výběr materiálu je reprodukovatelný podle geografického ID a typu objektu. Domy dál používají původní půdorysy, kolizní stěny, vchody NPC a systém ručních náhrad. Vzhled je herní odhad.

## Soubory a ověření

Nové textury jsou součástí projektu v **game/assets/v11**. Pro reprodukci barevných a normálových map spusťte v kořeni projektu `python -m tools.house_finishes`. Všechny obrazové podklady V11 včetně oken a dveří vznikají tímto skriptem. Obsah cizích FBX a jejich zdrojových textur zůstává mimo distribuční archiv. Licence geografických dat jsou v docs/zdroje.md.

Pro kontrolu v Godotu 4.7.2 použijte po importu následující příkazy z kořene projektu. Test editoru zapisuje zkušební data, proto ho spusťte s odděleným uživatelským adresářem.

```sh
godot --headless --editor --path game --import
godot --headless --path game --script res://tests/smoke_houses.gd
godot --headless --path game --script res://tests/smoke_editor.gd
godot --headless --path game --script res://tests/smoke_editor.gd -- --npc-editor
```

V linuxovém prostředí prošla kontrola 286 budov s osmi variantami materiálu stěn a pěti krytinami. Test našel 198 domů s více materiály obvodových stěn a 249 střech s hřebenovým krytím. Ověřuje rovněž počet vrcholů stěn a kolizí, původní souřadnice střech a sdílení materiálů. V samostatném grafickém okně otevřel editor stisk F8 zaslaný přes X11. Headless test prověřil i tlačítko, alternativní klávesovou zkratku a předchozí pracovní postup s parametrem. Test na nativních Windows a přímé ověření systémové klávesy ve všech režimech vložení editoru zůstávají otevřené.
