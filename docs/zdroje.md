# Geografické podklady

## Identita lokality

| Bod | Šířka N | Délka E | Identifikace |
|---|---:|---:|---|
| Žernov, střed sídla | 50.5567994 | 15.2697390 | Obec RÚIAN 577723, okres Semily |
| Žernov, place=village | 50.5567451 | 15.2696427 | OSM node 1587332436, část obce 196541 |
| Sýkořice, referenční bod sídla | 50.5461111 | 15.2658333 | Část obce Žernov |
| Sýkořice, place=village | 50.5492233 | 15.2663527 | OSM node 1587332417, část obce 196525 |

Referenční body obou publikací pro Sýkořice jsou od sebe přibližně 350 m. Oba leží ve výřezu. V OSM se vyskytuje také samostatný místní název Sýkořice s place=locality. [Žernov v RÚIAN](https://vdp.cuzk.cz/vdp/ruian/obce/577723) · [Žernov, okres Semily](https://cs.wikipedia.org/wiki/Žernov_(okres_Semily)) · [Sýkořice u Žernova](https://cs.wikipedia.org/wiki/Sýkořice_(Žernov)) · [OSM Sýkořice](https://www.openstreetmap.org/node/1587332417)

## Získání a ruční import

Příkaz `python -m tools.generate urls` vytiskne tři úplné adresy pro aktuální konfiguraci. Každou můžete vložit do prohlížeče nebo použít v PowerShellu následující příkazy. Vlastní vstupy lze nasměrovat jinam přes config/world.json. Při výměně za vlastní soubor odstraňte odpovídající starý soubor *.source.json nebo ho aktualizujte s původem a rozsahem importu.

```powershell
$urls = python -m tools.generate urls | ConvertFrom-Json
curl.exe -fL $urls.osm -o data/raw/area.osm
curl.exe -fL $urls.dem -o data/raw/dmr.tif
curl.exe -fL $urls.buildings -o data/raw/buildings.gml
python -m tools.generate generate
```

- **OpenStreetMap** poskytuje XML 0.6 přes map API. Soubor obsahuje uzly, cesty a relace. Přibalený širší výřez pokrývá obdélník 15.25–15.29 E a 50.535–50.565 N. Při vlastním exportu použijte na openstreetmap.org nástroj Export a zahrňte i okraje zájmového území. Úpravy v projektu zahrnují projekci, ořez, klasifikaci povrchů, spojení s výškopisem a procedurální modelování. © OpenStreetMap contributors, ODbL 1.0. [Zdroj a podmínky](https://www.openstreetmap.org/copyright)
- **DMR 5G** poskytuje ImageServer ČÚZK. Funkce exportImage vrací jednopásmový Float32 GeoTIFF, rozlišení zdrojové rastrové služby je 2 m. Požadavek vybere nezabarvené výšky funkcí None. Lze použít i vlastní georeferencovaný výškový GeoTIFF v metrech Bpv s vyplněným horizontálním CRS. Generátor ho převzorkuje do UTM. Nepokryté buňky nebo NoData generaci zastaví. [Metadata služby](https://ags.cuzk.gov.cz/arcgis2/rest/services/dmr5g/ImageServer?f=pjson)
- **INSPIRE Buildings** poskytuje ČÚZK přes WFS 2.0.0, typ bu:Building v GML. Ověřená odpověď uváděla 394 vrácených prvků ze 394 nalezených. Služba sdružuje mimo jiné odkazy ISÚI/RÚIAN a ISKN. Čtyři prvky odpovědi měly pouze bodovou geometrii. Pro hru se použijí dostupné skutečné polygony po přesném ořezu. Ruční GML vyžaduje EPSG:32633 a zobrazený typ prvku. Při nedostupnosti služby lze nastavit sources.buildings na null a použít půdorysy OSM. [GetCapabilities](https://services.cuzk.gov.cz/wfs/inspire-bu-wfs.asp?service=WFS&request=GetCapabilities)
- **ČÚZK, 2026**. Použité úpravy zahrnují převod souřadnic, převzorkování výšek, ořez, extruzi a doplnění odhadnutých částí budov. Rok označuje vydání odpovědi služby. Jednotlivé body výškopisu mohou být starší. [Podmínky prostorových dat ČÚZK](https://cuzk.gov.cz/Predpisy/Podminky-poskytovani-prostor-dat-a-sitovych-sluzeb/Podminky-poskytovani-prostorovych-dat-CUZK.aspx) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)
- ZABAGED se v této verzi nepoužívá. Pro požadované vrstvy jsou implementované a ověřené výše uvedené zdroje.

Adresy konkrétních požadavků a kontrolní součty stažených souborů jsou uloženy u zdrojů a v reportu. Samostatně šířenou odvozenou databázi zahrnující OSM doprovoďte atribucí a podmínkami ODbL.
