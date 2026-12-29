# Patrik, cesta za Elohim VII
## Labyrint vědomí

[Spuštění](../START.md) · [Ovládání](OVLADANI.md) · [Úkoly](QUESTY.md) · [Trasy, výšky a předlohy](LABYRINT.md) · [Ověření](TEST-REPORT.md) · [Licence](ASSETS-LICENSES.md)

Při cestě od druhé brány se před Patrikem otevře nádvoří s ohněm. Z ochozu Baby uvidí Pannu a z nižší vyhlídky pod Pannou se může ohlédnout na schody, po kterých před chvílí šel. Za severní zdí začíná jiný způsob orientace. Martin tu nechal stuhy. V jedné části lesa na sebe kameny odpovídají a poslední tón si musí Patrik vybavit až v jeskyni.

### Co přibylo

- Centrální menu na Tab pozastavuje běžnou simulaci. Sdílí písmo, vlastní vektorové ikony, panely a navigaci. Ze sedmi záložek jsou čtyři dostupné napřímo přes J, M, I a K. Z mapy cíle lze přejít zpět do stejného detailu. Menší okno přepíná seznam a detail. Větší zobrazuje kategorie, seznam i detail vedle sebe.
- Deník rozlišuje aktivní výpravy, návrat pro odměnu a historii. Nepřijaté kapitoly zůstávají u postav. Poznání zahrnuje záznamy z výprav ve skalách. Patrikova cesta zpřístupňuje popis tělesných akcí, plamenů i per a jejich aktuální klávesy. Rozšíření nevyžaduje novou kampaň.
- Kompas vpravo nahoře mění rozsah pomocí T. Záznamy pro mapu a sledovaný cíl používají skutečný stav. Oslovení a použití sjednocuje E. Mezi cíli přepíná N. V nastavení jsou dvě klávesy na akci, dvě rozložení, citlivost, obrácení myši, přepínání nebo podržení běhu a Duchovního zraku.
- Obě věže mají samostatná čedičová jádra, rozdílné půdorysy, ostění a rozpadlé koruny. Přibylo první nádvoří, zbytky zdiva, nosné prvky, schodiště, ochozy, výhledy a světla okolo ohně podle počtu plamenů. Zvuk reaguje na výšku a průchody. Kamera otevírá průhled zdivem v okolí Patrika a ohně.
- V labyrintu je devět míst, návazné pěší trasy, tři směry vstupu a zkratka. Krystaly využívají sluchovou, světelnou i textovou nápovědu. Původní Martinův kruh zůstává dosažitelný i bez vyřešení nové hádanky.
- Nový pískovec má vrstevnatou geometrii, triplanární barvu, mapy detailů a mech. Nově využívá stejný materiál i původní část svatyně. Výhledy doplňuje terén z výškového modelu a zjednodušené vzdálené lesy. Obloha pod horizontem zakrývá dřívější pruhy v pozadí.
- Lesní sady rozlišují dub, smrk, borovici, břízu, buk, souš, prastarý dub, javor, lípu, modřín, vrbu, olši, jabloň a hrušeň. Pro 14 typů jsou dvě varianty. Výběr využívá terén, podkladovou masku a blízkost labyrintu. Kmeny mají jednoduché kolize. Koruny, podrost, stupně a stuhy se kreslí dávkově. Vzdálené stromy používají levnější siluetu.
- Volby pro krajinu, mlhu, stíny a detaily jsou dostupné v Nastavení. Pro slabší počítač nejprve sniž dohlednost, stíny a rozlišení. Omezení pohybu efektů je také v Poznání. Nejnižší předvolba používá kolem hráče prstenec jednoho sektoru, další dvě, tři a čtyři.

### Návaznost a obnova

Kontrolní bod před prací je značkou v6.0.0, revize 3bc52bd. Projekt stále začíná v echo/elohim.tscn a používá GL Compatibility. Windows i editor používají stejné jméno aplikace. Cesty a pozice kampaně byti2 zůstávají čitelné. Mapování kláves se ukládá do user://ovladani-vii.json a další nastavení do user://ether.json. Při návratu ke staršímu vydání použij kopii profilu z doby před aktualizací.

Při načtení uloženého bodu překrytého novou zdí nebo skálou zkouší hra u hradu a labyrintu blízké volné místo na srovnatelné výšce. Poloměr hledání je nejvýše 12,8 m. Přesun se ohlásí. Pokud bezpečný bod nenajde, nepřesouvá hráče přes půl mapy. Při potížích načti Předchozí cestu nebo Vzpomínku u ohně.

### Kde se pracuje

- game/labyrinth obsahuje menu, přehled úkolů, ovládání, ikony, hrad, labyrint a materiály. Hlavní napojení je v game/echo/main.gd, interface.gd, ruins.gd, atlas.gd a landscape.gd. Woods a shadery zajišťují vegetaci, pozadí a půdu.
- game/byti/controller.gd a bag.gd propojují nabídku a inventář se scénářem. game/pilgrimage/tracker.gd kreslí navigaci. Přizpůsobené vstupy používají také game/world.gd, game/rpg/cave.gd, game/veil a game/wild.
- game/echo/tests přidává codex, labyrinth, cycles_vii a bench_vii. Skript tools/test_vii.sh znovu využívá izolaci VI. Původní zdroje, role, scénář, adresní data, hudba, editory a ID zůstávají v projektu. Předchozí příručky platí pro svá vydání.
