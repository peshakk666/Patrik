# ELOHIM · původ dat a licence

## Geografie

- © OpenStreetMap contributors, [ODbL 1.0](https://www.openstreetmap.org/copyright). API 0.6 map v XML. Použity čtyři výřezy mezi 15,210–15,303° E a 50,500–50,578° N. Způsob stažení, výběr cest a úpravy jsou v tools/build.py. Odvozená vektorová data a masky OSM v game/echo/map jsou k dispozici ve zdrojovém ZIPu pod [ODbL 1.0](https://opendatacommons.org/licenses/odbl/1-0/). Využity i značky ref:ruian:building. Zdrojová XML nejsou přibalena. K rozšiřování na větší území použijte regionální výřez OSM, opakovaně nestahujte stejná data.
- © ČÚZK, [DMR 5G](https://geoportal.cuzk.gov.cz/Default.aspx?mode=TextMeta&metadataID=CZ-CUZK-DMR5G-V), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Ověřený [ArcGIS ImageServer](https://ags.cuzk.gov.cz/arcgis2/rest/services/dmr5g/ImageServer) vydal 2000 × 2800 vzorků F32 TIFF, UTM 33N. Ořez, bilineární převzorkování, v okolí nádvoří zploštění a náhrada kuželů originální geometrií. Rastrové výšky uložené v centimetrech. Stínování atlasu spojuje upravený výškopis s maskami OSM.
- Detailní oblast V11 zachovává původní data a RÚIAN. Viz zdroje.md včetně rozdílu mezi bodem sídla a značkou v OSM. Hráč sleduje alternativní krajinu. Trasa není turistickým doporučením.

| Ověřený bod OSM | Šířka N | Délka E |
|---|---:|---:|
| [Žernov](https://www.openstreetmap.org/node/1587332436) | 50.5567451 | 15.2696427 |
| [Sýkořice v obci Žernov](https://www.openstreetmap.org/node/1587332417) | 50.5492233 | 15.2663527 |
| [Baba](https://www.openstreetmap.org/node/10309163515) | 50.5162502 | 15.2301500 |
| [Panna](https://www.openstreetmap.org/node/10309163514) | 50.5162779 | 15.2315590 |

Při návrhu byly prohlédnuty [oficiální web hradu](https://www.hrad-trosky.cz/cs), [článek o hradu](https://cs.wikipedia.org/wiki/Trosky_(hrad)), letecký snímek Hrad Trosky, letecký snímek.jpg, Trosky Castle Cesky Raj.jpg a historický půdorys Král 1895 z Wikimedia Commons. Snímky nejsou přibalené ani použité jako textury. Dvě nestejně vysoké věže stojí na protilehlých kuželech ve vzdálenosti asi 100 m. Nadmořské výšky kuželů podle reference jsou 502 a 511 m. Silueta, výšky zdiva a hradní areál jsou interpretace.

## Grafika a zvuk

Poly Haven zveřejňuje vlastní assety jako [CC0](https://polyhaven.com/license). V game/echo/art jsou stažené bezešvé sady 1K v JPEG, u každé Diffuse, nor_gl a Rough. Mapování, přebarvení, míchání a pohyb jsou vlastní.

| Asset | Použití |
|---|---|
| [forrest_ground_01](https://polyhaven.com/a/forrest_ground_01) | lesní podklad, vlhkost, louky |
| [rocky_terrain_02](https://polyhaven.com/a/rocky_terrain_02) | cesty, skalní povrch, tónované kužely |
| [pine_bark](https://polyhaven.com/a/pine_bark) | kmeny, kořeny, polena |
| [mossy_stone_wall](https://polyhaven.com/a/mossy_stone_wall) | věže, zdi, objekty u cest |
| [mossy_sandstone](https://polyhaven.com/a/mossy_sandstone) | kruh, brány, průrvy a ohniště |

U rock_moss_set_01, pine_tree_01 a mossy_forest jsem ověřil dostupnost přes API Poly Haven. Do hry jsem je nepřidal. Modely stromů, skal, Svědka a hradu vznikají z geometrie v GDScriptu. Lesní ruchy, vítr a ptáci jsou z dodaného projektu V11, ostatní nové zvuky generuje tools/resonance.py. V11 obsahuje vlastní procedurální materiály a domy, popis v dokumentaci V11-domy.md. Nová distribuce nepřidává cizí modely ani placený obsah.

Písmo Noto Serif Display, SIL Open Font License 1.1, viz FONT.txt. Hra používá Godot Engine 4.7.2 stable a jeho oficiální exportní šablonu pro Windows, MIT, viz GODOT-LICENSE.txt a GODOT-COPYRIGHT.txt s údaji o knihovnách třetích stran. Změny hry nejsou oficiálním produktem autorů dat ani enginu.

## Doplnění k III
Geografie a podklady původní verze se nemění. Texty a logika kapitoly Kdo klepe potřetí pocházejí z uživatelem poskytnutého Elohim-II.zip. Předloha uvádí Jana Lajnera, ELOHIM (2026). Citace mají v datech čísla stran. Hra používá přizpůsobené řízení scén a vlastní prostorové postavy místo obrazových předloh Jana a Martina. Archiv samostatné předlohy je ve zdrojovém balíčku v predloha. Její obsah není označen jako volné dílo. Před veřejnou distribucí je třeba ověřit práva k textům i ilustracím. Nové zvuky kroků byly syntetizovány v tools/resonance.py. Nová geometrie duchů, světel a znamení vzniká přímo v Godotu. Žádné nové externí knihovny zvuků ani modelů.

## Patrik, cesta za Elohim

- Příloha Patrik.zip obsahuje Dvojice.png, Krajina.png, Kohouti.png, předlohu pout.json a podklady k plamenům. Portréty a krajina se načítají ze složky game/pilgrimage. Nové herní modely jsou vlastní stylizovanou geometrií. Archiv Elohim-II.zip je předlohou původní příběhové kapitoly.
- Jan Lajner, ELOHIM, Světlo přichází s imaginací pochopení téhož, první vydání 2026, PDF od uživatele. U úryvků hra uvádí strany. Doprovodné promluvy postav jsou herní adaptace. Samostatnou knihu hra neobsahuje.
- In Nomine Patrik, soubor in nomine patrik finalni verze11.mp3 dodaný uživatelem. Uloženo beze změny jako game/Hudba/Patrik.mp3, SHA-256 f159f082edb6901e24b857b6be31097579584b8982c6a5bd877e1a7ec6f5ae4c. Krátký tón ladičky note.wav vznikl syntézou. Melodie se přehrává v několika výškách.
- K uživatelským předlohám, textům a písni se nepředpokládá licence CC0. Před veřejným vydáním ověřte práva k jejich další distribuci. Licence geografických dat, Godotu, písma a materiálů Poly Haven jsou uvedeny výše.

## Patrik II

Atlas v game/rpg/atlas.json obsahuje odvozenou databázi © OpenStreetMap contributors pod [ODbL 1.0](https://www.openstreetmap.org/copyright) a obrysy z již zpracovaných podkladů ČÚZK INSPIRE BU, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Úpravy v tools/atlas_points.py zahrnují projekci, ořez, výběr názvů, odstranění opakovaných ID, adresy a prioritu popisků. Údaje z OSM s odkazem na RÚIAN nejsou samostatným aktuálním výpisem z registru. Původní umístění domů se nemění. Databáze je součástí zdrojového ZIPu. Vymyšlené názvy mýtin, jeskyně a obřadů jsou autorská herní vrstva.

Lišky, postroj, vozík, kameny, komnata, postava Ornithus, lišejník a zvuky píšťalky a strun vznikly procedurálně pro tuto etapu. Zůstávají dříve uvedené licence hudby, obrázků a textur. Nejsou přibalené cizí hlasové modely ani syntetické řečové nahrávky. Volitelný samostatný server může využít Piper. Před další distribucí ověřte práva k vybranému modelu a nahrávkám. Export scénářů vyžaduje ReportLab a vloží podmnožinu dostupného písma, v tomto vydání [DejaVu Sans](https://dejavu-fonts.github.io/License.html).

### Svět za závojem VI

Materiály dřeva, listů, pískovce, tůně, mlžných vrstev a Duchovního zraku používají vlastní kód, procedurální geometrii a obrazová data dříve zařazená do projektu. Přehled původu podkladů zůstává výše. Nebyly přidány nové externí sady modelů ani textur. Osm zvuků ve složce game/veil vzniklo vlastní syntézou v tools/veil_audio.py při 24 kHz. Nahrávky z cizích zvukových knihoven nejsou jejich součástí. Déšť v obci a zvuk hromu používají také stávající herní zvuky. Původní česká hudba a pokyny pro doplnění dabingu se nemění.
