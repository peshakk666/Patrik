# Patrik, cesta za Elohim VIII
## Ozvěny krajiny

U studánky se na chvíli zastav. Kohout na hladině ještě udělá krok. Kousek odsud čeká strom, který potřebuje vodu. Co bys uviděl v trávě, kdybys na chvíli přestal pozorovat vlastní odraz?

### Jak začít

Rozbal celý balíček pro Windows x64, ponech vedle sebe Patrik.exe a Patrik.pck a spusť Patrik.exe. Na stávající cestě můžeš pokračovat. Před přechodem si zkopíruj složku `%APPDATA%\Godot\app_userdata\Patrik, cesta za Elohim` a starou instalaci ponech zvlášť. Zdrojový projekt používá Godot 4.7.2 Standard a GL Compatibility.

### Co zkusit na cestě

**V Sýkořicích** vyhledej Jabloň dvou ocasů. U stromu potvrď otazník v rozhovoru. Ve Studánce liščích stop asi dvacet metrů na jih naber kapku. Když jsi tam byl dřív nebo kapka chybí, vrať se k hladině. Obyčejná voda z jiného místa ti zůstane. Vrať se k jabloni. Odhrň listí pomocí X nebo prohlídky v dialogu. Rozhodnutí lze odložit. Při další návštěvě si prohlédni větev nad zemí nebo břeh napajedla. U ohně můžeš s Janem mluvit o vodě v sadu.

**Ve skalách** projdi Katedrálou ozvěn a vyřeš hádanku v Jeskyni posledního tónu. Skleněné kapky tě dovedou ke správné jeskyni. Pro pokračování vyber u Martina v kruhu pozdrav. V blízkosti více cílů pomůže N nebo Shift + E. Přijmeš-li pozvání, zamiř k Loutně severního větru pod Troskami. Zakokrhej, přečti si dvě opakování taktu a vyber odpověď. Přesné načasování ani zapnutý zvuk nejsou podmínkou. Můžeš odejít i po prvním pokusu. Jakmile se vzdálíš, Martin se vrátí do kruhu. Zastav se u loutny ještě někdy po výpravě.

**Na stezce** odboč ke Zpívající studně, Duté jedli, Tůni stříbrných očí, Ohni na rozcestí, Hvězdě pastýřů a Kruhu před bouří. Na čtyřech zastávkách můžeš potkat Binah, Chesed, Necacha a Hoda. Setkání můžeš prožít před hlavní akcí místa i po ní. Každá z 52 zastávek má vlastní popis a reakci. U Rady mlčenlivých prozkoumej západku. I zavřený vstup se počítá. Otevření vyžaduje původní postup příběhem.

### Mapa a ovládání

| Klávesa ve výchozím nastavení | Akce |
|---|---|
| E, N, Shift + E | Potvrdit, vybrat další cíl, zobrazit všechny blízké možnosti |
| M | Atlas s vrstvami Úkoly, Průzkum, Obřady a Cestovní kameny |
| J, Tab, K, I | Úkoly, celý deník, schopnosti, inventář |
| T | Přepnout navigaci, samotný kompas nebo ticho |
| F, X, C | Zakokrhat, hrabat, naslouchat |
| V, mezerník | Přivolat lišky či sesednout, na spřežení brzdit |
| H, F5, Esc | Nastavit klávesy, uložit, vrátit se |

Na mapě můžeš kliknout na symbol nebo vybírat ze seznamu. U bodů těsně vedle sebe prohlédni i další možnosti v detailu. Náhled zachová sledovanou trasu. Pro změnu použij **Sledovat** nebo **Přestat sledovat**. Modrý kroužek označuje sledovaný cíl. Vrstvy obnovíš tlačítkem **Celá krajina a všechny vrstvy**. Místa s vlastní akcí rozlišují objevení, návštěvu a dokončení. Skryté zastávky a odbočky přibývají až po objevení. Vlastní klávesy a předvolbu VI popisuje [ovládání](OVLADANI.md).

### Co se proměnilo v krajině

Na Troskách přibyly kamenné detaily bran, dlažba, trámoví, členění čediče a dozvuk kroků u průchodu. Dvě vyhlídky využívají rozšířený vzdálený reliéf. Pískovec ve skalním městě má odlišné pukliny, podříznuté vrstvy a zvětralé vrcholy. Odbočky Na mechovém prahu a Okno do borovic mají vlastní zápis. V lese se podle vlhkosti a sklonu střídá podrost a suť. Na vyšší nastavení vegetace přibývá listí. V cestičkách se mění kresba půdy a na břehu odlesky. Část prostoru u zastávek zůstává volná pro interakci.

### Přenos postupu a editace

- Obálka uložené cesty zůstává ve verzi 1. Pouze oddíl `rpg` přechází na verzi 2. Původní hotová fáze 2 úkolu `spring` odpovídá nové fázi 3 s výsledkem kořenů. Staré vydání jinou větev nemělo. Odměna se při převodu nevydává.
- U rozehrané fáze 1 je podmínkou převodu na fázi 2 obyčejná voda a záznam o splnění akce ve studánce 2. Původ vody u starých her nelze určit přesněji. Ostatním zůstane možnost kapku nabrat. Chybějící kapku ve fázi 2 lze obnovit. Stav rozhraní se neodvozuje z množství obyčejné vody.
- `wild/index.gd` a `wild/stories.json` sdílejí pořadí míst. Staré záznamy `found` doplní návštěvu a objevení. Vylosované setkání v `events` a skutečně prožité setkání v `meetings` jsou oddělené. Nová návštěva neudělí stejnou odměnu znovu.
- Definice výprav jsou v `game/rpg/content.json`, interakce v `game/rpg/echoes.gd`. Martin má jediný model. Při aktivní výpravě se používá u loutny do vzdálenosti 64 m od místa. Stav `cadence` pochází z původní hádanky.
- Nových 13 replik je v `scenar/ozveny.json`. Pro úpravu zachovej klíče, spusť `python tools/byti.py`, prověř katalog `game/rpg/lines.json` a listy v `Dabing-VIII`. Používej názvy nahrávek podle ID v CSV. Dokud hlas chybí, hra použije titulky. Původní listy hlavního příběhu zůstávají v Dabing-V.

[Zkoušky, opravy a omezení](TEST-REPORT.md) · [Výpravy](QUESTY.md) · [Skály](LABYRINT.md) · [Zdroje](ASSETS-LICENSES.md)
