# Jabloňové lány · průvodce podklady a testy 8.1.1

[Mapa se dvěma pěšími trasami](Kde-jsou-sady.jpg) • [Žernov shora](zernov.png) • [Sýkořice shora](sykorice.png) • [Plochy po parcelách](sady.csv)

Sever je nahoře. Oranžové čáry na mapě procházek kopírují záznamy pohybu z `tools/qa_viii/trasa.gd` zjednodušené na 1 m. Délka tam i zpět je 590 m ze Žernova a 589 m od rozcestí v Sýkořicích. Výřez je soustředěný na sady. Ve hře otevři M a zapni Průzkum. Na samostatných kontrolních pohledech značí světlá linka okraj sadu, oranžová vnitřní výřez a tmavé body skutečnou výsadbu hry.

|Skupina|Plocha sadů v ořezu|Po ochranných pásmech|Vyřazeno včetně okrajů|Původní stromy|Z toho jabloně|Nové jabloně|
|---|---:|---:|---:|---:|---:|---:|
|Žernov (0)|944 469 m²|887 718 m²|56 751 m²|2 683|1|35 057|
|Sýkořice (1)|173 335 m²|162 762 m²|10 573 m²|472|0|4 714|

Jde o modelovou výsadbu na doložených plochách OSM. Počty nevyjadřují skutečné stromy v přírodě. Původní počty jsou z aktivní kombinace V5–V7 uvnitř polygonů. Zvláštní příběhové objekty se počítají odděleně. Součet v tabulce používá plochy zaokrouhlené po parcelách. Poslední vyloučení bodů podle rastrových pěšin a mezery mezi řadami nemění sloupec plochy. Dva okrajové zbytky 75 a 106 m² v Žernově nemají po odečtu žádnou výsadbu.

## Od podkladů k mapě

1. Výřez `data/raw/area.osm` zpracuje `tools.vectors.osm`. Souřadnice UTM 33N v metrech přecházejí na X = E − 519000 a Z = 5599950 − N. Místní rozsah je ±900 a ±1350 m. Osa Z míří k jihu. Do souřadnic velkého světa se přičte pouze jednou ORIGIN (2644, −3864).
2. Vnější administrativní linie se uzavírají okrajem mapy. Výběr používá část, v níž leží oba uzly obcí. Rozdělení do dvou skupin v tabulce je podle bližšího mapového bodu obce. Přesná katastrální hranice mezi nimi není doložena. Výběr `landuse=orchard` zahrnuje relace 4450086 a 4450164 včetně dvou otvorů. Zpracování odstraňuje průniky, přiděluje stabilní klíč OSM s číslem části a ponechává 20 osázených ploch.
3. Směr řad vychází z tvaru plochy a výškového profilu. U velkých ploch je rozteč řad 5,90 m a stromů 4,25 m. Staré sady a menší plochy mají 6,85 a 5,05 m. Drobná odchylka závisí na ID plochy. Ochranná pásma zahrnují okraje 2,12 nebo 2,55 m, šířku silnice s rezervou 2,35 m, navazující pěší síť 1,55 m, dveře 4 m, budovy 3,2 m, ploty 2 m, vodu 5 m a body úkolů 10 m. Generátor odečítá jiné mapované využití půdy a filtruje i pěšiny v původní masce.
4. Výchozí vegetace i záložní vrstva mají vlastní seznam potlačených instancí. V žádné z nich se uvnitř osázených polygonů nenašel po filtraci obecný strom. Každá ze čtyř variant má tři úrovně podrobnosti. Vzdálená výsadba je rozdělena do buněk po 36 m. V okolí Patrika tyto buňky nahradí dvanáct opakovaně používaných MultiMeshů. Výběr se mění při přechodu mezi políčky o straně 3 m a při změně grafické kvality. Vzdálenost ovlivňuje vykreslování, kmeny využívají stávající lokální kolize. Při překrytí Patrika se část koruny vykreslí s průhledem.
5. Úseky Tisovky w319241457, w195420742 a w195420739 jsou oddělené silničními propustky w195420740 a w195420741. Pod mosty jsou samostatné místní úpravy po 23 m na obě strany toku w314976131 a w319241520. Povrch se zpřesňuje na 0,5 m tam, kde to vyžaduje koryto a příjezdy. Mimo úpravy zůstává síť 2 m. Drobná voda v zahradě a brod u tůně zachovávají zvláštní průchodnost.
6. Mezi zastávkami n5076883584 a n5076883586 leží rozcestí na silnici 2825 (w26333639) v blízkosti propustku w195420741. Kaskáda pod rozcestím je herní vodopád využívající rozdíl výšek mezi vyústěním a tůní. Dno propustků, tři stupně od 317,12 do 311,16 m, rozšíření tůně a kameny jsou autorské. Sestup profilu proudnice je kontrolován automaticky. Voda pod vozovkou je řešena ústími s navazujícím profilem. Střed pod násypem je skrytý.
7. Středy míst pro přelet jsou (107,16 / −469,77) a (−130,16 / 187,80). V obou případech je hladina široká 2,74 m. Bod, z něhož se startovalo při měření, je 1,76 m od osy. Záchrana používá stranu odrazu. Při načtení staré pozice v korytě určí břeh znaménko polohy vůči normále toku.

## Reprodukce

Spouštěj z kořene repozitáře. Pro novou generaci je potřeba uložený výřez OSM, mapa obcí v game/generated, vrstvy V4–V7, graf obyvatel a závislosti z requirements.txt. Hraní načítá připravený balík offline. Pro kreslení přehledu potřebuješ systémové písmo DejaVu. Testy používají výhradně oddělené profily.

```bash
python -m tools.lany
python -m tools.brook_audio
python tools/qa_viii/mapa_sadu.py
python -m unittest discover -s tests
(cd scenar/pet && node test.mjs && node integration.test.mjs && node web.test.mjs)
godot --headless --path game --import
bash tools/test_viii.sh
BRANCH=1 bash tools/test_viii.sh byti
BRANCH=2 bash tools/test_viii.sh byti
mkdir -p build/8.1.1
godot --headless --path game --export-release "Windows Desktop" "$PWD/build/8.1.1/Patrik.exe"
pack="$PWD/build/8.1.1/Patrik.pck"
VI_PACK="$pack" bash tools/test_viii.sh
WRITE_MODE=write8 READ_MODE=read81 MIGRATION_SCRIPT=lany_migrate bash tools/qa_viii/migrate.sh build/Patrik.pck "$pack"
```

Poslední příkaz předpokládá, že build/Patrik.pck je původní 8.0.2. Pro snímky použij skutečně běžící grafické prostředí. Každé porovnání spusť dvakrát s jiným PCK, prázdným profilem a výstupem. `lany.gd` zaznamenává pohyb kamery. Fyziku samostatně prověřují `trasa.gd`, `tisovka.gd`, `prelet.gd` a `lany.gd` v game/echo/tests.

```bash
export VI_ISOLATED=yes XDG_DATA_HOME="$(mktemp -d)" DEST="$(mktemp -d)"
godot --headless --main-pack "$pack" --script "$PWD/tools/qa_viii/trasa.gd"
godot --audio-driver Dummy --resolution 864x486 --main-pack "$pack" --script "$PWD/tools/qa_viii/lany.gd" >"$DEST/log"
godot --audio-driver Dummy --fixed-fps 30 --resolution 1280x720 --main-pack "$pack" --script "$PWD/tools/qa_viii/sady.gd"
godot --audio-driver Dummy --fixed-fps 15 --resolution 1280x720 --main-pack "$pack" --script "$PWD/tools/qa_viii/prelet.gd"
```

Příkaz `python tools/qa_viii/lany_report.py pred/log po/log mereni.csv` zpracuje dvojici protokolů. [Úplný průchod](mereni.csv) zachovává všechny časy včetně souběžné zátěže. [Samostatné měření](samostatne.csv) používá výběr radky, stary_sad, kaskada, les ze stejné smyčky bez dalších herních testů. [Zpráva o ověření](../../TEST-REPORT.md) obsahuje omezení.

## Zkouška výkonu a kontrola výsadby v 8.1.1

Ve Windows rozbal celý balíček hry a spusť `Test-vykonu\Spustit.cmd`. Návod je v [NAVOD.txt](../../../tools/qa_viii/Test-vykonu/NAVOD.txt). První dvě volby sledují pohyb kamery na čtyřech místech. Třetí při nehybné kameře střídá pohledy se sadem a bez sadu. Před spuštěním zavři ostatní náročné programy. Pro porovnání použij stejné rozlišení, předvolbu i počítač.

V Linuxu spusť následující příkazy z kořene projektu v grafickém prostředí s plochou alespoň 1920 × 1080. Proměnná `pack` má obsahovat absolutní cestu k měřenému PCK. Každý průchod potřebuje nový testovací profil. Měření nesmí běžet současně s jiným testem.

```bash
export VI_ISOLATED=yes XDG_DATA_HOME="$(mktemp -d /tmp/patrik.XXXXXXXX)"
export XDG_CONFIG_HOME="$XDG_DATA_HOME/config" XDG_CACHE_HOME="$XDG_DATA_HOME/cache"
export DEST="$(mktemp -d)" BENCH_QUALITY=0 BENCH_FRAMES=5
godot --resolution 1920x1080 --position 0,0 --disable-vsync --audio-driver Dummy \
  --rendering-method gl_compatibility --main-pack "$pack" \
  --script "$PWD/tools/qa_viii/Test-vykonu/mereni.gd" >"$DEST/run.log" 2>&1
cat "$DEST/mereni.csv"
```

Hodnota `BENCH_QUALITY=1` měří střední kvalitu. V jednom místě se pořídí šest sérií po `BENCH_FRAMES` snímcích. Pro delší test na herní grafické kartě nastav 30. Po načtení scény se nejdřív ověřuje velikost skutečného snímku. Výstup se zapisuje do `DEST`. Snímek nízkého rozlišení v JPG slouží pouze ke kontrole kamery. Přehled provedených měření je v [protokolu](../../TEST-REPORT.md).

Pro kontrolu geometrie spusť s novým izolovaným profilem také následující příkaz. Porovnej řádek `TERRAIN` mezi balíčky 8.1.0 a 8.1.1 na stejném rendereru. Zahrnuje síť a pořadí vegetace. V režimu bez grafiky se kontrola matic MultiMesh vynechává.

```bash
export XDG_DATA_HOME="$(mktemp -d /tmp/patrik.XXXXXXXX)" VI_ISOLATED=yes
godot --audio-driver Dummy --resolution 480x270 --rendering-method gl_compatibility \
  --main-pack "$pack" --script "$PWD/tools/qa_viii/sady_kontrola.gd"
```
