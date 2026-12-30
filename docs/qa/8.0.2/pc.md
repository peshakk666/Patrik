# Kontroly na počítači hráče

Tento list popisuje dosud neprovedenou kontrolu na Windows a pozorování nových hráčů. Výsledky automatizovaných běhů jsou v [protokolu](../../TEST-REPORT.md).

## Čistá instalace na Windows 10 a Windows 11

Pro každou verzi použij nový zkušební účet bez skutečných uložených her. Zapiš sestavení Windows, procesor, GPU, ovladač, škálování, rozlišení, zvukové zařízení a verzi archivu. Ověř ZIP pomocí `Get-FileHash` proti souboru SHA256.txt ve větvi downloads-v802.

1. Rozbal archiv mimo předchozí instalaci a spusť přímo Patrik.exe. Poznamenej čas po ovladatelnou nabídku. Zkontroluj zobrazení diakritiky, hudbu, změnu zaměření přes Alt+Tab a návrat.
2. Vyzkoušej pohyb, otočení a přiblížení kamery, změnu rozlišení okna, pauzu, návrat, uložení a nové spuštění. Zkontroluj i výběr Pokračovat.
3. Přehraj Martinovu ukázku se zapnutou hudbou, bez hudby a s efekty na nule. Ověř, že jsou slyšet dva takty s vynechanou šestou dobou, při ztišení zůstane rytmus čitelný. Při vlastní nahrávce začíná rytmus až po řeči. Přeruš ji a ověř, že se později nespustí opožděný buben.
4. Promluv s Necachem, rozhodni o vodě a vrať se k němu. Na druhém profilu nejdřív rozhodni o vodě. Ulož cestu uprostřed doprovodu. V kurníku porovnej M, kompas a náhled z J. Vypni navigaci pomocí T, ulož a načti.
5. Na čistém profilu spusť VII, vytvoř testovací pozice a otevři je ve VIII. Porovnej polohu, plameny, pera a brašnu. Při závadě uchovej kopii testovací pozice a logu mimo veřejné úložiště.
6. V rozlišení 1920 × 1080 zopakuj kontrolu v [měřicím postupu](vykon.md). Zaznamenej grafický adaptér, předvolbu, obnovovací frekvenci a stav VSync. Srovnej první návštěvu a návrat.

## Patnáct minut bez nápovědy

Dva lidé hrají odděleně na čistém profilu. Jediné zadání je „Začni novou cestu a hraj, jak uznáš za vhodné.“ Během hraní neradit. Zapisuj minutu první akce, první chybný pokus a místo, kde se člověk zastavil. Chybějící krok zůstane prázdný.

| Pozorování | Hráč A | Hráč B |
|---|---|---|
| Najde Jana a osloví ho | | |
| Rozpozná nabídku výpravy | | |
| Potvrdí přijetí | | |
| Otevře první zápis v deníku | | |
| Najde směr k cíli a vyrazí | | |
| Co zkouší ve chvíli nejistoty | | |

Po skončení se zeptej, co podle hráče Patrik hledá a kam by teď šel. Zaznamenej pouze poznatky o ovládání a srozumitelnosti hry.
