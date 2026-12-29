# PATRIK, CESTA ZA ELOHIM VI
## SVĚT ZA ZÁVOJEM

[První kroky a ovládání](START.md) · [Novinky, testy a omezení VI](docs/Patrik-VI.md) · [Pět plamenů a dabing](docs/Patrik-V.md) · [Zdroje krajiny](docs/ELOHIM-ZDROJE.md)

Otevřete `game/project.godot` v Godotu **4.7.2 Standard**. Po dokončení importu spusťte projekt F5. Hlavní scéna `res://echo/elohim.tscn` propojuje Trosky, venkovní stezku, obce a jeskyni. Samostatná scéna `world.tscn` zůstává pracovní scénou obcí. Hratelná mapa i hudba jsou součástí projektu. K běžnému hraní není třeba instalovat Python ani kontaktovat mapové služby.

### Co se změnilo

Po prvním plameni se vraťte k ohni a podržte mezerník. Uvidíte, kdo si k němu sedal před vámi. V deníku najdete Patrikovo poznání. Nové schopnosti fungují ve stejné kampani jako Pět plamenů a Pouť peří. Po pátém plameni se u svého prvního kroku zkuste na chvíli posadit klávesou Page Down.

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

Pro aktuální hlavní příběh používejte `Dabing-V`. Pracovní podklady jsou v `scenar/pet`. Dokumentace a návody dřívějších verzí v docs, zejména README-III.md, popisují tehdejší ovládání a alternativní začátky. Pro vydání VI platí START.md.

### Vývoj v Gitu

Výchozí větev je `main`. Pro stažení hratelného balíčku na Windows x64 otevřete [vydání na GitHubu](https://github.com/peshakk666/Patrik/releases). Stáhněte soubor `Patrik-VI-Windows-x64.zip` a rozbalte ho celý. Soubory `Patrik.exe` a `Patrik.pck` ponechte ve stejné složce.

Pro práci se zdroji naklonujte tento repozitář a otevřete `game/project.godot`. Součástí vydání VI jsou i data potřebná pro načtení krajiny bez připojení. Pro nové výpravy a úpravy mapy pracujte na samostatné větvi. Před sloučením zkontrolujte `git status` a spusťte [testy scénáře](docs/Patrik-V.md). Generovaná složka `.godot`, místní uložené pozice a soubory v `build` do repozitáře nepatří. Nově vzniklé soubory mapy přidávejte jednotlivě až po kontrole velikosti, umístění a licence.
