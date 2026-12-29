# PATRIK, CESTA ZA ELOHIM VII
## LABYRINT VĚDOMÍ

[První kroky a ovládání](START.md) · [Verze VII](docs/Patrik-VII.md) · [Testy](docs/TEST-REPORT.md) · [Ovládání](docs/OVLADANI.md) · [Labyrint](docs/LABYRINT.md) · [Deník](docs/QUESTY.md) · [Licence](docs/ASSETS-LICENSES.md) · [Pět plamenů a dabing](docs/Patrik-V.md) · [Zdroje krajiny](docs/ELOHIM-ZDROJE.md)

Otevřete `game/project.godot` v Godotu **4.7.2 Standard**. Po dokončení importu spusťte projekt F5. Hlavní scéna `res://echo/elohim.tscn` propojuje Trosky, venkovní stezku, obce a jeskyni. Samostatná scéna `world.tscn` zůstává pracovní scénou obcí. Hratelná mapa i hudba jsou součástí projektu. K běžnému hraní není třeba instalovat Python ani kontaktovat mapové služby.

### Co se změnilo

Od ohně na Troskách vedou schody ke dvěma vyhlídkám. V lese navazují na původní Martinův kruh další stezky, skalní věže a hádanka pro sluch i zrak. Poznámky najdete v novém deníku pod Tab. Pod H lze měnit hlavní i druhé klávesy, přepnout běh a zrak nebo obnovit rozložení VI.

[Stáhnout hru pro Windows x64](https://github.com/peshakk666/Patrik/raw/refs/heads/downloads-v7/Patrik-VII-Windows-x64.zip) · [Kontrolní snímky](https://github.com/peshakk666/Patrik/raw/refs/heads/downloads-v7/Patrik-VII-Snimky.zip)

### Sestavení

V kořeni projektu vytvořte adresář `build`. Pro export použijte oficiální šablony odpovídající verzi editoru.

```sh
godot --headless --path game --import
godot --headless --path game --export-release "Windows Desktop" ../build/Patrik.exe
```

Hráči potřebují oba soubory Patrik.exe a Patrik.pck. Přiložte START.md a licence z docs. U přiložené hudby, fotografií, knihy a scénáře ověřte před dalším šířením vlastní práva.

### Úpravy příběhu a dabing

Otevřete `Editor.html` v prohlížeči. Změny vyexportujte do vlastního JSON. Odložte si zálohu. Po instalaci závislostí z requirements.txt spusťte v kořeni projektu následující příkaz.

```sh
python tools/byti.py cesta/k/moje-upravy.json
```

Nástroj zkontroluje vazby, vytvoří data pro hru, hlasový katalog, novou podobu editoru a dabingové listy. Bez argumentu znovu sestaví aktuální scenar/pet/project.json. Výchozí autorská data jsou v souboru scenar/pet/defaults.json. Výstupy patří do nového exportu, starší PCK se sám nezmění. Vlastní hlasové soubory lze také přiřadit v nastavení hry v editoru hlasů.

Pro aktuální hlavní příběh používejte `Dabing-V`. Pracovní podklady jsou v `scenar/pet`. Dokumentace a návody dřívějších verzí v docs, zejména README-III.md, popisují tehdejší ovládání a alternativní začátky. Pro vydání VII platí START.md.

### Vývoj v Gitu

Výchozí větev je `main`. Pro stažení hratelného balíčku na Windows x64 otevřete [vydání na GitHubu](https://github.com/peshakk666/Patrik/releases). Stáhněte soubor `Patrik-VII-Windows-x64.zip` a rozbalte ho celý. Soubory `Patrik.exe` a `Patrik.pck` ponechte ve stejné složce.

Pro práci se zdroji naklonujte tento repozitář a otevřete `game/project.godot`. Součástí vydání VII jsou i data potřebná pro načtení krajiny bez připojení. Pro nové výpravy a úpravy mapy pracujte na samostatné větvi. Před sloučením zkontrolujte `git status` a spusťte na Linuxu `bash tools/test_vii.sh` podle [zprávy o testech](docs/TEST-REPORT.md). Generovaná složka `.godot`, místní uložené pozice a soubory v `build` do repozitáře nepatří. Nově vzniklé soubory mapy přidávejte jednotlivě až po kontrole velikosti, umístění a licence.
