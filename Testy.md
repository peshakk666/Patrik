# Patrik VIII · Ozvěny krajiny · vydání 8.0.2

| Ověřená část | Hodnota |
|---|---|
| Kód hry a data při sestavení | [`f55e0a9bf359f1fb85e5d712fba8ff8a639c2b5f`](https://github.com/peshakk666/Patrik/commit/f55e0a9bf359f1fb85e5d712fba8ff8a639c2b5f) |
| Godot | 4.7.2 Standard, Compatibility, Windows Desktop x86-64 |
| Patrik.pck · SHA-256 | `d8247bd9c7509cdd0ec39a177d6e9aa739863b436619431d722a1189d5ec4b95` |
| Patrik.exe · SHA-256 | `180cfa09e8087425effe204a78bace28d9485b3e7abcda4fc2c97f9dc783b578` |

Po sestavení se mění dokumentace a pomocný test mimo adresář hry. PCK byl spuštěn v Godotu pod Linuxem. Grafické kontroly proběhly přes Mesa llvmpipe s výstupem 1280 × 720 a zvukovým ovladačem Dummy. Všechny pozice byly syntetické v oddělených profilech.

## Výsledky nad vydávaným PCK

- Úplná sada `VI_PACK="$PWD/build/Patrik.pck" bash tools/test_viii.sh` dokončila 21 scén s návratovým kódem 0. [Výpis kontrol a jednotlivých přístupů](https://github.com/peshakk666/Patrik/blob/6caf30030e9ffe1b1710d432808b663d9b23f6ae/docs/qa/8.0.2/vysledky.txt).
- Graf pokryl 900 průchodů v 90 scénách bez vynechané hrany. Hlavní varianta prošla 350 kontrolami. Samostatně proběhly `BRANCH=1` s 348 a `BRANCH=2` s 342 kontrolami. Pouť peří prošla 101 kontrolami.
- `returns` zahrnuje 127 kontrol. Před rozhodnutím o vodě i po něm proběhlo setkání u kruhu, obě větve výpravy a ověření jednorázových odměn po načtení. Test posílá E, N a Enter do hry a vybírá odpovědi v zobrazené nabídce. Ověřuje i dvě pořadí jabloně a loutny. K přípravě situací a postupu doprovodu test přemisťuje postavu. Skutečnou chůzi ověřuje jiná sada.
- `approaches` začíná na blízkém vzorku cesty podle terénní masky. Prvních šest zastávek má ID 19, 24, 27, 29, 30 a 32. Od všech 52 nástupních bodů Patrik došel do interakčního dosahu a vrátil se. U 32 prošel obě odbočky. Po návratu vždy přivolal lišky, krátce se rozjel, zabrzdil a sesedl. Jde o oddělené úseky, mezi nimi se nastavuje nový začátek. Naměřeno `ACCESS 52 sites, 52 rides, 2905.91933087585 m, 0 errors`.
- Souvislá hlavní stezka měří 6 551,99 m bez blokace. Labyrint a schody pokryly 3 145,41 m, pěší test dalších 37 příběhových objektů 722,43 m. Cestovní kameny prošly 85 kontrolami. Dvanáct změn předvoleb a návratů skončilo pokaždé se 4 240 uzly ve stromu. Zkouška nevylučuje veškeré úniky paměti.
- Přenos přes `tools/qa_viii/migrate.sh` dokončil 7 kontrol při zápisu ve VII a 40 při načtení v 8.0.2. U ohně, na schodech, ve skalách, v obci a v jeskyni byla odchylka polohy XZ 0 m.
- `playability` ověřuje ovládání a zálohu pozic včetně přerušeného zápisu. Grafická zkouška `keyboard.gd` prošla 8 kontrolami od hlavního menu přes přijetí cíle až po návrat z pauzy. `lookouts.gd` zvládl 10 kontrol včetně nového plánu chodby, výhledů, nabídky Necacha a sadu. Po vizuální kontrole jsme přesunuli pahýly mimo cestu a upravili přechod na vzdálený reliéf. Finální snímky jsme znovu prohlédli.
- Zvukový test má 37 kontrol. Místo hlasu používá krátký signál ve zkušebním profilu. Ověřuje import, přerušení, chybějící nahrávku, ztišení hudby a tichý režim efektů. Oba šestidobé úseky mají shodné špičky a prázdnou šestou dobu. Ukázka `Buben.wav` odpovídá datům samotného finálního PCK. Má délku 10,04 s a špičku −4,2 dBFS. Vydání nepřidává nahrané hlasy.
- Samostatně prošly integrace obyvatel a editor obyvatel s 5 kontrolami v běžném režimu a 65 kontrolami s přepínačem `--npc-editor`.
- V projektu prošlo 61 testů Pythonu a tři testy Node.js ve složce `scenar/pet`. Tyto testy běží nad zdroji.

## Výkon a meze ověření

[Časy přechodů, zkouška světel, počasí a výhledů](https://github.com/peshakk666/Patrik/blob/6caf30030e9ffe1b1710d432808b663d9b23f6ae/docs/qa/8.0.2/vykon.md) rozlišují průběžné grafické měření a samostatné porovnání 8.0.1 s finálním exportem. V testu přes hranici sektoru klesl medián nejsilnějšího záseku přípravy krajiny z 92,7 na 31,9 ms. Na stejném místě může stále nastat znatelné škubnutí.

Provedený export nedokládá nativní spuštění EXE ve Windows 10 nebo 11. Chybí poslech na skutečném zařízení, měření na samostatné GPU v 1080p a dvě pozorování prvních patnácti minut s lidmi bez nápovědy. [Samostatný kontrolní list](https://github.com/peshakk666/Patrik/blob/6caf30030e9ffe1b1710d432808b663d9b23f6ae/docs/qa/8.0.2/pc.md).

Starší pozice nemají záznam o oddělené odměně. Pokud už měly místo dokončené, migrace jej označí za vybrané. Tím zabrání opakovanému získání i po spotřebování předmětu. Dříve propadlou odměnu neumí zpětně určit.

---

# Patrik VIII · Ozvěny krajiny · oprava 8.0.1

Výchozí revize byla `2931493`. Zkoušky proběhly v Godotu 4.7.2 Standard na Linuxu, vždy s oddělenými testovacími profily. Pro grafickou kontrolu jsem použil scénu `echo/elohim.tscn`, režim Compatibility a softwarový ovladač Mesa llvmpipe při rozlišení 1280 × 720. Klávesy a kliknutí dostávala přímo hra přes události Godotu.

## Co se hráči mění

| Situace | Zjištění a oprava |
|---|---|
| Jan nabízí první plamen | Po stisku E šlo přijmout první možnost skrytou pod okrajem dlouhé promluvy. E teď posune čtení s přesahem několika řádků. Teprve viditelnou odpověď lze potvrdit. |
| Odpovědi a cestovní kameny | Nahoru ve chvíli, kdy ještě nic nebylo vybráno, přeskočilo poslední odpověď. U kamene se klávesnice přesunula na lištu záložek. W/S a šipky teď vybírají mezi možnostmi. |
| Naslouchání a pohyb | Při uvolnění C se stisknutým Ctrl mohl zůstat Patrik zpomalený. Uvolnění držených akcí se zpracuje před filtrováním zkratek. Platí také pro přelet a držený duchovní zrak. |
| Pauza a přehled ovládání | Pod otevřenou nabídkou běžel čas okolního světa. Esc a H v běžné hře zastaví simulaci. Rozhraní, přehrávač hudby a návrat do hry zůstávají aktivní. |
| Deník a mapa | Po náhledu úkolu, přechodu do inventáře a novém otevření atlasu vracel Esc hráče k dávno zavřenému detailu. Návrat se teď váže pouze na právě otevřený náhled. Nová hra už neoznačí počáteční cíl současně za sledovaný a zastavený. |
| Platónův kurník | Místní souřadnice jeskyně se zakreslovaly k Troskám. Povrchová mapa ukazuje vchod, podzemní kompas používá cíl v jeskyni. Nabídka automatické chůze venkovní cestou v podzemí zmizela. |
| Editor obyvatel | F8 v jeskyni vyvolalo chybu Godotu při opakovaném odpojení venkovní scény. Editor se v podzemí neotevře a hra vysvětlí proč. V obci je třeba nejprve sesednout ze spřežení. |
| Obnova kamery | Záznam ukládá přiblížení v jeskyni a samostatný pohled v obci. Stará uložení mohou tyto údaje vynechat. |
| Návrat do nabídky | Tlačítko v pauze nyní před návratem uloží postup. Při chybě zápisu nabídne návrat do hry nebo výslovný odchod bez uložení. Po spuštění má při existujícím postupu přednost Pokračovat. |
| Načasování ukládání | Nová hra, načtení a úspěšné uložení zahájí celý interval automatického ukládání. Při dvou uloženích v téže sekundě určuje pořadí přesnější čas. |

## Zálohy a ochrana postupu

V nabídce Načíst hru jsou čtyři položky. Obě hlavní pozice mají vlastní předchozí verzi. Pokračovat porovná čitelné hlavní pozice a při chybě konkrétního souboru zkusí jeho zálohu. Hra rozlišuje prázdné a nečitelné pozice.

Nový zápis se před výměnou kontroluje po bajtech. Po načtení zálohy dané pozice lze nahradit soubor s porušenou syntaxí JSON. Původní bajty zůstanou v souboru s příponou `.invalid-…` a dobrá záloha se zachová. Čitelný JSON s nepodporovaným formátem se automaticky nepřepisuje. V takovém případě nejprve zkopíruj celou složku uložených her a otevři soubor v odpovídající verzi hry. Pro případ poškození disku dál doporučuji samostatnou kopii složky uložených her.

## Provedené zkoušky

- Výchozí test hratelnosti zaznamenal 22 neúspěšných kontrol. Počet kontrol zahrnuje i různé následky stejné chyby. Po opravách a rozšíření testu prošlo všech 52 kontrol. Samostatná zkouška Jana prošla 12 kontrolami.
- Během úprav prošla úplná sada `bash tools/test_viii.sh` s 19 scénami. Graf pokryl 900 průchodů v 90 scénách, bez vynechané hrany. Hlavní větve 0, 1 a 2 prošly 350, 348 a 342 kontrolami. Zkoušky příběhu používají také řízené přesuny na místa děje.
- Samostatný průchod `passage` ušel souvisle 6 551,99 m bez zablokování. Lokální `footpaths` prověřil 37 objektů na úsecích celkem 722,43 m. Labyrint prošel 3 145,41 m. Zkoušky zahrnuly všech 14 kamenů, 52 míst v krajině, spřežení, 12 cyklů změn oblastí a 36 otevření rozhraní.
- Po poslední úpravě čtení dialogů byly opakovány dotčené zkoušky. Samostatný test `ripples` prošel 50 kontrolami.
- Python prošel 61 testy. Skripty `test.mjs`, `integration.test.mjs` a `web.test.mjs` ve složce `scenar/pet` skončily úspěšně.
- V exportovaném PCK jsem při grafické zkoušce založil novou hru, vybral poslední odpověď a vrátil se na první. Přes nabídku plamenů jsem dočetl Janův text, přijal výpravu a otevřel deník. Následoval výběr kamene myší na mapě, ovládání jeho nabídky klávesnicí, zrušení, pauza, uložení, přehled pozic a návrat do hry. Všech osm kontrol prošlo. Zkontroloval jsem snímky z reálného vykreslení.
- Mezi vydaným PCK verze VII a opraveným PCK proběhla příprava se sedmi kontrolami a obnova se 40 kontrolami. Oheň, schody, skály, obec i jeskyně vykázaly po obnově nulovou odchylku polohy. Zkouška zahrnovala stav úkolů, navigaci, pět plamenů a opakovaný zápis.
- Na konečném PCK znovu prošly sady `playability` (52 kontrol), `ripples` (50), `codex` (72), `cartography` (tři přiblížení) a `export_check` (otevření editoru, 88 definic NPC, návrat do hry). Grafická zkouška zachytila celkem deset snímků. Kontrolní součet SHA-256 herního balíčku je `f6f0f634217172ccb00d0e09a6a4684ed7f518c1f6f0f91377c63f83d1007a52`.

## Jak zopakovat kontrolu

V kořeni projektu na Linuxu spusť následující příkazy. Testy vytvářejí vlastní profily. Test hratelnosti v nich úmyslně poškozuje testovací soubory. Nikdy mu nepředávej svůj herní profil.

```bash
bash tools/test_viii.sh
BRANCH=1 bash tools/test_viii.sh byti
BRANCH=2 bash tools/test_viii.sh byti
python -m unittest discover -s tests
(cd scenar/pet && node test.mjs && node integration.test.mjs && node web.test.mjs)
```

Pro rychlou kontrolu po změně nabídek použij `bash tools/test_viii.sh playability`. Při ověřování exportu nastav `VI_PACK` na absolutní cestu k Patrik.pck. Pro grafickou zkoušku s funkčním displejem a snímky použij prázdný profil.

```bash
profile=$(mktemp -d)
VI_ISOLATED=yes XDG_DATA_HOME="$profile/data" XDG_CONFIG_HOME="$profile/config" DEST="$profile" \
  godot --path game --resolution 1280x720 --audio-driver Dummy --script "$PWD/tools/qa_viii/keyboard.gd"
```

## Hranice ověření

Windows export je 64bitový. Na Linuxu jsem spustil jeho herní balíček v Godotu. Nativní běh Patrik.exe, zachytávání F8 systémem Windows, zásahy antiviru a chování při fyzickém selhání disku zůstávají neověřené. Při vykreslování ovladač nepodporoval změnu vertikální synchronizace. Zkouška použila zvukový ovladač Dummy, takže nehodnotí poslechem výsledný mix. Testovací počítač neumožňuje odhadovat výkon na hráčské grafické kartě. Průchody negarantují bezchybnost každého zákoutí ani každého vlastního obsahu z editoru.

---

# Ověření verze VIII • Ozvěny krajiny

Výchozí stav byl čistý `main` na revizi `578ef0e` s označením v7.0.0. Práce probíhala ve větvi `ozveny-viii`. Výchozí export VII i upravený projekt prošly 16 původními sadami. Zkoušky používaly dočasné profily a syntetické cesty. Níže zůstává samostatný protokol VII.

### Nalezené chyby a opakované zkoušky

| Příznak | Příčina | Zásah a kontrola |
|---|---|---|
| Po 52 návštěvách bylo zapsáno jen 51 dokončených akcí. | Speciální obsluha vchodu do kurníku obcházela zápis v krajině. | Obsluha skutečné západky zapisuje bod 28 v dosahu. Otevření pořád vyžaduje příběhovou podmínku. glades dosáhl 52/52, ripples ověřil zamčenou bránu, byti průchod a doprovod. |
| Setkání mohlo nahradit hlavní akci místa nebo se po návratu změnit. | Prostor a událost sdílely stav dokončení, los se držel v načteném sektoru. | Objevení, návštěva, dokončení, los a setkání mají vlastní záznamy. ripples opakuje stejné setkání a glades provádí i hlavní interakci. |
| Žízeň kořenů šla dokončit s vodou odjinud. Předčasné prozkoumání studánky komplikovalo pozdější odběr. | Kontrola obecné zásoby nerozlišovala původ a jednorázovou odměnu lokality. | Vlastní kapka ze zastávky 2, opakovatelný odběr při ztrátě a jednorázový výsledek. ripples prověřil obě volby, nesprávnou vodu, obnovu a návrat za Janem. |
| Při obnovení pozice u stromu se vracel úvodní pokyn. | Pouhá existence vybrané značky byla vyhodnocena jako probuzení. | Výslovný stav úvodu místo výběru bodu. Ověřeno přes ripples a fox. |
| Prohlížení Atlasu měnilo trasu a přepnutí jiné vrstvy mazalo otevřený detail. | Kliknutí rovnou vybíralo cíl, invalidace detailu byla společná pro všechny filtry. | Samostatná volba sledování a kontrola viditelnosti vybrané položky. cartography, ripples, codex. Původní očekávání automatického sledování v testu nahradily kontroly náhledu, zapnutí a vypnutí. |
| N střídalo pouze první dvojici akcí, starý detail u ohně uváděl pevnou klávesu. | Výběr se opakovaně posouval na začátek seznamu a část textu obcházela vazby. | Rotace seznamu od výběru a popisek z aktuální vazby. Kontrola přes vstupní události v jan.gd a codex. |
| Při sledování venkovního cíle v podzemí neseděl směr. | Souřadnice různých prostorů se používaly současně. | Při výpravě ven vede podzemní úsek k východu. Původní cíle v kurníku mají přednost. Kontrola přechodů v byti a footpaths, samostatný vizuální průchod se všemi souběhy zbývá. |
| Sesednutí mohlo přehlédnout překážku. | Dotaz na bezpečný bod používal jen jednu vrstvu kolizí. | Maska zahrnuje i skály. fox ověřil jízdu, brzdění, návrat v sedle a sesednutí v obci i lese. |
| Světla loutny při dialogu nereagovala na úder. | Kód efektu se zastavoval mimo volný pohyb. | Lampy čtou takt i během dialogu. ripples zkontroloval zesílení na druhé době i klid na šesté. |
| Zlaté jablko zakrývala koruna. Z dálky se odlišovaly okraje terénu. | Plod byl uvnitř koruny, panorama bylo hrubší než bližší terén. | Delší větev, nižší plod a podrobnější reliéf v jádru panoramatu. Snímky jabloně, obou ochozů a dvě zvláštní vzdálené kamery. U vzdálených kontrolních kamer je stále patrný rozdíl zbarvení. |
| Test katalogu odmítl nové texty, první souhrnný běh nedokončil poslední dvě sady. | Kontrola počítala s jediným zdrojem textu. Během prvního běhu se upravil právě čtený obalový skript. | Test vyžaduje přesnou shodu s novou předlohou i výstupem a nadále kontroluje původní ID. 61 testů Pythonu prošlo. Běhy Godotu se zopakovaly s výslovnými seznamy sad. |

### Rozsah a výsledky

- Dva běhy nad exportem VIII před poslední grafickou opravou pokryly všech 18 scén. Druhý export obsahuje ještě synchronizaci světel loutny, dynamickou klávesu v detailu a omezení výpočtů vodní hladiny na vodní plochy. Nad vydávaným PCK byly zopakovány ripples, glades, cartography, mix a export_check. Audit načetl obě výškové sady, půdorysy, hlavní scénu, písmo, atlas, materiály, čtyři shadery, scénář, katalog, hudbu a zvukové prostředky. V souboru je uvedena verze 8.0.0.
- graph prozkoumal 900 cest v 90 scénách, bez vynechané hrany. byti ve výchozí větvi kontroluje 350 podmínek. Varianty BRANCH=1 a BRANCH=2 ze zdrojového projektu ověřily 348 a 342 podmínek. Graf ověřuje dostupnost větvení, nezastupuje všechny kombinace voleb v 3D světě. patrik provedl 101 kontrol, veil 105, ways 85 se 14 kameny, smoke 16, mix 19.
- ripples ve vydávaném balíčku provedl 50 kontrol včetně nechtěného opakování E, nepřijetí, obnovy stavu a neslyšitelného taktu. U loutny se ověřil přesun jediné postavy, návrat do kruhu, odchod, chybná volba, opakování a jedna odměna. glades zaznamenal 52 dokončených akcí, nejvýše tři aktivní zastávky najednou a šest obyčejných vod. K místům se tento test přesouvá přímo. Počet náhodných setkání se mezi novými hrami liší.
- passage prošel souvisle 6 551,99 m bez blokace. footpaths ověřil 37 objektů na místních úsecích celkem 722,43 m během 9 631 kroků. labyrinth prošel 3 145,41 m ve 30 020 krocích, včetně vyhlídek a obou odboček. Na těchto úsecích se používá pohyb postavy s kolizemi. Nejde o ruční procházku přes všech 52 zastávek.
- codex provedl 72 kontrol včetně klávesnice, historie, pozastavení, návratu z mapy a 36 otevření rozhraní. Počet uzlů v cyklech 12, 24 a 36 byl 4 137. Logické velikosti oken byly 1280 × 720, 1366 × 768, 1600 × 900, 1920 × 1080 a 2560 × 1440. Graficky byl Atlas zkoušen i v 1280 × 720 při měřítkách 0,081, 2 a 6,2. Vykreslilo se 6, 9 a 11 nekolidujících popisků. Headless režim nereprodukuje přepočet vykreslení, proto tato čísla pocházejí z grafického běhu.
- cycles_vii provedl 12 změn počasí, předvoleb, cestování mezi oblastmi, použití zraku a obnovy. Po návratu vždy 4 240 uzlů. Statická paměť Godotu v cyklech 4 a 12 dosáhla 966,5 a 967,3 MB, počet nepřipojených uzlů v těchto dvou vzorcích 33 020. Počty kolísaly podle načteného obsahu. Jde o krátkou sérii, sama nevylučuje dlouhodobý únik.
- Přenos mezi skutečnými balíčky VII a VIII v odděleném profilu prošel sedmi kontrolami při přípravě a 40 při načtení a opětovném uložení. Oheň, západní schody, skály, obec a podzemí měly nulovou odchylku v rovině XZ. Kontrola zahrnovala 5 plamenů, vypnutou navigaci, zásoby, chybějící, rozehranou i dokončenou Žízeň kořenů.
- Python 61 testů bez chyb. test.mjs, integration.test.mjs a web.test.mjs skončily s kódem 0. Starší kontroly smoke_npc, smoke_editor, smoke_houses a dodatečné zkoušky editoru a dat skončily bez chyby. export_check otevřel editor s 88 definicemi, vrátil hru z obce do menu a načetl herní oblast.
- Na vydávaném PCK test jan.gd provedl 12 kontrol. Přes události kláves ověřil střídání blízkých cílů, první rozhovor, odložení nabídky, přijetí přes E, deník, náhled v Atlasu, návrat, sledování a nové načtení. Test přesunul fokus na příslušnou odpověď před potvrzením. Prohlížeč porovnání byl ověřen v Chromiu přes místní server. Zkontrolováno přepínání sad, dekódování všech 57 snímků, posuvník a šířka na telefonu. Přímé otevření místního HTML zabránilo nastavení testovacího prohlížeče.

### Srovnání výkonu VII → VIII

Linux Debian 13, AMD EPYC 9V74, limit 2 CPU a 8 GB RAM, virtuální displej, Godot 4.7.2 Standard, GL Compatibility a OpenGL 4.5 na Mesa llvmpipe 25.0.7, LLVM 19.1.7. Grafiku počítal procesor. Obě verze běžely postupně na stejném logickém CPU bez souběžných herních testů. Rozlišení 960 × 540, nízká předvolba, zvuk Dummy. Po třech snímcích pro ustálení následuje 24 intervalů mezi dokončenými snímky v každém místě. P95 je 23. hodnota po vzestupném seřazení. Paměť uvádí Godot přes get_static_memory_usage v desetinných MB. Čas přechodu pokrývá synchronní přemístění a aktualizaci sektoru, bez následného vykreslení.

| Místo | Průměr ms | P95 ms | Maximum ms | Paměť MB | Přechod ms | FPS |
|---|---:|---:|---:|---:|---:|---:|
| Oheň | 419,4 → 484,2 | 527,9 → 590,8 | 551,3 → 612,8 | 289,8 → 294,4 | 1 → 0 | 2,38 → 2,07 |
| Les | 488,0 → 501,7 | 544,6 → 603,8 | 565,1 → 640,4 | 297,0 → 301,7 | 320 → 435 | 2,05 → 1,99 |
| Martinův kruh | 430,8 → 419,5 | 521,4 → 503,1 | 542,3 → 567,1 | 298,8 → 303,3 | 122 → 102 | 2,32 → 2,38 |
| Krajina | 503,3 → 294,9 | 1 349,1 → 355,5 | 1 962,4 → 407,6 | 297,9 → 302,4 | 163 → 134 | 1,99 → 3,39 |

Start po zavolání hlavní scény trval 8 769 a 8 795 ms. U ohně narostl počet vykreslovacích volání z 516 na 520 a počet primitiv ze 137 326 na 143 204. Výzdoba využívá sdílené dávky. Levnější varianta pískovce vynechává výpočet jemné kresby, povrch sdílí vzorek mechu a vlnění se počítá pouze na vodě. Přesto zůstává u ohně vyšší průměrná doba snímku a v lese delší špička při vstupu do sektoru. Přesný vliv jednotlivých efektů bude potřeba ověřit na GPU.

V druhé sérii při souběhu s bezobrazovým testem činil průměr v krajině 288,6 → 402,3 ms. Opačný výsledek izolované série je ovlivněn téměř dvousekundovým zásekem ve VII. Krátká měření na tomto stroji nestačí pro závěr o zrychlení. V archivu snímků obsahuje složka Mereni surové výsledky obou sérií. Soubory solo jsou izolované běhy a check jsou souběžné běhy.

### Jak zkoušky zopakovat

V kořeni zdrojového projektu na Linuxu spusť následující příkazy. První příkaz předpokládá čistý importní profil. Pro poslední řádek použij vlastní cestu k balíčku VII. Skripty vytvářejí izolované profily.

```bash
godot --headless --path game --import
bash tools/test_viii.sh
BRANCH=1 bash tools/test_viii.sh byti
BRANCH=2 bash tools/test_viii.sh byti
python -m unittest discover -s tests
(cd scenar/pet && node test.mjs && node integration.test.mjs && node web.test.mjs)
mkdir -p build
godot --headless --path game --export-release "Windows Desktop" ../build/Patrik.exe
VI_PACK="$PWD/build/Patrik.pck" bash tools/test_viii.sh ripples glades cartography mix export_check
bash tools/qa_viii/migrate.sh /cesta/k/VII/Patrik.pck build/Patrik.pck
```

Doplňkové zkoušky spouštěj v samostatném shellu z kořene projektu. Pro vykreslování je potřebný grafický displej. Zkušební skripty přemisťují postavu a zapisují syntetické pozice, proto jsou omezené na zvláštní prostředí.

```bash
export VI_ISOLATED=yes XDG_DATA_HOME="$(mktemp -d)" XDG_CONFIG_HOME="$(mktemp -d)"
export DEST="$(mktemp -d)"
cd game
godot --headless --main-pack ../build/Patrik.pck --script "$PWD/../tools/qa_viii/audit.gd"
godot --headless --main-pack ../build/Patrik.pck --script "$PWD/../tools/qa_viii/jan.gd"
godot --audio-driver Dummy --resolution 960x540 --main-pack ../build/Patrik.pck --script "$PWD/echo/tests/bench_viii.gd"
godot --audio-driver Dummy --resolution 960x540 --main-pack ../build/Patrik.pck --script "$PWD/../tools/qa_viii/camera.gd"
export DEST="$(mktemp -d)"
godot --audio-driver Dummy --resolution 1280x720 --main-pack ../build/Patrik.pck --script "$PWD/../tools/qa_viii/show.gd"
```

### Distribuce a neověřené části

- Cílem je Windows Desktop x86-64. Kontrola ověřila formát PE32+ a samostatný PCK v Godotu pod Linuxem. Windows ani Wine zde nebyly k dispozici. Zbývá nativní spuštění Patrik.exe na Windows 10 a 11, poslech přes skutečný zvukový výstup, ověření grafiky na GPU, čitelnosti na různých monitorech a delší hraní člověkem.
- Ovladač virtuálního displeje odmítl změnu V-Sync. Godot při některých grafických bězích znovu zkompiloval shader po výpadku čtení cache. Chyba překladu shaderů se neobjevila. Při výchozím testu veil ve VII hlásil Godot při ukončení dvě instance ObjectDB. Opakování veil na vydávaném VIII s přepínačem `--verbose` prošlo 105 kontrolami bez stejného varování. Příčina původního hlášení není prokázána.
- Srovnávací snímky používají stejné pozice, kamery a předvolby. Pohyb částic a počasí mohou být v jiné fázi. Dvě vzdálené kamery slouží kontrole siluety. Páry pocházejí z VII a kontrolního sestavení VIII před závěrečnou úpravou pulzu, nápovědy a výpočtu vlnění. Deset snímků nových výprav pochází z vydávaného PCK. Žádné cizí fotografie nepředstavují záběry ze hry.
- Všechny nové repliky mají titulky a záznamy pro nahrávání. Nové lidské hlasy nejsou součástí tohoto vydání. Zeměpisná kostra zůstala zachována, hrad a odbočky mají autorskou podobu. Jednotlivé druhy akcí a dopravy se testovaly samostatně, všechny kombinace způsobu dopravy, počasí, pozice a volby na každém místě pokryté nejsou.

---

# Ověření verze VII

### Výchozí stav a prostředí

Výchozí revize 3bc52bd byla před změnami ověřena sadami graph, veil, byti, ways, fox, editor_byti, mix, smoke, patrik, glades a export_check. Všechny skončily s kódem 0. Profily pro zkoušky vznikly v izolovaných složkách. Pro obnovu byl použit pouze syntetický průchod. Žádné skutečné uživatelské pozice se nepoužily.

Testovací stroj měl Linux Debian 13, procesor AMD EPYC 9V74, limit dvou CPU a 8 GB RAM. Godot 4.7.2 Standard, GL Compatibility, Mesa llvmpipe 25.0.7, OpenGL 4.5, virtuální displej, zvuk Dummy. Grafiku vykresloval procesor. Cílová platforma je Windows x64.

### Skutečně provedené zkoušky

| Oblast | Výsledek |
|---|---|
| Příběhový graf | 900 průchodů, 90 scén, žádná vynechaná hrana, 0 chyb |
| Kampaň byti | Větve 0, 1, 2 prošly 350, 348 a 342 kontrolami včetně uložení a obnovy. Pro vzdálená místa používá test pomocné přesuny. |
| Ovládání a deník | 72 kontrol bez chyby. Pozastavení, návrat, nepřijatý úkol, přepis rozhovoru, návrat z mapy, konflikt a druhá klávesa po načtení, režimy navigace, pět světel, uvolnění bodu u zdi. |
| Rozměry UI | 1280 × 720, 1366 × 768, 1600 × 900, 1920 × 1080 a 2560 × 1440. Testováno rozložení sedmi záložek v Godotu s logickým plátnem 1440 × 810. Vizuální snímky 1280 × 720 a 1600 × 900. |
| Hrad a labyrint | 29 222 kroků přes move_to a kolize, 3 061,89 m bez uváznutí. Obě hradní větve nahoru i dolů ve dne i v noci, vstup na první nádvoří, cesta do kruhu, zkratka, všechny trasy TRACKS, vyhlídka, jeskyně a návrat k ohni. Detekce blokace po třech krocích bez postupu. |
| Dosavadní cíle | footpaths dosáhl 37 objektů, 9 631 kroků, 722,43 m. Zahrnuje plánování obchůzek a různé výchozí body. Samostatný passage prošel souvislou pěší trasu podle GIS 6 551,99 m bez blokace. |
| Schopnosti | veil 105 kontrol, s připravenou starší pozicí 107 včetně ochranné kopie. Skok asi 0,67 m, krátký přelet 3,65 m. Test v předvolbě VI včetně vypnutí a obnovy navigace. |
| Kameny a inventář | ways 84 kontrol včetně rozestupů 14 kamenů, cestování, předmětů, změny slotu, obnovy a ochrany před zahozením |
| Další systémy | smoke 16, patrik 101, mix 19 kontrol. fox prošel rozložení VI i test běhu v VII, jízdu, brzdění, navigaci a obnovu v sedle. Prošly glades, editor_byti a otevření editoru s 88 definicemi. |
| Regrese mimo Godot | 61 testů unittest. V scenar/pet prošly test.mjs, integration.test.mjs a web.test.mjs včetně offline scénáře a návratů. |

### Opakování a paměť

Při 36 otevřeních menu bylo po 12., 24. a 36. návratu stejně uzlů. V samostatné sérii cycles_vii proběhlo 12 cyklů se všemi čtyřmi předvolbami a postupně 12 volbami počasí. V každém cyklu hra cestovala mezi prvním a posledním kamenem tam i zpět, přesunula se ke Katedrále, aktivovala zrak, otevřela záložku, uložila stav, načetla ho a vrátila se k ohni. Kontrola proběhla po ustálení na nízké kvalitě. Počet uzlů ve stromu byl vždy 4 207. Hlášená statická paměť Godotu byla 949–963 MB. Čítač uzlů mimo strom kolísal mezi 31 777 a 33 020 při různých nastaveních obce a opakovaně se vracel ke stejné hodnotě. Zkouška nezaručuje absenci úniku při mnohahodinové hře.

### Měření před a po

Rozlišení 960 × 540, nízká předvolba, stejné čtyři pohledy, tři snímky na ustálení a dalších osm po skutečném vykreslení. Před změnou běžela VI ze zdrojů, po změně VII z výsledného PCK ve stejném linuxovém Godotu. První čas zahrnuje vytvoření scény a spuštění kampaně. Hodnoty paměti jsou OS.get_static_memory_usage v desetinných MB. Sektor měří synchronní přesun a dokončení fronty terénu. Všechny dvojice jsou VI → VII.

| Místo | FPS | Průměr ms | Nejpomalejší ms | Paměť MB | Vykreslovací volání | Sektor ms |
|---|---:|---:|---:|---:|---:|---:|
| Oheň | 3,86 → 6,21 | 259 → 161 | 328 → 192 | 282 → 290 | 509 → 517 | 0 → 0 |
| Les | 4,73 → 5,77 | 211 → 173 | 246 → 191 | 290 → 297 | 211 → 215 | 209 → 256 |
| Martin | 4,00 → 5,28 | 250 → 189 | 317 → 240 | 290 → 299 | 436 → 466 | 62 → 79 |
| Krajina | 5,67 → 8,76 | 177 → 114 | 207 → 144 | 289 → 298 | 101 → 116 | 55 → 145 |

Vytvoření hry trvalo 6,839 → 8,119 s. Poslední dva sloupce ukazují vyšší cenu nové geometrie. Výsledky FPS jsou malé vzorky ovlivněné vytížením hostitele a mezipamětí. Nelze je přenést na běžnou GPU ani z nich dovodit garantované zrychlení. V grafickém prostředí ovladač nepovolil změnu V-Sync. Nezjistili jsme chybu překladu shaderů.

### Co zkoušky odhalily

- První trasa končila o zeď u východních schodů a u krystalu Katedrály. Po změně koridorů a umístění překážek byl celý test chůze zopakován.
- Na původních panoramatech se pod horizontem ukazovaly pruhy a u druhé brány zeď zakrývala dění. Doplněn je hrubší terén, upravená obloha a lokální průhled materiálem. Snímky vedly i k použití stejného průhledu ve starším Martinově kruhu. V některých úhlech stále zůstává viditelný rastr, části ozdob a překryv siluet. Pomůže otočení pohledu.
- Konflikt odpočinku a meditace po pátém plameni byl opraven. Znovu prošly smoke a veil. V VII už běh se Shiftem nespustí nástroj obce místo běžné akce. Vyzkoušeno otevření schopností a přepnutí minimapy.
- Při ukončení části běhů veil vypsal Godot varování o dvou instancích ObjectDB. Opakování s podrobným výpisem a běžné ukončení exit_test nad posledním PCK proběhly bez varování. Příčina není prokázána a varování nebylo vypnuto.

### Distribuce a omezení

Windows Desktop export vygeneroval PE32+ x86-64 a samostatný PCK. Na Linuxu bylo pomocí --main-pack v průběhu sestavení ověřeno načtení scény, editor, trasy, nabídka, příběh, schopnosti, inventář, spřežení a zvukové události. Po poslední úpravě materiálu u Martina prošly znovu smoke, labyrinth, codex, veil, byti s větví 0, export_check, graph, footpaths, passage, ways, fox, editor_byti a mix. Snímky z poslední kontroly pocházejí i z tohoto PCK. Dálkový záběr hradu a pohled za druhou branou jsou kontrolní perspektivní kamery uvnitř scény. Běžné hraní je ortografické, kromě vyhlídek.

Zde nebyl k dispozici Windows ani Wine. Nativní EXE, skutečný zvuk a jeho směrování, fyzická klávesnice ve Windows, všechny ovladače grafiky a dlouhá hráčská sezení zůstávají k ověření. Rozložení všech dialogových panelů v každém rozlišení a každý bod v otevřené krajině nebyly ručně prověřeny. Automatické průchody užívají skutečné kolize, avšak dávkují pohyb mezi fyzikálními snímky. Všechny volby dialogu ověřuje graf, ne ruční proklik každé větve.

### Reprodukce na Linuxu

```sh
godot --headless --path game --import
bash tools/test_vii.sh
BRANCH=1 bash tools/test_vii.sh byti
BRANCH=2 bash tools/test_vii.sh byti
VI_PACK="$PWD/build/Patrik.pck" bash tools/test_vii.sh codex labyrinth export_check
python -m unittest discover -s tests
(cd scenar/pet && node test.mjs && node integration.test.mjs && node web.test.mjs)
```

Pro grafické měření vytvoř prázdný adresář pro snímky a nový profil. Použij běžící displej.

```sh
export DEST="$(mktemp -d)"
VI_ISOLATED=yes XDG_DATA_HOME="$(mktemp -d)" XDG_CONFIG_HOME="$(mktemp -d)" godot --path game --audio-driver Dummy --resolution 960x540 --script res://echo/tests/bench_vii.gd
```
