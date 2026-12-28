# Žernov V8 – Nebe a střechy

## Spuštění
Rozbal celý ZIP do nové složky. V Godotu 4 (stejná verze jako u V7) zvol Import, vyber `game/project.godot` a stiskni F5. Mapa je již vygenerovaná, Python není ke hraní potřeba. Původní V7 se nepřepisuje. V projektu zůstává renderer GL Compatibility.

## Co je nové
- Souvislé střechy všech 286 původních staveb. Každá původní střešní plocha dostane plášť s horní krytinou, spodní plochou a obvodovým lemem o tloušťce 21,5 cm. Původní štíty a půdorysy zůstávají. Odstraněny samostatné trámy v hranách triangulace a oddělené přesahy. Dřevěné detaily fasád se vytvářejí jen od základů, nikoli od štítu. Sedm vlastních textur: červené a okrové tašky, břidlice, šindele, mechová krytina, plochá krytina a lem.
- Otočná kamera ve všech režimech. Perspektivní pohled ze třetí osoby a první osoby (včetně pohledu na nebe), zachovaná izometrie, plynulý zoom. Kamera za autem se zapíná automaticky při nástupu, s pozvolným návratem za vůz po rozhlížení při jízdě a s fyzikální kontrolou překážek mezi kamerou a vozem. Při vystoupení se vrátí původní režim chůze. V autě lze přes V přepnout i na kameru nad kapotou a izometrii; vozy nemají modelované interiéry.
- Procedurální obloha s dvěma vrstvami mraků, sluncem, měsícem, hvězdami a denními barevnými změnami; mraky se posouvají a mění pokrytí i barvu podle počasí. Nižší grafická kvalita používá jednodušší oblohu.
- Nové syntetické zvuky vozidel: volnoběh, vyšší otáčky, hlubší motor pro dodávky/pick-upy/terénní vozy, start, klakson, brzdění, asfalt a štěrk. Motor reaguje na plyn a rychlost, zvuk pneumatik na povrch. Všechny zvuky fungují offline, jsou prostorové a při vystoupení se zastaví. Klávesa B vypíná i zvuk auta. Nejde o nahrávky skutečných automobilů.
- Všechna původní geografická data, 36 aut, ploty, zahrady, zvířata, vegetace a ostatní vrstvy V7 zůstávají.

## Ovládání
| Ovládání | Akce |
|---|---|
| V | Cyklus izometrie → třetí osoba → první osoba → izometrie |
| Prostřední tlačítko myši (stisk kolečka) + pohyb | Otočení a vertikální naklonění kamery ve všech pohledech |
| Pohyb myši v perspektivě | Volné rozhlížení při zachyceném kurzoru |
| Kolečko | Přiblížení/oddálení izometrie nebo třetí osoby |
| Q/E | Rotace pohledu |
| Z (fyzická klávesa) | Srovnání kamery, v autě zpět za vůz |
| Esc / levý klik | Uvolnit kurzor / znovu jej zachytit v perspektivě |
| G | Nasednout/vysednout (vystupovat v klidu) |
| WASD | Chůze / řízení vozidla |
| Mezerník | Skok / brzda |
| O | Klakson |
| U | Světla vozidla |
| X | Obnovit poslední bezpečnou polohu auta |
| B | Vypnout/zapnout zvuk |
| F, R/C | Volná izometrická kamera, změna výšky |
| J, K, L | Sezóna, počasí, čas +3 h |
| M/N | Velká mapa/minimapa |
| H | Nápověda |
| F6/F7 | Grafická kvalita / automatická kvalita |

## Ověření a omezení
V prostředí přípravy není Godot a přístup ke stažení enginu selhal na DNS. Bylo provedeno 42 automatických Python testů (geometrie, datová integrita, zvuky, textury a statické integrační kontroly); všechny prošly. U všech 286 střech je ověřena uzavřená geometrie pláště a pokrytí půdorysu s tolerancí 2 mm kvůli zaokrouhlení dat. Nejde o ověření skutečného obrazu v Godotu. FPS, kompilace shaderů, kamery a zvuk při jízdě ještě vyžadují běhovou kontrolu.

Po importu lze spustit tyto testy z kořene projektu (případně nahradit `godot` cestou k exe):

```powershell
python -m unittest discover -s tests -v
godot --headless --path game --editor --import
godot --headless --path game --script res://tests/smoke_v8.gd
godot --headless --path game --script res://tests/smoke_vehicle.gd
```

Pro vizuální kontrolu v Godotu: otoč kameru u domu z několika stran, přepni V do první osoby a podívej se vzhůru, potom přepni počasí K. U auta stiskni G, vyzkoušej W/A/S/D, brzdu, O, prostřední tlačítko, kolečko, V a opět G. Pokud kamera narazí na stěnu, může se záměrně přiblížit k vozidlu. Při velmi nízkém pohledu na terén je bezpečnostní omezení náklonu třetí osoby. V první osobě lze vzhlížet výrazně výše.

Generátor nových textur a zvuků je `tools/v8_art.py`. Obnovit je lze `python -m tools.v8_art` (pouze pro vývoj, ne pro hraní). Originální zeměpisná data zůstala beze změny.
