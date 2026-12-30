# Hranice sektorů, světla a vyhlídky

## Co změna udělala při chůzi

Godot 4.7.2, Linux x86-64, virtuální AMD EPYC 7763, limit 2 CPU a 8 GiB. Srovnání původního exportu 8.0.1 a vydávaného 8.0.2 na stejném stroji. V obou případech běžel vedle i regresní test, proto časy zaokrouhlujeme a nepoužíváme je jako záruku. [Naměřené hodnoty](mereni.txt)

`tools/qa_viii/streaming.gd` vede postavu dvanáctkrát přes hranici Z = −96 u ohybu cesty na X = 17,474. Při každém přechodu změří šest volání aktualizace krajiny po deseticentimetrových krocích. Nejdelší volání v každém přechodu určuje špičku.

| Balíček | Medián špiček | Nejdelší volání | Medián celého přechodu |
|---|---:|---:|---:|
| 8.0.1 | 92,7 ms | 153,7 ms | 92,7 ms |
| 8.0.2 | 31,9 ms | 61,9 ms | 78,0 ms |

Dříve při nastavení Nízká vznikaly tři nové sektory současně. Při přechodu do již připraveného sektoru se nyní postupně doplní prstenec ze sedmi na osm a devět dlaždic. Kolize a povrch vznikají společně. Chybějící dlaždice do vzdálenosti 24 m mají přednost. Po každém kroku zůstalo všech devět kontrolních bodů včetně rohů rezervy uvnitř načteného terénu. Při vzdáleném přesunu se okolí přistání vytváří synchronně. Test sleduje pouze dobu přípravy sektorů. Samostatný výpočet ještě může přesáhnout 16,7 ms.

## Kde se tráví čas

Při vývoji jsme změřili i sestavení pěti chybějících sektorů při přechodu od ohně do lesa vynuceném v jediném kroku. Pořadí úseků odpovídá položkám BUILD v záznamu. Zbytek zahrnuje obřadní místa a stavby.

| Návštěva lesa | Terén | Fyzika | Skály | Porost | Zbytek |
|---|---:|---:|---:|---:|---:|
| První | 13,3 | 13,6 | 4,5 | 85,3 | 65,1 |
| Druhá | 15,2 | 17,8 | 1,1 | 93,3 | 78,1 |
| Třetí | 13,9 | 13,3 | 0,9 | 84,4 | 71,0 |

Časy v ms ukazují, proč rozkládáme práci do několika snímků. Vypnutí všech světel hradu ubralo v jednom měření zhruba 28 ms, ale ponechání jediného světla ohně přineslo jen asi 4 ms proti základu. Podobnou změnu mělo vypnutí částic. Světla a částice u ohně jsme nechali zapnuté podle stávajících předvoleb. Nízká již vypíná sluneční stíny. Obě vyhlídky při pevném počasí č. 1 ukazovaly odlišný povrch pod vzdálenými stromy. Při rozhlížení nově přechází podrobná zem ve vzdálený reliéf v pásmu 46 až 91 m od kamery.

## Grafický průzkum před dokončením sadu a úpravou panoramatu

Compatibility, Mesa llvmpipe LLVM 19.1.7, 960 × 540, Nízká, počasí č. 1. Software kreslí na CPU. Výsledky nelze přenášet na grafickou kartu. Program před měřením čeká šest snímků, následuje 32 intervalů na pevném místě. Přechody používají 46 intervalů na úsek, stejný ohyb cesty i směr, pohyb postavy nebo jízdu spřežení. Pozdější opakování přechodů se časově překryla se sestavením hry. Test nezahrnuje studený start počítače.

| Místo nebo úsek | Průměr ms | P95 ms | Maximum ms |
|---|---:|---:|---:|
| Oheň, základ | 144,3 | 182,5 | 190,3 |
| Bez místních světel | 116,2 | 165,2 | 170,5 |
| Pouze světlo ohniště | 140,2 | 184,7 | 192,6 |
| Se stíny slunce | 209,9 | 276,3 | 284,6 |
| Bez částic hradu | 140,7 | 170,8 | 171,1 |
| Oheň, opakování | 149,9 | 187,5 | 189,0 |
| Les, první vstup | 154,0 | 214,6 | 287,6 |
| Les, návrat 1 | 157,6 | 221,5 | 265,2 |
| Les, návrat 2 | 155,1 | 183,5 | 185,0 |
| Pěšky 1 tam | 91,5 | 108,6 | 176,6 |
| Pěšky 1 zpět | 96,7 | 128,8 | 149,7 |
| Lišky 1 tam | 116,5 | 153,6 | 160,9 |
| Lišky 1 zpět | 118,1 | 159,1 | 191,1 |
| Pěšky 2 tam | 91,5 | 128,7 | 162,0 |
| Pěšky 2 zpět | 146,3 | 192,0 | 324,3 |
| Lišky 2 tam | 127,3 | 178,6 | 229,1 |
| Lišky 2 zpět | 165,2 | 228,5 | 247,9 |
| Pěšky 3 tam | 90,7 | 115,9 | 166,6 |
| Pěšky 3 zpět | 82,6 | 103,2 | 117,2 |
| Lišky 3 tam | 124,3 | 212,8 | 280,4 |
| Lišky 3 zpět | 108,6 | 157,0 | 180,3 |

## Opakování měření

Na Linuxu s grafickým ovladačem a Godotem 4.7.2 spusť v kořeni projektu v čistém profilu následující příkazy. První příkaz vytvoří dočasnou složku pro izolovaná data. Pro nezatížené měření zastav další testy a ověř v řádku DISPLAY skutečný adaptér a velikost okna.

```bash
Q=$(mktemp -d)
export XDG_DATA_HOME="$Q/data" XDG_CONFIG_HOME="$Q/config" VI_ISOLATED=yes DEST="$Q"
godot --headless --path game --import
SAMPLES=120 godot --path game --resolution 1920x1080 --audio-driver Dummy --script res://echo/tests/sectors.gd
godot --headless --main-pack "$PWD/build/Patrik.pck" --script "$PWD/tools/qa_viii/streaming.gd"
```

Skutečná grafická karta ani Windows zde nebyly dostupné. Zatížení při 1080p na herním PC zůstává k ověření.
