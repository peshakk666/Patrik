# Použité zdroje a licence VII

### Nové textury

[Poly Haven, Mossy Sandstone](https://polyhaven.com/a/mossy_sandstone) · [licence CC0](https://polyhaven.com/license) · [záznam dostupných souborů](https://api.polyhaven.com/files/mossy_sandstone). Použity jsou 1K JPEG ze serveru dl.polyhaven.org. Umístění v projektu je game/labyrinth. V cliff.gdshader slouží Diffuse.jpg jako barva, nor_gl.jpg jako OpenGL normála a arm.jpg pro ambientní zastínění a drsnost. Modrý kanál kovovosti není pro pískovec potřeba. Materiál využívá prostorové mapování, zabarvení vrstev a mech. Detail normály lze omezit kvalitou skal.

Kontrolní součty SHA-256 zdrojových textur

```
61ccd3b5ec1f8d27ceee79bef9ced8064c7555570ea53d86ebac35fc337e2997  game/labyrinth/Diffuse.jpg
0373da7ef37ddd35c130eae67e50694894d0a39b9f802c35abafa247ce3db613  game/labyrinth/arm.jpg
67911c1de7fb7f5e2a98ec72ce7f77eaa15941a724e3ceeb2080966f7ebfcb3e  game/labyrinth/nor_gl.jpg
```

### Předlohy použité pro orientaci a proporce

- NPÚ, [areál hradu Trosky](https://hrad-trosky.cz/cs/o-hradu/areal-hradu) a [historie a popis](https://www.hrad-trosky.cz/cs/o-hradu). Půdorys, vztah nádvoří, obě větve výstupu, rozlišení vyhlídky a Panny.
- NPÚ, [exteriér hradu](https://www.hrad-trosky.cz/cs/fotogalerie/4962-exterier-hradu) a [nový ochoz na Babě](https://www.hrad-trosky.cz/cs/fotogalerie/119720-novy-ochoz-na-babe-2024). Hmoty věží, výhled na protější skálu, interpretace schodiště a zábradlí.
- [Prachovské skály, galerie iTRAS](https://itras.cz/prachovske-skaly/galerie/). Odstupňované stěny, pukliny, úzké pěšiny a porost vrcholů.

Fotografie a plán sloužily jako předloha. V herních souborech ani v balíčku snímků nejsou převzaté fotografie z těchto webů. Modely věží, skal, schodišť, přístřešku, stuh, variant stromů, shadery, komponenty rozhraní a vektorové ikony vznikly v projektu. Zvuky používají dosavadní herní nástroje a nahrávky.

### Původní obsah

Původní zdroje a jejich podmínky uvádějí [ELOHIM-ZDROJE.md](ELOHIM-ZDROJE.md), [zdroje.md](zdroje.md), [V11-domy.md](V11-domy.md) a FONT.txt. Platí mimo jiné uvedení přispěvatelů OpenStreetMap a zdrojů ČÚZK podle datových sad. Distribuce Godotu má přiložené GODOT-LICENSE.txt a GODOT-COPYRIGHT.txt. Licence nové textury se nevztahuje na hudbu, literární předlohu, portréty nebo scénář.

### Ozvěny krajiny VIII

Nová geometrie, barvení povrchů, optický dvojník ve studánce, stopy, hudební odpověď loutny a zvuk kapky vznikají za běhu v Godotu. Hra znovu využívá původní materiály a mapová data včetně Mossy Sandstone uvedeného výše. Do VIII nepřibyla žádná další převzatá textura, fotografie, model ani nahrávka. Nových 13 replik jsou původní texty hry. Dabingové listy neslouží jako zdroj citací knihy.

Výtvarné reference pro proporce a členění jsou [fotogalerie hradu Trosky](https://www.hrad-trosky.cz/cs/fotogalerie), [Prachovské skály](https://itras.cz/prachovske-skaly/galerie/) a [Hruboskalsko](https://itras.cz/hruboskalsko/galerie/). Fotografie nejsou součástí distribuce. Detaily hradu a nové odbočky jsou výtvarnou interpretací.

### VIII 8.0.2 · Martinův buben

Soubory `game/byti/drum_center.wav` a `drum_edge.wav` jsou původní syntézou rezonancí blány, nárazu paličky a šumu. Reprodukuje je `python tools/qa_viii/drum.py` se standardní knihovnou Pythonu. Neobsahují externí vzorky ani hlas. Importuj jako 24 kHz mono PCM 16 bitů bez komprese. Rytmus skládá `game/byti/pulse.gd`.

### VIII 8.1.0 · Jabloňové lány

- © OpenStreetMap contributors, [ODbL 1.0](https://www.openstreetmap.org/copyright). Lokální výřez `data/raw/area.osm` poskytuje sady, administrativní linie, toky, mosty a komunikace. Odvozená prostorová data OSM a jejich vektorové výstupy se řídí ODbL. [Popis odvození a návod](qa/lany/README.md).
- ČÚZK, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Původní výškové podklady a půdorysy z projektu slouží k usazení stromů, vizualizaci reliéfu a ochraně budov. Podrobnosti viz [zdroje](zdroje.md). Koryto je lokálně upravené pro hru. Kaskáda, kameny přeletu a jednotlivé jabloně představují autorskou interpretaci.
- Geometrie, shadery a pět nových efektů vznikly v projektu. `tools/brook_audio.py` vytváří proud, dopad vody, listí, dřevo a šplouchnutí syntézou. Žádné nové hlasy ani vzorky třetích stran. Výtvarná vrstva znovu používá původní `wild/lichen.png` a procedurální geometrické funkce V5. Písmo kontrolní mapy je DejaVu Sans a Serif, v mapě jsou pouze rastrové otisky.

## Patrik IX 9.4–9.6

Nové vykreslení dlažby, peří a stínu pod postavou vzniklo přímo v projektu. Pískovec používá původní podklady Poly Haven uvedené výše. Další úpravy mění stávající materiály a mix dříve zařazených zvuků. Tyto etapy nepřidávají převzaté modely, textury ani nahrávky. Snímky v docs/qa/ix6 jsou výstupem hry se stejnými zdroji geografických dat jako ve verzi 9.3.0.
