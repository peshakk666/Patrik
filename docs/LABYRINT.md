# Martinův labyrint a Trosky

### Cesta mezi kameny

Od druhé brány pokračuj na sever. Tam, kde mezi dvěma kameny visí první růžové pruhy, se cesta větví. Stuhy vedou po stezkách, jejichž konce zpočátku na mapě neuvidíš. Brána zapomnění je viditelná už před návštěvou. Zastav se u značky a stiskni E. Při více možnostech zvol správnou akci pomocí N. Objevená místa se při přiblížení objeví na mapě a v Poznání → Výpravy ve skalách.

| Místo | X, Z od ohně v metrech | Co hledat |
|---|---|---|
| Brána zapomnění | −40, −81 | Vstup do lesa a rozcestí |
| Údolí stínů | −109, −165 | Modré světlo v dolíku a severní východ |
| Myší průchod | −179, −201 | Sevřené stěny a zaklíněný balvan |
| Les kamenných věží | −277, −237 | Znamení na kameni, odbočka k jeskyni |
| Zahrada ztracených duší | −364, −153 | Místo mezi dvěma postavami a západní východ |
| Katedrála ozvěn | −204, −123 | Tři tóny a jejich protějšky ve světle |
| Vyhlídka bezmeznosti | −136, −61 | Schody na skalní ochoz a pohled ke hradu |
| Jeskyně posledního tónu | −325, −324 | Kapky vody a otázka po posledním tónu |
| Martinův kruh ticha | −72, −98 | Martin, ladička, přístřešek a cesta za kruhem |

Od brány lze pokračovat přímo do kruhu. Návštěva kruhu otevře zkratku do údolí. Stejná cesta je dostupná s druhým plamenem i při obnově staršího postupu. Katedrála umí přehrát sled tónů znovu. Volba v jeskyni se dá zopakovat bez postihu. Nápovědu obsahuje záznam Katedrály. Tato odbočka nevyžaduje sluch ani další plamen. Jeskyně posledního tónu je součástí venkovního skalního města. Do Platónova kurníku se nadále vstupuje jeho vlastním vchodem.

### Co vychází z mapy

Základem je původní terén v game/echo/map se vzorkem po 3 m, souřadnicemi UTM 33N a lokálním počátkem 516356 E, 5596086 N. V Godotu míří +X na východ a −Z na sever. Výšky hradu se níže měří od herního nádvoří. Data obcí ani původní geometrii trasy není nutné přegenerovat. Martinův labyrint s půdorysem přibližně 410 × 310 m je autorská krajina zasazená do tohoto podkladu. Tato jména a útvary nevydáváme za geodetická data.

### Stavba hradu

Při pohledu od severu leží nižší Baba vpravo a Panna vlevo. Z původních bodů mapy vychází Baba na (−39,13, +28,38), Panna na (+60,76, +24,99). Jejich vodorovná vzdálenost je přibližně 99,95 m. První brána je u (+22, −16), druhá u (−11, −10). Projdi prvním nádvořím kolem zbytků zdiva, druhou branou k ohni a na každou stranu vyzkoušej jiné schodiště. Uprostřed každé vyhlídky použij E pro panoráma a Esc pro návrat. Pokud u ohně hledáš Svatého kohouta místo Jana, procházej cíle pomocí N.

| Herní odhad | Baba | Panna |
|---|---:|---:|
| Výška jádra skal od nádvoří | 31 m | 47 m |
| Půdorys jádra věže | 13,4 × 8,9 m | 8,9 × 8,9 m |
| Výška zdiva nad patou věže přibližně | 12 m | 15,5 m |
| Výška přístupného ochozu | 42 m | 23,2 m |

Aehrenthálská vyhlídka leží ve výšce +23,2 m vůči nádvoří. Na vrchol samotné Panny se odtud nevystupuje. Přímé schody široké 2,36 m, rozšířená mezipatra, šířka ochozů, zkrácený přístup a sklony ramen slouží herní velikosti Patrika a čitelnosti kamery. Výšková funkce interpoluje sklon pod stupni. Při chůzi zachytí okraj příliš prudký rozdíl výšek. Zábradlí a jednotlivé stojky jsou vizuální detaily. Rozestupy otvorů, počet stupňů, poloha zbytků purkrabství i paláce jsou výtvarnou aproximací. Oheň, světelné kruhy a krystaly jsou fikce.

Při srovnání s fotografiemi NPÚ sleduj hlavně asymetrii siluety, vysokou štíhlou Pannu, přimknutí nižší Baby ke skále a vzájemný pohled z vyhlídek. Novodobé kovové konstrukce, členění zdiva a vyhlídkové lávky jsou ve hře jednodušší. Přesná rekonstrukce každého otvoru by vyžadovala zaměření. Odkazy jsou v [přehledu zdrojů](ASSETS-LICENSES.md).

### Pro další vývoj

- V labyrinth/maze.gd definuje P místa, TRACKS průchody a NAMES s LORE názvy a zápisy. Index musí zůstat stálý. Záznamy stone_0 až stone_8, ribbon a cadence využívají stávající část observatory. Při rozšíření přidej bod na konec a doplň obousměrný test průchodnosti.
- Z 26 sdílených forem v stacks.gd slouží dvě pro těsné průchody a překryvy. Řezy po obvodu vytvářejí pukliny a převisy. Statické kolize skal na vrstvě 4 používají tatáž data jako viditelná síť. Martinův původní kruh používá vlastní starší geometrii se sdíleným novým materiálem.
- Základních 255 věží se přiděluje sektorům o straně 96 m. Zvlášť jsou sestavena rozcestí, malá místa a scénické detaily. Volná pásma kolem tras kontrolují skály i lesní porost. Vyšší dohlednost zvyšuje nároky na konstrukci sektorů.
- V castle.gd jsou trasy BABA a EAST, plošiny, osvětlení, průhled zdivem a obnova uvázlé pozice. Foothills doplňuje v panoramatu zjednodušený reliéf po 12 m a vzdálené koruny. Pozadí nemá kolize. Daleké vrstvy za reliéfem jsou kreslené shaderem.

### Ozvěny krajiny

Za Bránou zapomnění najdeš dvě krátké odbočky. Z Údolí stínů vystup na **Mechový práh** a z Lesa kamenných věží dojdi k **Oknu do borovic**. Na konci se zastav pomocí E. Cestou zpátky se drž růžových stuh. Záznam odemkne popisek v Atlasu. Do Jeskyně posledního tónu vedou skleněné kapky. Není to vchod do Platónova kurníku. Vrať se k Martinovi, až v jeskyni zahraješ pořadí z Katedrály ozvěn.

Prvních devět míst má stále stejné indexy. Odbočky mají vlastní zápisy `spur_0` a `spur_1`, trasy 12 a 13. Nové vrstvení a výkroje vrcholů v `stacks.gd` vstupují do stejné geometrie pro vykreslování a kolize. Dlažba, překlady, ostění a další drobná výzdoba hradu jsou v `court.gd`. Průchozí profil schodů vychází z původních drah BABA a EAST.
