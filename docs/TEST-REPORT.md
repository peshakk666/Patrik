# Patrik IX · Světlo a povrchy Českého ráje · 9.6.0

Základem byla [vydaná 9.3.0](https://github.com/peshakk666/Patrik/releases/tag/v9.3.0) z revize `70c271e`. Číslování tří etap navazuje na poslední popsanou 9.3. Rozsah vychází z priorit pro grafiku, atmosféru, plynulost a kontrolu hry. Příběh, úkoly, hlasy, geografická data, kolize a formát uložených cest zůstaly beze změn.

[Porovnání pěti pohledů](qa/ix6/README.md) · [Spuštění a záloha](../START.md) · [Měření na PC](../tools/qa_viii/Test-vykonu/NAVOD.txt)

## Co se změnilo

**9.4 · Povrchy.** Nová dlažba nádvoří rozlišuje hrany, spáry a vlhkost. Vzorkování materiálu cest používá stabilní měřítko detailu i na okrajích masky. Mezi stezkou, štěrkem a trávou je pozvolnější přechod. Jemnější kresbu mají skály, omítky, střechy, voda Tisovky a koruny v sadech. Podzimní zbarvení vychází z pozice stromů v krajině. Při první zkoušce korun stromů jsem opravil neplatný převod do prostoru kamery. V novém exportu už grafický ovladač při snímání nehlásil chybu shaderu.

**9.5 · Světlo a počasí.** V obci řídí výsledné nasvícení jediné místo v `weather.gd`. Předtím se vzájemně přepisovaly hodnoty atmosféry a osvětlení obce. Volba měsíční noci nebo soumraku mění i směr stínů, aniž posune hodiny obyvatel. Vynucený déšť má přednost. Hrad i obce sdílejí tónovou křivku a předvolbu vyhlazování. Stíny od ohně jsou jen u vyšších stupňů kvality stínů. Při omezení pohybu je světlo klidnější.

**9.6 · Kamera, Patrik a zvuk.** Kamera při chůzi tlumí změny výšky. Reakce na pohyb po zemi a míření zůstávají okamžité. Při přenosu do jiné části mapy se filtr resetuje. Nová kresba peří s úhlem pohledu mění lesk ocasu. Vykreslení kontaktního stínu ověřuje výškový rozdíl. Listy před hráčem uvolní větší průhled. První výzva u Jana se už neopakuje nahoře i dole. Prostorový poslech na Troskách se otáčí s kamerou, denní ptáci za deště a v noci ztiší zpěv. Hra rozlišuje kroky na hlíně a zpevněné cestě. Při prudkém přemístění nebo ztlumení se ruší i odložená ozvěna. Při návratu do obce lze obnovit zastavené smyčky bez spuštění hromu.

## Vykreslení

Stejné exportované scény v Godotu 4.7.2 stable na Linuxu, GL Compatibility, Mesa llvmpipe 25.0.7, limit prostředí 2 CPU a 8 GiB. Pět dvojic přímo ze hry v 960 × 540 na střední kvalitu. V obci se před každým snímkem kontroloval kontakt se zemí. Přechod do obce v původním snímacím skriptu zachytil postavu ještě ve vzduchu. Po opravě byly znovu pořízeny obě série.

| Pohled | Vykreslovací volání 9.3.0 | 9.6.0 | Uzly v obou verzích |
|---|---:|---:|---:|
| Trosky u ohně | 1 452 | 1 452 | 4 406 |
| Martinův kruh | 1 125 | 1 125 | 6 356 |
| Sýkořice ve dne | 845 | 831 | 37 586 |
| Sad v Žernově za soumraku | 336 | 398 | 36 317 |
| Sýkořice v noci | 870 | 1 017 | 37 591 |

Jde o hodnoty v jednotlivých snímcích. V sadu přibylo 62 volání a v noci 147. Změnu nákladů na stíny při různých úhlech světla je potřeba ověřit na GPU. Z počtu volání nelze určit FPS. V sadu i před skálami zůstává při průhledu patrný tečkovaný vzorek průhlednosti.

## Ověření

- Přenos 9.3.0 → 9.6.0. Zveřejněný archiv byl před testem ověřen pomocí SHA-256. Čtyři kontroly při vytvoření syntetické pozice a dvanáct při načtení, doplnění a návratu k původní pozici. Zachované rozhodnutí, rozpracovaný úkol, dozrávání, inventář, vlastní značka, navigace i vypnuté sledování.
- S exportovaným PCK prošly `lighting_ix` (198 kontrol), `polish_ix` (73), `controls_ix` (25), `mix` (37), `homecomings_ix` (293), `recovery_ix` (větev 0, 1 214 kontrol, 99 obnovení, 86 přerušení) a `export_check` (otevření editoru, 88 definic a návrat do hry).
- Automatický průchod 900 cestami v 90 scénách pokryl všechny hrany dialogového grafu. Zkouška pohybu po přístupové trase k ohni prošla 6 552 metrů bez zablokování. Další test došel k 37 objektům na 723 metrech a zkouška labyrintu urazila 3 145 metrů. Jde o předem určené trasy.
- Pět plamenů prošlo 350 kontrolami základní větve, Pouť peří 101 a Duchovní zrak 105 kontrolami. Po 12 cyklech přechodů se počet aktivních uzlů vrátil na 4 241. Starý test myši vyžadoval prostřední tlačítko v obou rozloženích. Opravený test ověřil pravé tažení s prostředním resetem a původní prostřední tažení s resetem Z.
- Prošlo také 68 testů Pythonu, tři testovací skripty scénáře a webového editoru, kontrola 286 budov a 6 655 kontrol původního světa V8.
- Sedm výprav v testu `memory_ix` vedlo po trase 4 889 m a prošlo 179 kontrolami. Samostatný test sadů prošel 367 m a Tisovka 24 kontrolami.
- Terén prošel 37 530 paprskovými kontrolami ve 330 sektorech s 10 310 čtyřúhelníky říční sítě. Největší rozdíl mezi vypočteným a změřeným povrchem byl 0,000016 m. Jde o shodu geometrie uvnitř hry. Geografická přesnost vstupních dat je samostatná otázka.

- V grafické relaci s ovladačem Dummy prošlo 38 kontrol kroků na čtyřech površích, potlačení ozvěny, poslechu u hradu a zvukových smyček po návratu. Samostatný záchyt sedmi tónů ze zvukové sběrnice prošel třemi kontrolami. Špička signálu dosáhla 0,693 při 44 100 Hz. Subjektivní poslech ve sluchátkách na Windows zůstává k ověření.
- Výchozí sada `tools/test_ix.sh` prošla všemi 34 běhy. Zkouška přístupu ověřila 52 míst a 52 jízd. Dlouhodobá zkouška vzdálené simulace prošla 173 kontrolami za deset herních dnů se 110 automatickými uloženími a 88 obyvateli. V záběru nebyly aktivní modely obyvatel. [Vybrané výpisy](qa/ix6/mereni.txt) zahrnují terén, cestování, stav paměti, časy scén a naměřené počty kontrol. Tato verze neopakovala všech sedm variant uložení před každým krokem scénáře z testů 9.3.

## Výkon a známá omezení

**Údržba sektorů bez vykreslování.** První dvojice s běžícími testy a vykreslováním současně dala nesrovnatelné p95 souhrnného času 4,577 a 17,839 ms. Proto po jejich skončení proběhla série ve střídavém pořadí A, B, B, A se stejnou verzí Godotu a pokaždé s novými daty uživatele. A je balík 9.3.0, B je 9.6.0. Jeden běh zahrnuje 484 vzorků při přesunech oběma směry a 20 zápisů. P95 udává čas, do kterého se vešlo 95 % vzorků.

| Běh | Medián údržby | P95 údržby | Maximum údržby | P95 uložení | Změna statické paměti |
|---|---:|---:|---:|---:|---:|
| 1 · 9.3.0 | 0,483 ms | 3,840 ms | 22,896 ms | 8,143 ms | 13,82 MiB |
| 2 · 9.6.0 | 0,458 ms | 3,739 ms | 21,988 ms | 8,116 ms | 13,82 MiB |
| 3 · 9.6.0 | 0,471 ms | 3,738 ms | 22,597 ms | 7,892 ms | 13,82 MiB |
| 4 · 9.3.0 | 0,464 ms | 3,772 ms | 24,236 ms | 8,785 ms | 13,82 MiB |

Kontrolní součet poloh, sektorů, skupin stromů a počtů kmenů se ve všech bězích shodoval. Měřil se součet práce nad terénem, stromy, sady a detailem stromů. Tyto časy nezahrnují ostatní simulaci ani vykreslení.

**Zkouška nástroje ve Full HD.** Proběhl zkrácený běh nové volby 4 v Linuxu přímo z projektu, 30 vzorků na pohled. Souběžně probíhaly další testy a vykreslování celé scény počítal procesor. Naměřené hodnoty platí jen pro zdejší softwarový ovladač. Skript pro Windows používá 180 vzorků na místo.

| Místo | Průměr FPS | P95 snímku | Nejvíc volání |
|---|---:|---:|---:|
| Sýkořice ve dne | 0,56 | 2893,723 ms | 894 |
| Sad za soumraku | 0,75 | 1891,333 ms | 388 |
| Sýkořice v noci | 0,74 | 2383,999 ms | 1141 |

**Windows.** Export vytvořil x64 EXE a PCK. Exportovaná data byla spuštěna v Godotu pod Linuxem. Nebyl k dispozici systém Windows ani hardwarově akcelerovaná grafika. Nativní spuštění EXE, dávkový spouštěč a cíl 60 FPS na herním PC zůstávají neověřené.

## Jak testy opakovat

Po importu projektu v Godotu 4.7.2 použij oddělené dočasné profily. Proměnné OLD a PACK mají obsahovat absolutní cesty ke starému a novému Patrik.pck.

```bash
bash tools/test_ix.sh
python -m unittest discover -s tests
(cd scenar/pet && node test.mjs && node integration.test.mjs && node web.test.mjs)
MIGRATION_SCRIPT=../qa_ix/navraty WRITE_MODE=write93 READ_MODE=read96 \
  bash tools/qa_viii/migrate.sh "$OLD" "$PACK"
VI_PACK="$PACK" bash tools/test_ix.sh polish_ix lighting_ix export_check controls_ix mix recovery_ix homecomings_ix
for file in "$OLD" "$PACK" "$PACK" "$OLD"; do
  qa=$(mktemp -d)
  VI_ISOLATED=yes XDG_DATA_HOME="$qa/data" XDG_CONFIG_HOME="$qa/config" XDG_CACHE_HOME="$qa/cache" \
    godot --headless --path game --main-pack "$file" --script "$PWD/tools/qa_ix/stabilita.gd"
done
```

Pro test zvukových smyček použij [postup ke snímkům](qa/ix6/README.md) s novým prázdným profilem a místo `svetlo.gd` spusť `smycky.gd`. Pro záchyt tónů spusť `poslech.gd` v režimu headless se samostatným profilem.

## Doporučení pro 9.7

Na stejném PC s Windows porovnat 9.3 a 9.6 ve Full HD pomocí volby 4 ve složce Test-vykonu. Třikrát vystřídat obě verze. Při vyšších časech za soumraku nebo v noci změřit v profileru samostatně stíny a průhlednost korun a ověřit, zda dražší záběry souvisejí se směrem světla. Teprve podle výsledku upravit dosah stínů a detail vzdálených stromů. Při cíli 60 FPS sledovat kromě průměru také P95 oproti 16,67 ms na snímek.

---

# Patrik IX · Plynulost krajiny a zkoušky cest · 9.3.0

Vydání spojuje etapy 9.2 a 9.3. Základem je vydaná 9.1.0 (`6a08ab0`). Příběh, mapové souřadnice, dialogy, dabing a ovládání zůstávají stejné. [Záloha postupu a spuštění](../START.md) · [Záznamy měření](qa/ix3/mereni.txt)

## 9.2 · Výkon

### Kde se hra zdržovala

Při střídání sektorů se opakovaně vytvářely trojúhelníkové kolize. Pravidelný terén nyní používá výškové pole. V okolí Tisovky zůstávají zvlášť půlmetrová koryta a dvoumetrová síť. Obdélníky se stejnou roztečí se spojují bez překrytí. Mezipaměť uchová nejvýše 24 skupin. Pro jiný fyzikální backend zůstává původní varianta. Hráč si ponechává fyzické okolí 3 × 3 sektorů i při sledování vzdálené postavy.

- Výzdoba se připravuje souběžně s terénem. Čtení dat může běžet na pozadí. Vytváření vrstev je rozdělené do dávek na hlavním vlákně. Rozpočet přibližně 1,7 ms může jedna nedělitelná operace překročit.
- Tráva a plodiny mění detail při přechodu hranic aktivní oblasti. Stromy mají přímo fyzikální tvary bez samostatného uzlu na každý kmen. Vývojářský náhled umí obě reprezentace. Při vstupu se kolize i detail sadu nastavují podle cíle cesty.
- Stojící duch na stabilním povrchu přezkouší oporu jednou za 12 fyzikálních kroků. Intervaly jsou rozložené. Při chůzi, pádu a pohyblivé podložce se kontroluje každý krok. Rozvrh, kolizní kapsle a animace zůstávají aktivní.

### Měření exportovaných dat

Linux x86-64, Godot 4.7.2 stable, limit 2 CPU a 8 GiB. Porovnání vydaného PCK 9.1.0 s PCK 9.3.0 pod stejným Godotem bez vykreslování. Střední nastavení. Čtyři střídavé průjezdy po úseku mezi (310, −435) a (−290, 87), celkem 484 vzorků. Skript cíleně vynucuje i přepočet detailu stromů, který při normálním pohybu neběží při každé aktualizaci. P95 znamená, že 95 % vzorků trvalo nejvýše uvedený čas.

| Měřená operace | 9.1.0 | 9.3.0 |
|---|---:|---:|
| Terén, p95 | 104,531 ms | 1,270 ms |
| Kolize stromů, p95 | 4,327 ms | 1,665 ms |
| Sady, p95 | 0,420 ms | 0,255 ms |
| Detail stromů, p95 | 7,423 ms | 0,584 ms |
| Všechny čtyři operace společně, medián | 4,500 ms | 0,482 ms |
| Společně, p95 | 113,070 ms | 4,035 ms |
| Společně, nejvyšší čas | 221,709 ms | 25,073 ms |
| Zápis slotu, p95 z 20 volání | 10,943 ms | 8,678 ms |
| Přírůstek statické paměti Godotu po trase | 51,75 MiB | 13,82 MiB |

Společný čas se měří zvlášť v každém vzorku. P95 klesl o 96,4 %. Souhlasí kontrolní součet poloh, aktivních sektorů, skupin stromů a počtů kmenů. Měřil se přírůstek paměti od začátku trasy. Špičky při přepínání detailu i synchronní zápis mohou být na slabších strojích patrné.

### Vstup do obce

Samostatné měření z projektu při nízké kvalitě, stejný bod (310, −435), jeden pokus na stav. Čas čekání od požadavku na vstup do návratu funkce. Bez předpřípravy čekal hráč 6,828 s ve výchozí verzi a 2,967 s po úpravě. Když už bylo na pozadí připraveno všech 330 sektorů, trval vstup 4,220 s a poté 1,824 s. Cíl dvou sekund splnil jen připravený vstup. Kontrolní součet geometrie a počtů instancí trávy i plodin všech 330 sektorů se ve čtyřech bězích shodoval.

### Aktivní obyvatelé a omezení měření

`obec.gd` měří jen fyzikální aktualizaci obyvatel. Na každé ze tří pozic se zahodí prvních 20 kroků a změří dalších 180. Uvádíme medián tří měření každé statistiky na každém balíku. Pořadí dvojic bylo starší–novější, novější–starší, starší–novější.

| Nejvíc postav poblíž | Medián 9.1 → 9.3 | P95 9.1 → 9.3 |
|---|---:|---:|
| 25 | 3,558 → 3,715 ms | 5,412 → 5,456 ms |
| 40 | 4,606 → 4,523 ms | 5,857 → 7,525 ms |

U 40 postav se delší výpočty zhoršily. Doplňkový běh s oběma verzemi omezenými na jádra 0 a 1 dal p95 6,075 a 6,997 ms. Nejdelší jednotlivý vzorek v hlavním měření nové verze dosáhl 77,606 ms. Při vývoji klesl medián ze zhruba 8,9 na 4,8 ms proti meziverzi s novým terénem. Proti vydané 9.1 se takové zrychlení nepotvrdilo. Pro další ladění je třeba změřit kolize pohybujících se postav přímo na cílovém PC.

## 9.3 · Úkoly, uložení a návraty

- Vlastní úkol z editoru ověří ještě při potvrzení skutečnou fázi, blízkost místa a všechny požadované počty. Starým tlačítkem nelze na dálku splnit novou fázi. Při nedostatku hráč uvidí chybějící kusy a ponechá si celý náklad. Odevzdání a odměnu nelze opakovat starou volbou.
- Hra při vstupu do jeskyně a návratu zapisuje až výsledný stav. Druhý zápis přechodné polohy dříve mohl nahradit předchozí platnou zálohu.
- Kontrola před obnovou zachytí vadné hodnoty Pouti peří, nesmyslné počty předmětů, fáze, volby i pobyt v podzemí bez přístupu. Ověřili jsme odmítnutí poškozených vzorků bez ztráty původního souboru. Existující formát pozic zůstal zachován.
- Test Duchovního zraku před uvolněním scény zastaví i doznívání efektu a hudbu. Při prvních bězích Godot na konci hlásil dva přetrvávající zvukové objekty. Po úpravě ukončování testu dvě opakování proběhla čistě.

### Co se skutečně testovalo

V průběhu úprav jsme použili oddělené syntetické profily. Tabulka sdružuje jednotlivé běhy i opravené a zopakované případy.

| Test | Výsledek |
|---|---|
| Dialogový graf | 900 cest, 90 scén, žádná vynechaná hrana, 0 chyb |
| Pět plamenů, Pouť peří, duchovní zrak | 350, 101 a 105 kontrol bez selhání |
| Obnova po přerušení | 7 variant, 685 obnovení pozice, 599 zrušení rozhovoru, 72 čekajících akcí zachováno, celkem 8 356 kontrol bez selhání |
| Doprovod Ornithus | Uložení během chůze, předčasný odchod, návrat, čekání u prahu a dokončení ve všech sedmi variantách |
| Paměť krajiny a návraty | 179 a 293 kontrol, 7 výprav s oběma výsledky, celkem 4 888 m v testu cest Paměti krajiny |
| Inventář a data | 32 kontrol integrity po opravách, znovu ověřena obnova čísel z JSON a 50 kontrol dopadů voleb |
| Přístup k cílům | 37 objektů, 9 633 kroků, 723 m. Další test ověřil 52 míst a 52 jízd na 2 908 m. U těchto testů se nastavuje lokální výchozí pozice. |
| Souvislá cesta k ohni | 6 552 m, žádná blokace na testované trase |
| Labyrint, kameny, ovládání | 30 020 kroků v labyrintu, 14 kamenů v 92 kontrolách, 25 kontrol ovládání |
| Kolize | 330 sektorů, 10 310 čtyřúhelníků řeky, 37 530 svislých paprsků. Největší rozdíl proti výšce podkladu 0,016 mm při toleranci 2 mm. |
| Přepínání prostředí | 12 cyklů návratů, stejných 4 241 uzlů v kontrolním bodě, počty dočasně odpojených uzlů kolísaly |
| Dlouhá simulace | 10 herních dní, 10 800 simulovaných sekund po půlsekundách, 88 vzdálených obyvatel, 17 stavů, 110 automatických zápisů, 10 denních načtení, 173 kontrol, 0 chyb. Při každém denním odečtu 36 046 uzlů. |
| Přenos ze starších vydání | Vygenerovaná pozice z PCK 9.0.0 i 9.1.0 prošla obnovou. U 9.1 také rozběhnutý návrat, vypnuté sledování, věci a značky. |
| Další testy | 68 testů Pythonu, skripty Node pro graf, integraci a webový editor, 8 starších spouštěcích testů Godotu |

Testy s exportovanými herními daty zahrnuly `consistency_ix`, `terrain_ix`, `export_check`, `controls_ix`, `workshop`, `lany`, `recovery_ix` (větev 0) a `homecomings_ix`. Úplná sada se neprováděla po každé jednotlivé změně. Automatický průchod grafem nezaručuje dostupnost každé myslitelné kombinace fyziky a chování hráče.

### Obraz a provoz

[Obec](qa/ix3/obec.jpg) · [Sad](qa/ix3/sad.jpg)

Oba snímky jsou z běžící hry v režimu Compatibility, Mesa llvmpipe 25.0.7, 736 × 414. Zkontrolovány byly povrchy, pozice postav, viditelnost sadů a navigace ve dvou pohledech. K dispozici nebyl herní grafický procesor ani nativní Windows. Balík pro Windows x64 se testoval načtením dat v Linuxu. Výkon v 1080p, cíl 60 FPS, minimálních 45 FPS v lese a tři hodiny nepřetržitého hraní v reálném čase zůstávají neověřené. Archiv pro Windows obsahuje nástroj `Test-vykonu/Spustit.cmd`.

### Jak měření zopakovat

Z kořene repozitáře po importu v Godotu 4.7.2 na Linuxu. Proměnnou `VI_PACK` lze u testů přes `test_ix.sh` nastavit na absolutní cestu k exportovanému PCK. Pro výkonnostní skripty lze přidat `--main-pack /cesta/Patrik.pck` před `--script`. Pro každý pokus použij samostatný prázdný profil.

```bash
bash tools/test_ix.sh
for n in 0 1 2 4 5 6 7; do BRANCH=$n bash tools/test_ix.sh recovery_ix || exit 1; done
python -m unittest discover -s tests
(cd scenar/pet && node test.mjs && node integration.test.mjs && node web.test.mjs)
for probe in stabilita obec vstup; do
  profile=$(mktemp -d) || exit 1
  XDG_DATA_HOME="$profile/data" XDG_CONFIG_HOME="$profile/config" XDG_CACHE_HOME="$profile/cache" \
    VI_ISOLATED=yes BENCH_WARM=no godot --headless --path game --script "$PWD/tools/qa_ix/$probe.gd" || exit 1
done
```

Druhý pokus se vstupem proveď s `BENCH_WARM=yes`.

---

# Patrik IX · Sedm hlasů · 9.1.0

[Průvodce návraty](Sedm-hlasu.md) · [Ovládání](OVLADANI.md)

Výchozí revize `521bcb4` (9.0.0), herní změny `4a37529`. Výchozí test ovládání uspěl v 25 kontrolách. Během vývoje prošlo 26 samostatných scén Godotu včetně návratů. Vybrané testy se opakovaly na vydávaném balíku. Linux x86-64, Godot 4.7.2 stable, OpenGL Compatibility, Mesa llvmpipe 25.0.7, limit dvou CPU a 8 GiB. Pro každou zkoušku byly použity oddělené syntetické profily.

| Zkouška | Ověřený výsledek |
|---|---|
| Návraty `homecomings_ix` | 293 kontrol bez chyb. Sedm míst, obě původní volby, dvě rozdílné melodie ve stejném pořadí návštěv, tři gesta, přehrávání ukázky, návrat z atlasu, přenos přes uložení, odchod ze sektoru, obnova, opakování bez další odměny |
| Původní výpravy `memory_ix` | 179 kontrol, 4 888,54 m po svých. Test přemístí Patrika na začátek výpravy, další cestu k cíli a zpět prochází přes fyziku |
| Pohyb v krajině | 52 míst, 52 zkoušek spřežení, 2 906 m přístupových tras. Tisovka 24 kontrol, sady 367,47 m. Labyrint 30 020 kroků |
| Rozhraní | Ovládání 25 kontrol, Codex 72, hratelnost 52. Grafický test atlasu při přiblížení 0,081 / 2 / 6,2 zobrazil 12 / 11 / 13 popisků. Žádné průniky jejich obdélníků |
| Příběh | 900 průchodů grafem v Godotu, 90 scén, všechny hrany. Tři větve příběhu prošly 350, 348 a 342 kontrolami |
| Webový scénář a Python | Node.js 900 průchodů, integrační a webová kontrola. Python 68 testů bez chyb |
| Přenos ze starého Windows PCK | Zveřejněná verze 9.0.0 vytvořila zkušební pozici ve třech kontrolách. Nový balík prošel deseti kontrolami včetně rozpracovaného úkolu, rozhodnutí, tónu, zásob, značky, vypnutého sledování a opětovného načtení původního slotu |
| Zvuk | Čtyři kontroly v izolované zvukové sběrnici Godotu. Záznam 44,1 kHz, stereo, špička 0,600 při hlasitosti efektů 80 %. Se snížením pohybu odeznělo všech sedm tónů. Po vypnutí efektů zůstala sběrnice tichá. [Poslech ukázky](qa/ix1/sedm-hlasu.mp3) |
| Export | Windows Desktop x64. Nad exportovaným Patrik.pck v Godotu na Linuxu prošly homecomings_ix, export_check, controls_ix, lany, tisovka, memory_ix a cartography. Editor otevřel 88 definic NPC a vrátil se do hry |

**Rozsah.** Nová sada u jednotlivých míst nastaví stav těsně před rozhodnutím a zrychlí čekání. Některé akce spouští přímo přes rozhraní hry, u jabloně a strun používá události klávesnice. Ověřuje obě varianty každého místa ve dvou průchodech, nikoli všechny kombinace voleb a pořadí. Skutečné vykreslování proběhlo na Linuxu. Na snímcích je testovací postup, aby šlo vidět více změn najednou. Softwarové vykreslování zde nevypovídá o FPS na běžném PC. Spuštění souboru Patrik.exe přímo ve Windows a přehrávání přes fyzické reproduktory nebylo ověřeno.

**Opravy při zkouškách.** Během dopadu po načtení se rozpracované gesto dříve zrušilo. Teď se při krátkém odlepení od země vynuluje pouze čas soustředění. Posed u jabloně je dál od větve ze Žízně kořenů. Atlas přednostně vykreslí připravený návrat, dokončenou výpravu ponechá v detailu a omezí počet souběžných jmen nabízejících obyvatel. Náhled tónu nemění pořadí zápisů. Pořadí je uložené v poli, aby se při řazení klíčů JSON neztratilo.

## Jak test opakovat

Pro Linux, z kořene repozitáře, s Godotem 4.7.2 na cestě PATH. Každý běh vyžaduje čistý testovací profil. Nepoužívej vlastní pozice hráče.

```bash
bash tools/test_ix.sh
BRANCH=1 bash tools/test_ix.sh byti
BRANCH=2 bash tools/test_ix.sh byti
VI_Windows Desktop x64. Nad exportovaným Patrik.pck v Godotu na Linuxu prošly homecomings_ix, export_check, controls_ix, lany, tisovka, memory_ix a cartography. Editor otevřel 88 definic NPC a vrátil se do hry=/absolutni/cesta/Patrik.pck bash tools/test_ix.sh homecomings_ix controls_ix memory_ix export_check lany tisovka cartography
MIGRATION_SCRIPT=../qa_ix/navraty WRITE_MODE=write90 READ_MODE=read91 bash tools/qa_viii/migrate.sh /cesta/9.0.0/Patrik.pck /cesta/9.1.0/Patrik.pck
python -m unittest discover -s tests
(cd scenar/pet && node test.mjs && node integration.test.mjs && node web.test.mjs)

qa=$(mktemp -d)
export VI_ISOLATED=yes XDG_CONFIG_HOME="$qa/conf" XDG_CACHE_HOME="$qa/cache"
mkdir "$qa/shots"
XDG_DATA_HOME="$qa/shots-data" IX_SHOTS="$qa/shots" godot --path game --resolution 1152x648 --audio-driver Dummy --script "$PWD/tools/qa_ix/sedm_hlasu.gd"
XDG_DATA_HOME="$qa/sound-data" IX_DEMO="$qa/ukazka.wav" godot --headless --path game --script "$PWD/tools/qa_ix/poslech.gd"
```

# Patrik IX · Paměť krajiny · 9.0.0

[Co se změnilo](Patrik-IX.md) · [Ovládání](OVLADANI.md) · [Přehled testů předchozího vydání](#patrik-viii--jabloňové-lány--811)

## Prostředí a výsledek

Linux x86-64, Godot 4.7.2 stable, limit dvě CPU a 8 GiB. Headless pro logiku a pohyb, OpenGL Compatibility s Mesa llvmpipe 25.0.7 pro snímky. Všechny pozice v QA byly syntetické v nových profilech XDG. Hráčské pozice nebyly použity.

| Zkouška | Výsledek |
|---|---|
| Python | 68 testů bez chyb |
| Scénář v Node.js | 900 průchodů, 90 scén, všechny volby. Prošly také integrační a webové testy |
| Godot, graf hlavního příběhu | 900 průchodů, 90 scén, nula vynechaných hran |
| Hlavní linie v Godotu | BRANCH 0, 1, 2 postupně 350, 348 a 342 kontrol bez chyb |
| Výpravy IX | 179 kontrol, 7 výprav, 14 konců, součet pěších tras 4 888,54 m |
| Ovládání IX | 25 kontrol včetně pravého tlačítka myši, editace názvu, nabídky, odmítnutí sledování, kláves pro tři gesta a návratu na zem |
| Přístupy k původním místům | 52 míst, 52 zkoušek spřežení, 2 906 m pohybu, nula chyb |
| Přístup k příběhovým objektům | 37 cílů, 9 633 kroků, 722,55 m, nula chyb |
| Hlavní trasa k ohni | 6 551,99 m, nula zablokování |
| Labyrint | 30 020 kroků, 3 145,41 m, nula chyb |
| Cestovní kameny, Duchovní zrak, návraty | 92, 105 a 127 kontrol bez chyb |
| Původní krajina | Uloženo všech 52 míst. 24 kontrol Tisovky, trasa v sadech a u mostů 367,47 m |
| Rozhraní | Codex 72 kontrol, playability 52 kontrol, atlas při třech přiblíženích, NPC editor s 88 definicemi |
| Dvanáct návratů mezi oblastmi | Stejný počet aktivních uzlů v kontrolních bodech. Krátká zkouška, ne celonoční měření paměti |

Test `memory_ix` umístí hráče k začátku každé výpravy. Odtud jde skutečným pohybem ke stavbě a zpět. Pro delší úseky využije síť cest NPC a při překážce hledá lokální průchod. Oba konce zkouší načtením pozice před rozhodnutím. Testuje také nesprávné pořadí, blokaci odměny bez návratu, uložení značky, následku a listiny. `controls_ix` odděleně simuluje klávesy a myš ve viewportu. Přes nabídku zkouší po jednom úkolu pro každé gesto. Nejde o ruční dohrání hry.

Při vývoji se podařilo zachytit a opravit souběh při zavírání během přípravy obcí, dvojí název proměnné v shaderu, chybu v pořadí výrazů animace, zelený povrch zimního sadu a kolizi kláves atlasu s psaním. Testovací skript musel po přesunu počkat na přistání, respektovat stávající sledování a posílat pravé tlačítko ve skutečných souřadnicích viewportu.

Kontroly běžely po dávkách. Všech 23 testů předchozí sady a oba testy IX uspěly. Na vydávaném Windows PCK proběhly také `export_check`, `controls_ix`, `lany`, `tisovka` a `memory_ix`. V testu přesunu z PCK 8.1.1 do PCK 9.0.0 prošlo 5 kontrol při zápisu a 16 při obnově. Čtyři testovací body byly u kmene, na břehu, na mostě a na lávce. U prvních dvou se kontrolovalo i bezpečné umístění mimo kmen a vodu. Přenesla se kamera, pět plamenů, dvě jednotky vody i vypnuté sledování. Nejde o kontrolu všech uživatelských modifikací a pozic.

## Čekání na obce

Jednotlivé orientační běhy s nízkým detailem bez grafiky. Výchozí zdroj `9ae4f3d`, porovnání po úpravě načítání `4eef530`. Čas se měří od vytvoření scény. Sloupec před vstupem zahrnuje i dobu strávenou v okolí hradu při předehřátí. Nejde o předpověď pro Windows.

| Běh | Před vstupem | Čekání při vstupu | Celkem | Statická paměť Godotu |
|---|---:|---:|---:|---:|
| 8.1.1 | 4,926 s | 10,990 s | 15,916 s | 994 MiB |
| 8.2, okamžitě | 6,111 s | 7,751 s | 13,862 s | 1 032 MiB |
| 8.2, po přípravě | 9,901 s | 3,344 s | 13,245 s | 1 040 MiB |
| 9.0.0, okamžitě | 5,789 s | 8,731 s | 14,520 s | 1 032 MiB |
| 9.0.0, po přípravě | 10,641 s | 4,506 s | 15,147 s | 1 040 MiB |

U finálního zdroje 9.0.0 byl okamžitý vstup oproti 8.1.1 o 2,259 s kratší. Celkový čas do obce se zkrátil přibližně o 9 %. Spuštění scény trvalo o 0,863 s déle. Výsledek se mezi běhy mění podle zatížení hostitele. Při prvním vstupu přibylo zhruba 38 MiB statické paměti. Při dřívějším příchodu se zbývající sektory dokončí synchronně. Všech pět běhů měly stejný kontrolní otisk 330 sektorů. Samostatná grafická kontrola po změně načítání dala 167 061 kontrol bez chyb, 717 061 trsů a 237 285 instancí plodin. Po dokončení krajiny byly zkontrolovány snímky v rozlišení 960 × 540. Ovladač virtuálního displeje nepodporoval změnu V-Sync.

## Rozsah a omezení

- **Windows x64**. Export oficiální šablonou Godotu. Archiv obsahuje EXE a samostatný PCK. Testy nad PCK používají linuxový Godot s `--main-pack`. Nativní EXE ani skutečný výkon GPU ve Windows nebyly ověřeny. Skript v balíčku umožňuje samostatné měření ve Full HD.
- **Herní svět**. Krátké jevy využívají šest sdílených podob a 51 textů. Reakce na rozhodnutí se ukazují lokálně. Vlastní značka dovolí označit i místo bez cesty. Kompas ukazuje směr, nenahrazuje hledání přechodu přes vodu.
- **Obsah**. Beze změny původních nahrávek. Nové pasáže zůstávají textové. Kontrola příběhového grafu se týká původní hlavní linie. Nové výpravy mají samostatný test.

## Jak kontrolu zopakovat

Spouštěj z kořene repozitáře, s připravenými závislostmi projektu a Godotem 4.7.2. Automatické běhy používaly jednotlivé testy sady v dávkách. Podrobný postup pro syntetický přenos pozic používá pouze pracovní profily.

```bash
python -m unittest discover -s tests
(cd scenar/pet && node test.mjs && node integration.test.mjs && node web.test.mjs)
bash tools/test_ix.sh
BRANCH=1 bash tools/test_ix.sh byti
BRANCH=2 bash tools/test_ix.sh byti
VI_PACK=/absolutni/cesta/Patrik.pck bash tools/test_ix.sh export_check controls_ix lany tisovka memory_ix
MIGRATION_SCRIPT=lany_migrate WRITE_MODE=write8 READ_MODE=read81 bash tools/qa_viii/migrate.sh /stare/Patrik.pck /nove/Patrik.pck
```

Měření a snímky zapisují do dočasného profilu. Poslední příkaz potřebuje grafický displej. Zkratka BENCH_WARM zapíná čekání na přípravu. Základní 8.1.1 měř pouze bez ní se stejným externím skriptem.

```bash
profile=$(mktemp -d)
export VI_ISOLATED=yes XDG_DATA_HOME="$profile/data" XDG_CONFIG_HOME="$profile/config" XDG_CACHE_HOME="$profile/cache"
export IX_SHOTS="$profile/snimky"
mkdir -p "$IX_SHOTS"
godot --headless --path game --script "$PWD/tools/qa_ix/vstup.gd"
BENCH_WARM=yes godot --headless --path game --script "$PWD/tools/qa_ix/vstup.gd"
godot --path game --audio-driver Dummy --resolution 960x540 --script "$PWD/tools/qa_ix/pohledy.gd"
```

---

# Patrik VIII · Jabloňové lány · 8.1.1

[Mapa procházek](qa/lany/Kde-jsou-sady.jpg) · [Časy všech snímků](qa/lany/vykon-811.csv) · [Jak zkoušku zopakovat](qa/lany/README.md) · [Spuštění ve Windows](../START.md)

## Co se zrychlilo

Při prvním vstupu do Žernova se připravují obě obce. Výpočet terénu na nízkou kvalitu trval v 8.1.0 při prvním pokusu 15,46 s a v 8.1.1 trval 7,66 s. Příprava celé oblasti do prvního snímku zabrala 36,13 s a 22,67 s. Na střední kvalitu se doba prvního zobrazení změnila z 37,57 na 26,78 s. Jde o první vstup po spuštění hry. Procházky po nahraném terénu měří samostatná tabulka.

- **Terén.** Sektory stejné velikosti sdílejí rozložení trojúhelníků. Sektory kolem Tisovky zpracují zvlášť ty části, které obsahují břehy. Výpočet výšek využívá známé rozměry mřížky a čtyři sousední vzorky. Shader počítá detaily cest a říčního štěrku pouze tam, kde přispívají k výsledné barvě.
- **Sady.** V okruhu 12, 17 nebo 26 m podle kvality se kreslí původní jabloně. Střední model do 29, 36 nebo 56 m zachovává barevné plody s menším počtem větví. Za ním se využívá původní vzdálený model. Při chůzi se mění obsah dvanácti připravených skupin. Výpočet se zopakuje po přechodu mezi třímetrovými políčky nebo při změně grafické kvality. Kmeny a kolize se výměny modelů neúčastní.
- **Světla a stíny.** Hra seskupuje lampy a okolní rostliny po 64 m. Skupiny mimo záběr může Godot vynechat. V izometrii se hloubka kamery řídí nejnižším bodem terénu včetně koryta. Rezerva 12 m a zaokrouhlení vzhůru po 32 m chrání vzdálené okraje a omezují změny stínů při chůzi. Perspektivní pohledy dál využívají dosavadní dohlednost.

## Měření ve Full HD

Godot 4.7.2 Standard, Linux x86-64, CPU AMD EPYC 7763 s limitem dvou výpočetních jader a 8 GiB RAM. OpenGL Compatibility, Mesa 25.0.7 llvmpipe s LLVM 19.1.7. Vykresloval procesor. Tato sestava nedosahuje 60 FPS a neumožňuje odvodit výkon herní grafické karty. Ovladač ohlásil nepodporované přepnutí synchronizace obrazu. Zvukový výstup byl vypnutý.

Hra načítala exportované soubory Patrik.pck. Kontrola obrazu ověřila 1920 × 1080 při měřítku 1. Nízká kvalita používá vypnuté MSAA, střední 2× MSAA. Každý pohled po zahřátí zahrnuje 6 pohybů kamery po 5 snímcích. Rozsah pohybu je přibližně 2,6 m. Průměr vynechává načítání i ukládání obrázků. Po dobu měření neběžely další herní testy. Jde o krátký test jednotlivých míst, delší průchod hrou může mít jiný průběh.

Šipka vede od 8.1.0 k 8.1.1. Pro nízkou kvalitu tabulka používá opakování staršího balíčku na stejném serveru po doběhnutí regresí. Pro střední kvalitu máme po jednom běhu každé verze. P95 udává mez, do které se vešlo alespoň 95 % vzorků. Volání a primitiva jsou maxima ze šesti odečtů, vždy po pátém snímku. V CSV je i původní běh na nízkou kvalitu. Čas prvního pohledu se v CSV opakuje u všech šesti sérií dané lokality.

| Místo a kvalita | Průměr ms | P95 ms v 8.1.1 | FPS | Maximum vykreslovacích volání | Maximum primitiv |
|---|---:|---:|---:|---:|---:|
|Žernovský sad · nízká|693 → 461|516|1,44 → 2,17|200 → 183|2 574 439 → 441 751|
|Sýkořický sad · nízká|647 → 401|475|1,54 → 2,49|163 → 151|2 338 166 → 441 740|
|Kaskáda · nízká|551 → 444|534|1,81 → 2,25|382 → 388|2 139 456 → 501 036|
|Skály u lesa · nízká|400 → 363|430|2,50 → 2,76|226 → 226|169 492 → 169 492|
|Žernovský sad · střední|2418 → 1861|2110|0,41 → 0,54|709 → 366|4 474 281 → 916 167|
|Sýkořický sad · střední|2076 → 1694|1890|0,48 → 0,59|2 215 → 297|4 900 231 → 1 065 653|
|Kaskáda · střední|1646 → 1309|1492|0,61 → 0,76|1 846 → 873|4 142 195 → 1 019 483|
|Skály u lesa · střední|2172 → 2225|2482|0,46 → 0,45|873 → 873|525 192 → 525 192|

Při druhém měření 8.1.0 na nízkou kvalitu trvalo první zobrazení obcí 34,44 s. Proti tomuto opakování se doba prvního zobrazení v 8.1.1 zkrátila o 34 %. Průměrný čas snímku v Žernově klesl o 33 % a v Sýkořicích o 38 %. První měření 8.1.0 dalo v těchto sadech 803 a 801 ms, opakování 693 a 647 ms. Rozdíly mezi běhy jsou znatelné, proto jsou procenta orientační. Na střední kvalitu se doba snímku v obou sadech zkrátila o 23 % a 18 %. Kontrolní pohled na skály mimo obce má v obou verzích stejná maxima primitiv a volání. Časy se tu také mění, na střední kvalitu vyšel nový běh o 2,4 % pomaleji.

Na střední kvalitu se první zobrazení Kaskády při změně místa prodloužilo ze 14,12 na 16,62 s. Maximum počtu vykreslovacích volání u ní na nízké kvalitě mírně stouplo. U menších skupin světel závisí počet volání na záběru. Maximální rezidentní paměť procesu při prvním běhu na nízkou kvalitu byla 2 912 MiB v 8.1.0 a 2 933 MiB v 8.1.1. Nová verze drží v paměti i mezilehlé modely, polohy stromů a více menších skupin světel. Další měření na skutečné GPU je vhodné zaměřit na přechody mezi lokalitami, stíny a špičky času snímku.

## Kontrolní záběry

Náhledy stejné scény na střední kvalitu mají 384 × 216 px. Hra je pořídila před pohybem kamery.

| Místo | 8.1.0 | 8.1.1 |
|---|---|---|
| Žernov | ![Řady dříve](qa/lany/810-radky.jpg) | ![Řady nyní](qa/lany/811-radky.jpg) |
| Sýkořice | ![Starý sad dříve](qa/lany/810-stary_sad.jpg) | ![Starý sad nyní](qa/lany/811-stary_sad.jpg) |
| Kaskáda | ![Voda dříve](qa/lany/810-kaskada.jpg) | ![Voda nyní](qa/lany/811-kaskada.jpg) |

## Ověření

- Z obou PCK vznikl na stejném rendereru totožný kontrolní součet dat sítí 330 sektorů a matic 717 061 instancí trávy a 237 285 instancí polních plodin. SHA-256 je `476c572e9884aed5aed53552bdf69d87b1157a9d3ac7861711381e97e337a5c3`.
- Kontrola výsadby v 8.1.1 prošla 36 změnami pozice a šesti přepnutími předvolby. Ověřila zachování všech 39 771 stromů, shodu poloh vyměněných instancí, společné meze vykreslování, hloubku kamery, návrat z perspektivy, přepínání září a opakovaný vstup. Zaznamenala 167 061 jednotlivých kontrol bez chyby.
- Všechny testy běžely v oddělených profilech. Uložení z 8.0.2 prošlo testem obnovy v 8.1.1 na čtyřech místech. Obnova z kmene a z vody našla bezpečnou zem. Most a lávka zachovaly polohu. Celkem 5 kontrol při zápisu a 16 při obnově.
- Prošlo 68 testů Pythonu po doplnění cesty k nainstalovaným knihovnám GIS a aktualizaci testu původního volání funkce sektorů. Samostatné testy Godotu V7 a V8 nad PCK ověřily i terén, vegetaci a kolize. Tři sady Node včetně 900 průchodů dialogů skončily bez chyb.
- Nad exportovaným balíčkem proběhlo všech 23 scén z `tools/test_viii.sh` včetně Tisovky a jabloní. Prošly také dodatečné varianty BRANCH=1 a BRANCH=2. Test zahrnoval mapu, editor, návraty mezi oblastmi, navigaci, přehrávání zvuků, přechody pěšky a obnovu hry. Trasy k 52 místům měřily dohromady 2,91 km. V sadech a u mostů test ušel 367 m a ověřil i spřežení. Test Tisovky zkontroloval oba směry přeletu a záchranu po krátkém skoku. Při kontrole 12 návratů zůstal počet uzlů v aktivním stromu po návratu na 4 240.
- Export pro Windows x64 proběhl bez chyb. Spustitelný soubor má formát PE32+ x86-64. Ověřené herní testy používají jeho data v linuxovém Godotu. Nativní EXE a spouštěč CMD ve Windows se zde netestovaly.

---

# Patrik VIII · Ozvěny krajiny · Jabloňové lány · 8.1.0

**Spuštění.** Rozbal celý archiv `Patrik-VIII-8.1.0-Windows-x64.zip` do nové složky. Spusť `Patrik/Patrik.exe` vedle `Patrik.pck`. Před otevřením své cesty zálohuj složku `%APPDATA%\Godot\app_userdata\Patrik, cesta za Elohim`. Hru i všechny kontroly zde dělí od hráčských dat izolované profily.

[Průvodce sadů a reprodukce](qa/lany/README.md) · [Pěší mapa](qa/lany/Kde-jsou-sady.jpg) · [Výpis kontrol](qa/lany/vysledky.txt) · [Tabulka sadů](qa/lany/sady.csv)

| Ověřená část | Hodnota |
|---|---|
| Výchozí lokální větev | jablonove-lany z 6caf30030e9ffe1b1710d432808b663d9b23f6ae · 8.0.2 |
| Revize kódu a dat hry | `6e7392fecec8a77ac94e8b6418e413d0cea5f04e` |
| Engine a cíl | Godot 4.7.2 Standard ed1daf0bf, GL Compatibility, Windows Desktop x86-64 |
| Patrik.pck · 114 476 540 B | `86c9b0a6dd16d19ec23bb7de5319379e85ef3d802692b56c97e41965356bc42e` |
| Patrik.exe · 109 127 680 B | `071c3405f8cc8a3741a661d53046ec4f4468771f0f051da880858fa17aab6849` |

Větvení příběhu, hlavní scéna, hlasy, hudba, ID míst, počet objevů i formát uložených cest zůstávají stejné. Dodatečný skript pro fotografování, tabulky, kontrola ukončení testovacího vozidla a dokumentace nemění provozní logiku PCK. Vydání zůstává místní.

## Zjištění, zásahy a opakované zkoušky

| Pozorování a příčina | Oprava | Výsledek nové zkoušky |
|---|---|---|
| Dekorace V5 až V7 dávaly i do ovocných sadů běžné dřeviny. Některé hranice tvoří vícedílné relace. | Sjednocený výřez OSM, ochranná pásma, filtr hlavní i záložní vrstvy, výsadba se stabilním klíčem. | 35 057 jabloní v Žernově a 4 714 v Sýkořicích. Kontroly bodů, otvorů, rozestupů a dvou generování prošly. U čtyř prostorových souborů se shodují SHA-256. |
| Barva potoka na původním rastru nedávala korytu hloubku. Reliéf násypu zvedal proud. | Lokální síť 0,5 m, společný profil vody a pohybu, nová ústí, oddělená hladina, kaskáda pod rozcestím a skalní stupně. | Sestup profilu, okraje buněk, kameny, čitelnost proudu a návaznost na obou koncích zkontrolovány v testech a vybraných záběrech. |
| Krátký běžecký skok mohl překonat úzkou vodu, držený směr po pádu mohl znovu strhnout postavu. | Měřená šířka, kontrola trajektorie a délky držení, návrat na původní stranu s možností ihned se znovu odrazit. | 24 kontrol Tisovky v normálním běhu a znovu při simulované kadenci 20 FPS. Fotosekvence se skutečným vstupem ověřila zem, let nad vodou a přistání bez záchrany. |
| Po změně koryta vedly staré pěší hrany vodou. U nájezdů se lišil povrch mostovky a terénu. | Vyřazeno 9 hran a doplněny čtyři spojky. Sdílený profil podloží, spojitá mostovka a zábradlí. Bezpečné místo pro vystoupení. | Souvislý suchý graf k 272 vstupům. Pěšky tam a zpět přes 3m betonovou lávku i 6,5m most. Lišky přejely silnici 282 oběma směry a šlo sesednout. Boční kolize průchod neutnuly. |
| Staré uložení mohlo ležet v novém kmeni nebo vodě. Uložení během letu by obnovilo mokrý bod. | Výběr suchého místa na stejné straně, korekce kmene, využití platné mostovky a bezpečného bodu odrazu. | Přenos ze skutečného PCK 8.0.2 do konečného 8.1.0, čtyři syntetické pozice, 5 + 16 kontrol. Kmen posun o 0,94 m, voda o 1,90 m, oba mosty do 1 mm. Pět plamenů, dvě vody, vypnuté sledování, režim navigace a úhel kamery zůstaly. Uložení ve vzduchu ověřeno zvlášť. |
| Při importu zvuku se zkrátila smyčka vody přibližně na 1,32 s kvůli měření délky ze stlačených dat. Příliš brzké ukončení testu auta zanechalo aktivní přehrávače. | PCM 24 kHz, konec smyčky v počtu vzorků podle délky zvuku, správný posluchač v obci. Před ukončením testu auta vypnout obsazení a nechat doběhnout zvuk. | V novém PCK mají proud, dopad vody a listí celých 6,5 s. Znovu spuštěné vozidlo prošlo bez původní zprávy o uvolnění. |
| Přímá zkratka při návratu k rozcestí se zastavila u (−151, 167). Také výchozí úhel při fotografování letu překryl Patrika starší korunou. | Pěší trasa vede po kraji silnice přes (−160, 175). Přelet vyfotografován z boku při skutečném ovládání. | Obě cesty do sadů a zpět bez přesunu uvnitř výletu. Záběr z boku má viditelný odraz i dopad. Přímou zkratku jsme neuvolňovali a starý strom může z jednoho směru dál překážet ve výhledu. |

## Provedené kontroly

- Před úpravou proběhlo 21 scén, 61 testů Pythonu a tři sady Node. Na 24 pokusech ve starém světě měl skok po třech snímcích držení dosah přibližně 1,77–2,63 m a při 110 snímcích 3,04–5,12 m podle rozběhu, nastavení a per.
- Po úpravě prošlo všech 68 testů Pythonu a tři sady Node. Celá sada `tools/test_viii.sh` prošla ze zdrojového projektu a znovu nad finálním PCK, v obou případech 23 scén a návratový kód 0. Graf pokryl 900 průchodů v 90 scénách bez vynechané hrany. Hlavní varianta prošla 350 kontrolami, samostatné větve 348 a 342. Pouť peří 101, Duchovní zrak 105, cesty 85, návraty 127, ovladatelnost 52. Zahrnuty jsou obě volby vody, Necach před i po rozhodnutí, jednorázová odměna, tůň, zahrada, kurník a Martin.
- Přístupy k 52 místům a návraty od blízkých cest činily 2 905,91 m s 52 jízdami. Dalších 37 předmětů 722,55 m, hlavní trasa 6 551,99 m bez blokace a labyrint 3 145,41 m. `lany` pokryl 367,47 m včetně souvislého pohybu od cesty k rozcestí, vyhlídce, Jabloni dvou ocasů a Studánce liščích stop, uliček v sadech, kontaktu s kmeny a mostů. Dvě samostatné vycházky přímo k místům fotografií a zpět přidaly 1 178,80 m. Hráč stál na začátku každého výletu u cesty. Trasa používá pohyb těla a kolize, A* pouze navrhuje směr.
- Let používá události klávesnice. Obě místa, oba směry, výchozí rozložení, VI, vlastní Y, šikmý let, pauza, obnova, výška 0,45–0,85 m, bez per a se třemi pery. Při chůzi a předčasném puštění v testovaných variantách došlo k jedné záchraně. Při drženém skoku Patrik přistál přes vodu.
- Pracovní obec, domy (286), V8 (6 655 kontrol), jízda, NPC i editor prošly. Editor bez přepínače 5 kontrol, s přepínačem 65. Ruční jména a data se neměnila. Dvanáct návratů v testu VII drželo 4 240 uzlů. Po návratu do obce zůstala stejná instance, stejný počet skupin stromů, čtyři zvukové zdroje řeky a aktivní posluchač.
- Vykreslené kontroly sektorů pokryly 12 přechodů tam i zpět pěšky a se spřežením. Zkouška přípravy sektorů před i po změně hlásí nula bezpečnostních selhání. Deset kontrol vyhlídek prošlo. Mapa na třech úrovních měla 6, 10 a 14 popisků bez hlášeného překryvu. Na finálním exportu zachyceno 13 pohledů do obcí, atlasu a na mosty včetně ranní mlhy, deště a noci a tři fáze přeletu.

## Výkon

Linux, AMD EPYC 7763, limit dvou CPU, Mesa 25.0.7 llvmpipe LLVM 19.1.7, OpenGL Compatibility 864 × 486, nízká předvolba, počasí 1, zvuk Dummy, bez synchronizace V-Sync. [Úplný přehled](qa/lany/mereni.csv) obsahuje 14 pohledů ve dvou verzích, 3 průjezdy každým směrem, po 12 snímcích. Rozlišuje čas do prvního zobrazení a samostatné další průjezdy. Jde o pohyb kamery nad předem definovanou krátkou trasou. Záznam odrazu v tomto měření má řízenou výšku. Samotný let s fyzikou má vlastní test a snímky.

Při dlouhém běhu ovlivnily časy souběžné testy na CPU. Výchozí běh používal 8.0.2, první srovnání 8.1.0 bylo před opravou zvukové smyčky. Následující [opakování čtyř míst](qa/lany/samostatne.csv) proběhlo samostatně nad oběma finálními PCK bez dalšího běžícího testu. Všechny dvojice v tabulce uvádějí 8.0.2 → 8.1.0. Časy jsou v ms. Paměť je maximum statické alokace Godotu v MiB, volání a uzly jsou maxima z odečtů na konci průjezdu.

| Pohled | První zobrazení | Průměr | P95 | Maximum | FPS | MiB | Volání | Uzly |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Žernovské řady | 22 134 → 28 252 | 284 → 523 | 348 → 609 | 372 → 666 | 3,52 → 1,91 | 1161 → 1210 | 186 → 200 | 32 636 → 36 979 |
| Sýkořický sad | 488 → 692 | 311 → 372 | 413 → 442 | 822 → 489 | 3,22 → 2,69 | 1175 → 1233 | 160 → 163 | 31 870 → 35 946 |
| Kaskáda | 1158 → 2040 | 324 → 365 | 382 → 431 | 386 → 478 | 3,08 → 2,74 | 1188 → 1253 | 335 → 342 | 32 998 → 35 883 |
| Návrat do lesa | 1131 → 1099 | 151 → 145 | 188 → 176 | 206 → 222 | 6,62 → 6,88 | 1196 → 1261 | 225 → 225 | 4560 → 4560 |

První žernovský pohled zahrnuje inicializaci obou obcí. Při tomto průchodu zabral terén 20,00 s, dekorace a příprava scény 4,16 s, sady 0,45 s, voda se zvuky a efekty 0,20 s, okolní dlaždice 0,27 s a aktivace lokálních kolizí 0,008 s. Větší počet korun v žernovském výhledu výrazně zvyšuje čas snímku při vykreslování na procesoru. Návrat do lesa nezvýšil počty vykreslovacích volání a uzlů. Pro další optimalizaci má prioritu cena blízké geometrie, množství buněk v paměti a první tvorba terénu. Při testu přípravy sektorů bez grafiky zůstaly průchody bezpečné, ojedinělé blokace v zatíženém prostředí přetrvávají.

## Meze ověření

- EXE je zkontrolován jako PE32+ x86-64. PCK byl spuštěn v Godotu 4.7.2 na Linuxu. **Nativní běh Windows 10/11, zařízení pro přehrávání zvuku, samostatná GPU ani 1920 × 1080 nebyly k dispozici.** Na běžném PC zbývá provést [ruční ověření](qa/8.0.2/pc.md), poslech včetně pauzy a chůze mezi povrchy a nové měření. Zvuková kontrola se týkala dat, pozic zdrojů, mixu a délky smyček.
- Záběry pokrývají vybrané denní a noční podmínky, déšť a mlhu. Zkoušky nepokrývají každý strom ze všech úhlů ani každou kombinaci počasí, nastavení, přístupů a délky hry. Graf k 272 dveřím ověřuje dostupnost v navigaci. Nedokládá samostatnou fyzickou návštěvu každého domu.
- Vodní shader simuluje lesk, proud a pěnu. Plné zrcadlení okolní scény a volitelný efekt květů v Duchovním zraku nejsou součástí tohoto vydání. Změny lesa, Trosek a Martinova místa se soustředily na materiály, paty zdí a skály. Původní kompozice těchto oblastí zůstala.
- Předchozí protokoly následují beze změny. Jejich kontrolní součty patří k tehdejším balíčkům.

---

# Patrik VIII · Ozvěny krajiny · vydání 8.0.2

| Ověřená část | Hodnota |
|---|---|
| Kód hry a data při sestavení | [`f55e0a9bf359f1fb85e5d712fba8ff8a639c2b5f`](https://github.com/peshakk666/Patrik/commit/f55e0a9bf359f1fb85e5d712fba8ff8a639c2b5f) |
| Godot | 4.7.2 Standard, Compatibility, Windows Desktop x86-64 |
| Patrik.pck · SHA-256 | `d8247bd9c7509cdd0ec39a177d6e9aa739863b436619431d722a1189d5ec4b95` |
| Patrik.exe · SHA-256 | `180cfa09e8087425effe204a78bace28d9485b3e7abcda4fc2c97f9dc783b578` |

Po sestavení se mění dokumentace a pomocný test mimo adresář hry. PCK byl spuštěn v Godotu pod Linuxem. Grafické kontroly proběhly přes Mesa llvmpipe s výstupem 1280 × 720 a zvukovým ovladačem Dummy. Všechny pozice byly syntetické v oddělených profilech.

## Výsledky nad vydávaným PCK

- Úplná sada `VI_PACK="$PWD/build/Patrik.pck" bash tools/test_viii.sh` dokončila 21 scén s návratovým kódem 0. [Výpis kontrol a jednotlivých přístupů](qa/8.0.2/vysledky.txt).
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

[Časy přechodů, zkouška světel, počasí a výhledů](qa/8.0.2/vykon.md) rozlišují průběžné grafické měření a samostatné porovnání 8.0.1 s finálním exportem. V testu přes hranici sektoru klesl medián nejsilnějšího záseku přípravy krajiny z 92,7 na 31,9 ms. Na stejném místě může stále nastat znatelné škubnutí.

Provedený export nedokládá nativní spuštění EXE ve Windows 10 nebo 11. Chybí poslech na skutečném zařízení, měření na samostatné GPU v 1080p a dvě pozorování prvních patnácti minut s lidmi bez nápovědy. [Samostatný kontrolní list](qa/8.0.2/pc.md).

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
