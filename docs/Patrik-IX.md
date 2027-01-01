# Patrik IX · Paměť krajiny · 9.0.0

Od verze 9.1.0 mají všechna rozhodnutí časový vývoj, pokračování a vlastní tón. Viz [Sedm hlasů](Sedm-hlasu.md).

Ke studánce se můžeš vrátit i po skončení příběhu. Někdy tam najdeš skořápku. U stejné vody můžeš také zjistit, jakou váhu má pecka, když kos odnese celé jablko po kouskách.

## První výprava

1. Na mapě **M** si v seznamu značek vyhledej **Jablko, které nikdo neutrhl**. Zvol **Sledovat**. V Sýkořicích sesedni ze spřežení a dojdi k Jabloni dvou ocasů. Nabídek tu může být víc, včetně původní Žízně kořenů.
2. Stiskni **E** a vyber název výpravy. Pokud se nabízí jiný blízký objekt, zkus **N** nebo **Shift + E**. Přijmi úkol a vyber, zda ho má kompas sledovat. Předchozí výběr se nezmění bez tvého pokynu.
3. Jdi ke studánce jižně od jabloně. Vedle vody stojí malá váha. Přibliž se do 3,6 metru a na zemi podrž **C** asi dvě sekundy. Na starém rozložení použij **N**. Na obrazovce se objeví Patrikovo pozorování.
4. Vrať se k jabloni. Vyber **!** u názvu výpravy. Rozhodnutí lze odložit. Když si vybereš, na místě zůstane stopa tvého rozhodnutí, v brašně listina a v Knize cesty zápis. Pro pozdější návrat postup ulož.

![Ptačí váha u studánky v Sýkořicích](qa/ix/vaha.jpg)

## Další místa

Všechny výpravy jsou dobrovolné. Stačí základní dovednosti. Akci lze zopakovat, pokud jsi při naslouchání nebo meditaci odešel moc daleko. U zakokrhání stačí jedno zavolání. Po meditaci vstaň pohybem.

| Výprava | Začátek i návrat | Cíl | Výchozí klávesa |
|---|---|---|---|
| Jablko, které nikdo neutrhl | Jabloň dvou ocasů | Ptačí váha vedle Studánky liščích stop | drž C |
| Kdo zakokrhal první? | Půlnoční struny | Dvojhlas u Pěti rozeznělých lísek | F |
| Dům, který si pamatuje | Hodiny za stodolou | Stůl pro dva v Zahradě bez vrat | R |
| Poslední obyvatel Žernova | Kamenné oko | Okno do deště u Skleněného deště | drž C |
| Zahrada bez zahradníka | Zahrada bez vrat | Kolečko vody u Koruny nad studní | drž C |
| Slepice a nekonečno | Oheň na rozcestí | Začátek kruhu u Hvězdy pastýřů | R |
| Kohout, který odmítl ráno | Poslední sad | Sluneční hřeben u Spadlých souhvězdí | F |

Výpravy přidávají sedm drobných staveb u stávajících míst. Jde o autorská místa. Geografická mapa, půdorysy, 52 původních nalezišť a jejich čísla zůstávají stejné.

## Kniha cesty, brašna a atlas

- **Tab → Poznání → Kniha cesty**. U 51 venkovních míst můžeš potkat některý ze šesti drobných pohyblivých jevů. Každé místo má vlastní text. U jabloně se lístek ukáže vždy, dokud ho nezapíšeš. Jinde má jev při načtení místa 57% šanci, kapky v dešti 90%. Pokus se opakuje po vzdálení přes 82 m a návratu do 62 m. Vyber **Chvíli pozorovat** a potom **Zapsat do knihy cesty**. Zapsané místo už další zápis nevytvoří. Vchod do kurníku zůstává volný.
- **I → Listiny, Dary, Výprava, Vše**. Kategorie pouze skryjí ostatní předměty. Číslo v rohu označuje původní přihrádku. Při přesunu tlačítkem se ukážou i prázdná místa. Přetažením můžeš prohodit dvě viditelné položky.
- **M → pravé tlačítko**. Ve vrstvě Průzkum můžeš mít 16 vlastních značek. Do pole napiš název a potvrď Enterem nebo tlačítkem Přejmenovat. Vyber Sledovat nebo Smazat značku. Značka ukazuje směr, neověřuje průchodnost. Cestovat lze dál jen podle pravidel cestovních kamenů. Když se značky překrývají, použij Seznam značek.
- **O při stání ve spřežení**. Patrik hvízdne, Rezka se ohlédne a po ní Slída. Za mokra a na sněhu zůstávají krátké stopy.
- **Nastavení → Svět za závojem → Podrobnosti krajiny → Roční období**. Volba mění vzhled, zvuky a drobný život. Rozvrh obyvatel dál běží podle původního herního kalendáře. Mimo obce automatika přebírá poslední známé období z obcí. Příběhový déšť má stále přednost.

![Kniha cesty](qa/ix/kniha.jpg)

## Stejný sad v průběhu roku

Snímky vznikly v Godotu ze stejného místa v sadech na místních souřadnicích X 310 m, Z −435 m. Střední kvalita, odpoledne, ortografická kamera. Při omezení pohybu ustane poletování květů a listí i posun stínů mraků.

| Jaro | Léto |
|---|---|
| ![Jarní květy](qa/ix/season1.jpg) | ![Letní sad](qa/ix/season2.jpg) |
| **Podzim** | **Zima** |
| ![Podzimní sad](qa/ix/season3.jpg) | ![Zimní sad](qa/ix/season4.jpg) |

## Poznámky k vývoji

- Identita výpravy je klíč začínající `path_` v `game/rpg/content.json`. Její tři fáze jsou nabídka, provedení gesta a volba při návratu. Druhý krok má ID místa a sloveso `listen`, `sit` nebo `crow`. Položka `offset` je posun X, Z v metrech od středu místa. `motif` volí model, `endings` nabízí odpovědi a následky. Odměna je unikátní listina v `items`.
- `rpg/paths.gd` sleduje podmínky, `rpg/core.gd` zapisuje postup a přiděluje odměnu. `rpg/landmark.gd` vytváří místní modely a po načtení obnoví změny podle `rpg.choices`. Změny jsou malé výjevy u míst návratu. Nemění hydrologii Tisovky ani rozvrhy vesničanů. Neprobíhá další simulace růstu v čase.
- `wild/moments.json` obsahuje 51 dvojic nápovědy a pozorování. `wild/moment.gd` střídá lístek, zvon, jiskry, vejce, kapky a zrcadlo. Nejde o 51 samostatných 3D modelů. Volitelné jevy nemají kolize.
- Ponechána složka `user://`. Do `wilderness` přibyly `marks`, `selected_mark`, `recollections`, `last_season` a `greeted`. Při načtení staré pozice se nové kolekce založí prázdné. Rozpracované gesto se po načtení provede znovu. Volba vzhledu krajiny je v uživatelském nastavení. Starší verze hry novým zápisům nerozumějí, proto si uchovej původní zálohu.
- Modely, animace, shaderové úpravy i texty této aktualizace jsou původní práce pro tento projekt. Znovu se používají materiály a zvuky původní hry. Viz [zdroje](zdroje.md). Nové záznamy jsou textové. Nebyl přidán žádný hlas ani generovaný dabing.
- Export používá stávající filtr pro `rpg/*.json` a `wild/*.json`. Návod k ověření a měření je v [testovacím reportu](TEST-REPORT.md).
