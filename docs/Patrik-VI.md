# PATRIK, CESTA ZA ELOHIM VI
## Svět za závojem

Když se po pátém plameni vrátíš k prvnímu kameni, posaď se u ohně. Počkej, až se společně objeví pět barev, a prozkoumej svůj první krok. Vzpomínky lze hledat i po epilogu. Žádnou z nich nepotřebuješ k dokončení původní kampaně.

### Instalace a návrat ke starší hře

Na Windows x64 rozbal celý soubor Patrik-VI-Windows-x64.zip. V podsložce Patrik spusť Patrik.exe. Patrik.pck a dokumentaci ponech vedle něj. Rozbaluj do nové složky, aby se nesmíchaly různé exporty. Projekt otevře Godot 4.7.2 Standard. Hlavní scéna zůstává game/echo/elohim.tscn, vykreslování OpenGL Compatibility. Viz také [První kroky](../START.md) a [sestavení](../README.md).

Před prvním spuštěním si pro návrat k verzi V uschovej kopii celé složky %APPDATA%\\Godot\\app_userdata\\Patrik, cesta za Elohim. Původní zdroje a hra jsou v [archivu verze V](https://github.com/peshakk666/Patrik/releases/tag/v5.0.0). Výchozí revize 37226ef9a24089689446720017448f581cae4333 má také samostatný místní kontrolní bod.

VI zachovává identitu aplikace a používá sloty byti2-pout.json a byti2-ohen.json. Při prvním přepsání platného souboru bez vrstvy veil vytvoří kopii s příponou .v5. Pokud se ji nepodaří pořídit, pozici nepřepíše. Současně pokračuje střídání běžné zálohy .bak.json. Při návratu ke staré verzi obnov celou svou kopii při vypnuté hře. Samotná záloha .v5 nezahrnuje nastavení a samostatná data obyvatel.

### Ovládání v kampani

| Vstup | Účinek |
|---|---|
| WASD, Shift | Chůze, běh |
| Prostřední tlačítko a tažení, kolečko | Otáčení a přiblížení |
| E | Nejvhodnější akce podle místa, natočení kamery a cíle. U malých předmětů i klovnutí |
| Shift + E | Všechny možnosti v dosahu, včetně kamene, rozhovorů s Janem a sezení |
| T | Kompas i značka, jen kompas, vše vypnuto. Platí také na spřežení |
| J nebo F2 | Deník, Patrikovo poznání, sledování a omezení pohybu efektů |
| M, Tab, I | Atlas, cíl na mapě, brašna |
| F | Skok. Podržením při pohybu krátký přelet a plachtění |
| X | Hrabání na měkkém povrchu. Každý ze čtyř nálezů lze získat jednou |
| C | Zakokrhání s prodlevou 4,2 s. V okolí skal se zvuk vrací jinak než v lese |
| N | Naslouchání. Zpomalí chůzi a zvýrazní zvuky podle polohy |
| Page Down | Meditace. Ukončí ji pohyb nebo Esc |
| Mezerník pěšky | Od prvního plamene Duchovní zrak. Výchozí režim je držení |
| K, mezerník v sedle | Přivolání lišek či sesednutí po zastavení, brzda |
| Shift + F, Shift + N | V obcích volná kamera a minimapa |
| R u ohně, F5 | Odpočinek u ohně, uložit cestu |
| L venku u Trosek | Přepnutí atmosféry a návrat z ručně zvoleného počasí |
| H, Esc | Nápověda, krok zpět nebo pauza |
| F8 nebo Ctrl + Shift + I | Nástroje pro práci s obyvateli. Při vývoji může F8 zachytit editor Godotu |

### Deník a sledování

V deníku jsou přijaté a rozpracované kapitoly, kapitoly k odevzdání a uzavřené kapitoly. Nabídky se hledají v krajině. To platí i pro vedlejší výpravy a prosby obyvatel. V deníku lze ukončit sledování cíle. Automatická doporučení respektují tuto volbu i po přijetí další kapitoly. Opětovné sledování vyžaduje výslovný výběr. Režim T je samostatný, takže můžeš skrýt navigaci bez ztráty zvoleného cíle. Původní nastavení skryté značky se načte jako „jen kompas“. Mapa zůstává dostupná ve všech režimech.

### Dvě cesty

Původní označení plamenů v kampani a hlasových listech zůstalo zachováno. Druhý název v tabulce je význam získané schopnosti. Příznaky čte hra přímo z byti/state.gd. Historii rozhodnutí ani pořadí hlasových souborů VI nepřepisuje.

| Plamen | Nová zkušenost |
|---|---|
| f1 · Pozorování · Vnímání | Otisky u ohně, brány a kořenů, hlasy u žernovské studny a proměnlivý obraz věže na hladině |
| f2 · Naslouchání · Pochybnost | V klenbě zkus postupně obě vysvětlení. U krystalů zakokrhej a poslouchej. Pak se můžeš Martina zeptat na křemen. V podzemí hledej stín druhé klece |
| f3 · Porozumění · Soucit | Deset osobních vzpomínek duší. O sdílení se žádá. Chesed může chtít prostor a ke své vzpomínce se vrátí až po návštěvě lavičky |
| f4 · Tvoření · Odpovědnost | Stav koryta, lávky, porostu a misky zohledňuje původní rozhodnutí. U odtoku lze dodatečně uvolnit odbočku a sledovat růst devíti výhonků |
| f5 · Přítomnost | Zlatobílé světlo, pět proudů nad ohništěm a nová vzpomínka při meditaci na počátku pouti |

Pouť peří používá počet skutečně získaných per v pilgrimage/journey.gd. První rozšiřuje dosah hrabání ze 3 na 5 metrů. Druhé zesílí volání a prodlouží rezonanci ze 4 na 7 sekund. Třetí zvýší ovladatelnost ve vzduchu a dobu účinku plachtění z 0,99 na 1,58 s od začátku letu. Čtvrté zkrátí dobu potřebnou pro ponoření do meditace z 3,2 na 1,45 s. Skok, krátký přelet, hrabání, klování, sezení a obyčejné naslouchání fungují od začátku.

### Nastavení obrazu a zvuku

V Nastavení vyber Svět za závojem. První stránka mění držení či přepínání, vazbu na mezerník, Y nebo zpětné lomítko, místní čas, kvalitu obrysů, optické nápovědy, hlasitost otisků, sílu magie a výšku skoku. Na druhé stránce jsou vegetace, skály, voda, stíny, počet živočichů, počasí, tráva a mlha. Další volby zahrnující hustotu stromů a dohled jsou v základním nastavení. Změny potvrď tlačítkem Použít a vrátit se. Předvolbu zvol před ručním doladěním.

Přechod zraku trvá přibližně 0,72 s. Lokální zpomalení na 75 % mění běh počasí, drobných živočichů a otisků. Hra nemění globální čas Godotu. Dabing má vlastní cestu. Otisky mají samostatný dozvuk, hudba a prostředí se dočasně ztiší. Při vypnuté optické nápovědě zůstávají prostorové zvuky. Pro citlivost na pohyb a záblesky zapni v deníku omezený pohyb efektů.

### Technické poznámky

- game/veil/rooster_abilities.gd řídí vstupy, zemi a let. Procedurální postoj je v pilgrimage/bird.gd. Hrad používá test pohybu tělesa, obce fyziku CharacterBody3D a podzemí původní průchozí profil chodby.
- game/veil/spiritual_objects.gd obsahuje 11 pevných otisků PLACES. Klíč, oblast, místní X a Z, požadovaný plamen, název a text patří k sobě. Podzemí používá odchylku od středu chodby a hloubku. Uzly se vytvářejí do 40 m, nad 52 m se uvolní. Nálezy FINDS vyžadují odpovídající položku rpg/content.json a podobu v byti/relic.gd.
- game/veil/spiritual_vision.gd, sight.gdshader, seal.gd a echo/spirit.gdshader obsluhují zrak, rozlišení duší a deník. Větve memory.observatory.veil.found, seen, garden a souls uchovávají výsledky. Úroveň schopností se vždy odvodí z původní hry.
- game/echo/woods.gd vytváří 18 variant stromů, shluky podrostu a kolize kmenů v sektorech. Hustota závisí na masce, výšce a místním krytu. MultiMesh a omezení vzdálenosti snižují počet samostatných uzlů. Kmeny a koruny v cestě kameře mají výřez. game/echo/ruins.gd a pilgrimage/cliff.gdshader přidávají klenbu, vrcholové borovice a vrstvy světlého pískovce.
- game/veil/weather_controller.gd a weather.gd propojují 12 ručních stavů s počasím obcí. Příběhový déšť má přednost. Vizuální volba noci nepřetáčí hodiny NPC. Mlha využívá výškové nastavení, lokální poloprůhledné plochy a shader drift. Obloha pracuje s fází měsíce, hvězdami, meteorickým pruhem a mlhovinou. ambient_life.gd udržuje hejno a hmyz jen v okolí hráče.
- Zůstaly původní mapové podklady, budovy, identifikátory a projekt 90 scén. Hlasové listy Dabing-V jsou platné pro těchto 200 hlasových položek včetně rad. Nové krátké texty otisků a doplňkových rozhovorů jsou titulkové. Zdroj zvuků je tools/veil_audio.py. Viz [licence](ELOHIM-ZDROJE.md).

### Opakování testů

Testy s ukládáním vyžadují oddělené profily. V Linuxu vytvoří tools/test_vi.sh dočasný adresář pro každou zkoušku a vypíše cestu k protokolům. Nejprve proveď import podle README. Příklady spusť z kořene repozitáře.

```sh
python -m unittest discover -s tests
(cd scenar/pet && node test.mjs && node integration.test.mjs && node web.test.mjs)
bash tools/test_vi.sh graph veil footpaths passage
BRANCH=1 bash tools/test_vi.sh byti ways fox editor_byti mix smoke patrik glades export_check
VI_PACK="$PWD/build/Patrik.pck" bash tools/test_vi.sh graph veil byti ways mix fox editor_byti export_check
```

Hodnota BRANCH vybírá průchod byti od 0 do 9. Bez souboru z předchozí verze test veil přeskočí dvě kontroly migrace. K jejich zopakování použij pouze výstup testu byti z izolovaného profilu čisté verze V a nastav VI_SYNTHETIC_V na absolutní cestu k takto vytvořenému byti2-pout.json. Nikdy nepoužívej osobní pozici hráče. Snímky vytváří echo/tests/veil_views.gd s proměnnou VI_OUT nastavenou na existující složku, vlastní prázdnou XDG_DATA_HOME a běžícím grafickým serverem.

### Co se skutečně testovalo

Před úpravami prošly graph, byti, ways, editor_byti, mix, fox a export_check. Vznikly dva snímky výchozí hry. Po změnách se zkoušky opakovaly průběžně. Hlavní cestu ověřují tři odlišné testy.

| Zkouška | Výsledek |
|---|---|
| graph, JavaScript | V každé implementaci 900 průchodů, 90 scén a všech 146 statických voleb. Žádná vynechaná hrana. Prošly také integrační a webové testy scénáře. |
| byti | V průběhu implementace prošly varianty 0 až 9 s 328 až 350 kontrolami na variantu. Zahrnují obnovu hry, rady, jeskyni, rozhodnutí u vody i epilog. K přistavení postavy tyto testy používají testovací přesun. |
| footpaths | Čtyři samostatné místní trasy. 37 z 37 příběhových bodů dosaženo v interakční vzdálenosti, 9 547 dílčích kroků, celkem 713,56 m. Od startu přes bránu k Martinovi a krystalům 167,21 m v kuse. Oddělené případy od kamenů 6, 14 a 12, včetně průchodu podzemím. |
| passage --full | Samostatná fyzikální zkouška podél stezky na hlavní výškové mapě urazila 6 551,99 m bez zablokování a ověřila kolizi s ohništěm. |
| veil | 107 kontrol se syntetickou pozicí V. Optika před odemčením a po každém plameni, 40 opakování, zvuk, meditace, deník, navigace, obnova, všechna čtyři naleziště, odmítnutí i sdílení vzpomínky, počasí a zahrada. Výška skoku 0,668 m. Přelet po přímce 3,65 m. |
| ways a fox | 84 kontrol cestovních kamenů, mapy, pozic a brašny. Průchod všech 14 kamenů i návrat. Spřežení, brzda, sesednutí, obnova a tři režimy navigace při jízdě prošly. |
| Další testy | 61 kontrol Pythonu, check_data, smoke (16), patrik (101), glades (52 míst), mix (19), editor_byti, export_check, workshop, exit_test, smoke_editor, smoke_npc, smoke_houses (286 domů) prošly. |

První průchod footpaths zastavil plánovač před Binah. Oprava opakuje výpočet kratších úseků s proměnným odstupem od překážky. Žádný skok rovnou na cíl. Test využívá pouze při zkoušce mřížku pro plánování trasy. Hrdinu pohybuje přes fyziku hry a v jeskyni přes skutečnou funkci chůze. Mezi samostatnými případy založí novou cestu a použije cestovní kámen. Pro vstup do kurníku přehraje syntetickou historii s odemčeným vchodem. Výsledky nejsou záznamem jedné ruční hry od prologu do epilogu.

### Obraz, výkon a omezení

Godot 4.7.2 Standard, Debian 13, AMD EPYC 9V74, limit dvou virtuálních jader a 8 GiB. X11, OpenGL 4.5 Compatibility, Mesa llvmpipe 25.0.7, LLVM 19.1.7. Jde o softwarové vykreslování na procesoru. Na virtuálním displeji nešlo zapnout V-Sync. První čtyři vykreslené snímky nabídky včetně vytvoření scény zabraly 7,95 s. Kontrolní běh vytvořil 16 snímků při 1152 × 648, bez chyb skriptů a shaderů.

| Předvolba v lese | FPS, krátký vzorek 8 snímků | Statická paměť Godotu v MB |
|---|---:|---:|
| Nízká | 1,82 | 298 |
| Střední | 1,19 | 318 |
| Vysoká | 0,33 | 349 |
| Ultra | 0,35 | 384 |

Paměť měří OS.get_static_memory_usage, nepředstavuje celou paměť procesu ani grafické karty. Po načtení obcí dosáhla asi 1 226 MB. Při měření běžely i další testy. Rozdíl mezi dvěma nejvyššími předvolbami je v tomto vzorku neprůkazný. Na výchozí střední kvalitě je vícenásobné vyhlazování vypnuté. Na slabších sestavách začni s nízkou kvalitou a dohledem jednoho sektoru.

- Ve Windows 10/11 zbývá ověřit samotný spustitelný soubor, ovladače grafiky, reálné zvukové zařízení, vícehodinovou hru a 1920 × 1080 na samostatné GPU. Zde nelze potvrdit 60 FPS. Při vynuceném rychlém ukončení přes --quit-after se jednou objevilo varování o neuvolněných instancích. Při standardním zavření přes exit_test se nezopakovalo.
- Mlha, světelné proudy a aura využívají levnější prostorové a obrazové efekty. Tůň mění kreslený odraz věží podle směru pohledu, nepočítá živý odraz celé krajiny. Šev ve skále zvýrazňuje průchod v existujícím terénu. Další síť podzemních tunelů nevznikla.
- Největší změny lesa jsou v sektorech podél cesty a u Trosek. V obcích zůstala původní geometrie i systém stromů. Ověřená cesta ke všem hlavním cílům nezaručuje průchod každou mezerou mimo stezku na všech hustotách. Zvířata a siluety používají krátké místní animace. Přidání trvalé populace divokých zvířat ani plošná přestavba všech fasád nebyly součástí tohoto sestavení.
- Hlasové vzpomínky se zatím čtou s hudebním a prostorovým doprovodem. Hlasové nahrávky pro ně nejsou dodané. Snímky a automatické testy zvuku běžely bez poslechu z fyzických reproduktorů.

### Ověření distribuce

Godot úspěšně vytvořil Windows Desktop x86-64, soubory Patrik.exe a Patrik.pck. Nad sestaveným balíčkem pomocí --main-pack v Linuxu prošly graph, veil včetně migrace V, byti s BRANCH=1 (348 kontrol), ways (84 kontrol), mix, fox včetně tří režimů T, editor_byti a export_check. Poslední zkouška otevřela editor s 88 definicemi a vrátila se do hry. Z jiné pracovní složky se načetla i kompilovaná hlavní scéna a prošlo řádné ukončení. Editor běžící na Windows a integraci s klávesami konkrétního počítače tento postup nepokrývá.
