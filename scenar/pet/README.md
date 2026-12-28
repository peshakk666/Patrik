# Patrik II • Pět plamenů bytí
## Scénář 2 pro vydání Patrik V

Textovou hru otevři v souboru Patrik_II_Hrat.html. Editor.html používá stejná data. Obě stránky fungují bez serveru. Po uložení projektu z editoru načti svůj JSON při příští návštěvě. Výchozí kopie je defaults.json.

START.md obsahuje původní zadání s předností před staršími technickými poznámkami. V Godotu je už převod implementován. Podrobnosti jsou v docs/Patrik-V.md v plném projektu. Knižní úryvky a odkazy na společné repliky jsou v editoru zamčené. Text společné repliky uprav u jejího prvního výskytu.

Pro práci se zdrojovými daty použij Node 22.12 nebo vyšší a Python 3.11 nebo vyšší. V této složce proveď po záloze project.json a jeho náhradě exportem editoru následující příkazy.

```sh
node export.mjs
python web.py
node test.mjs
node integration.test.mjs
node web.test.mjs
node play.mjs
```

Poslední příkaz je volitelný textový průchod. Ukončíš ho zadáním q. Ukládá se do patrik-save.json. Textová hra v prohlížeči používá úložiště prohlížeče. Hra v Godotu si vede samostatné pozice včetně světa a výbavy.

Při změně obsahu pro 3D hru použij z kořene plného projektu python tools/byti.py cesta/k/projektu.json a znovu vyexportuj hru. Editor ani tyto dvě HTML stránky neupravují již vytvořený EXE nebo PCK. Žádné skutečné nahrávky hlasů nejsou součástí tohoto vydání.
