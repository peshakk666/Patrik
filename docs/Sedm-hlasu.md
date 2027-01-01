# Patrik IX · Sedm hlasů · 9.1.0

Když necháš poslední jablko kosům, uslyšíš u stromu zpěv. Zkus se zaposlouchat až do konce. Je to pořád stejný pták?

![Patrik a kos u Jabloně dvou ocasů v Sýkořicích](qa/ix1/kos.jpg)

## Jak se vrátit

1. Dokonči libovolnou ze [sedmi výprav Paměti krajiny](Patrik-IX.md). Pokud máš uloženou hru z 9.0.0 s hotovou výpravou, můžeš rovnou otevřít Knihu cesty.
2. V nové hře se za půl minuty objeví první změna. Po 90 sekundách je místo připravené. Čas běží během hraní venku, i když stojíš, cestuješ se spřežením nebo jsi na opačné straně mapy. Při čtení, v pauze a v kurníku se zastaví. Návrat nemůžeš zmeškat.
3. Otevři **Tab → Poznání → Kniha cesty**. Pod rozhodnutím najdeš zbývající čas nebo název návratu. Tlačítko s názvem místa otevře detail v atlasu. Připravené místo poznáš ve vrstvě Průzkum podle zlaté zvukové vlny. Tlačítkem **Sledovat** můžeš zapnout kompas, klávesou **Esc** se vrátíš do knihy.
4. Jdi tam, kde ses rozhodl. U prvního jablka je to Jabloň dvou ocasů, váha u studánky už svůj úkol splnila. Sesedni a do pěti metrů od středu místa stiskni **E**. Vyber **Návrat** a potom **Zkusím to.**
5. Podle situace podrž **C**, jednou stiskni **R** a zůstaň sedět nebo zakokrhej přes **F**. Při naslouchání a sezení vydrž dvě sekundy. Hra ukazuje tvoje aktuální klávesy. Když mezitím odejdeš nebo načteš hru, vyber návrat znovu.
6. V Knize cesty přibude Patrikovo pozorování. Vybráním získaného tónu si ho můžeš přehrát a zjistit, kde jsi ho našel. Po všech sedmi návratech vyber u jabloně v Sýkořicích **Sedm hlasů pod jabloní**. Skladbu můžeš poslouchat opakovaně.

![Jednotlivé tóny v Knize cesty](qa/ix1/noty.jpg)

[Poslechnout ukázku sedmi tónů ze hry](qa/ix1/sedm-hlasu.mp3)

V této ukázce Patrik začal u hodin, prošel kolem strun a Kamenného oka a cestu zakončil pod jabloní. Je to záznam samotného nástroje ve hře. Zvolená větev určuje ladění. Jiná trasa změní pořadí tónů.

## Kde hledat

| Původní výprava | Místo rozhodnutí | Jedna možnost | Druhá možnost |
|---|---|---|---|
| Jablko, které nikdo neutrhl | Jabloň dvou ocasů | Černý zpěvák | Pod novou korunou |
| Kdo zakokrhal první? | Půlnoční struny | Nádech údolí | O chlup vedle |
| Dům, který si pamatuje | Hodiny za stodolou | Druhá snídaně | Výška sedu |
| Slepice a nekonečno | Oheň na rozcestí | Zkratka ven | Druhý okruh |
| Poslední obyvatel Žernova | Kamenné oko | Šestá čárka | Volné okno |
| Zahrada bez zahradníka | Zahrada bez vrat | Děravá konev | Přistávací plocha |
| Kohout, který odmítl ráno | Poslední sad | Střídání stráží | Kdo nás budí |

Na jedné cestě získáš nejvýše sedm tónů. O každém tónu rozhodla tvoje dřívější volba. Melodie zachovává pořadí, v jakém jsi návraty dokončoval. Dohrání všech sedmi je dobrovolné. Pět plamenů, Pouť peří i příběh Ornithus lze hrát dál nezávisle.

![Výběr návratu v atlasu](qa/ix1/atlas.jpg)

| V zahradě | Půlnoční struny |
|---|---|
| ![Babočka nad květy](qa/ix1/motyl.jpg) | ![Pokyn ke gestu](qa/ix1/struny.jpg) |

## Vývoj a úpravy

- Zachovej `path_*` a pořadí kroků v `game/rpg/content.json`. Texty a gesta návratů jsou v `game/rpg/returns.json`. Každé ID má dvě větve `a` a `b`, každá má název, nápovědu, gesto a zápis. Vybírej z `listen`, `sit` a `crow`.
- `paths.gd` předá rozhodnutí do `returns.gd` až po úspěšném uzavření úkolu. Čas odečítá venkovní simulace v `wild/field.gd`. Stavy odpovídají první stopě, mezistavu, připravenému místu a získanému tónu. `return_scene.gd` sestaví výjev při načtení místa nebo změně stavu. Zaniká spolu s místem. Drobná zvířata a dekorace nemají vlastní kolize. Animace se zastaví za hranicí 25 metrů nebo při omezení pohybu efektů.
- Čtrnáct ladění v `score.gd` používá čtyři původní nahrávky strun `game/wild/string0.wav` až `string3.wav`. Druhá položka každého ladění udává posun v půltónech. Přehrávání v krajině je prostorové, náhled v knize je přímý. Obě respektují hlasitost efektů. Graf v knize ukazuje relativní výšku. Jde o orientační zobrazení melodie.
- V původním záznamu `memory.rpg` zůstává stav výprav v `log` a rozhodnutí v `choices`. `ripening` uchovává jen zbývající časy, `heard` je uspořádaný seznam ID návratů, `chorus` připomíná spuštění celé skladby. Samotné gesto a přehrávání se po načtení nespustí. Návraty nepřidělují druhou odměnu. Starší verze neměla záznam o čase rozhodnutí, proto jsou její dokončené výpravy s platnou volbou ihned připravené.
- Jde o místní příběhové proměny. Rozvrhy obyvatel a průtok Tisovky zůstávají stejné. Nové modely, ovládací prvky a české texty vznikly pro hru. Používají stávající [materiály a zvuky](zdroje.md). Nepřibyly externí assety ani dabing.

[Spuštění a záloha](../START.md) · [Ovládání](OVLADANI.md) · [Testy](TEST-REPORT.md)
