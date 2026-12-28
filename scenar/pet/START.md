## Hratelná verze • Pět plamenů bytí

Otevři Patrik_II_Hrat.html v prohlížeči. Hra obsahuje hlavní příběh v textové podobě. Uložení je místní pro daný prohlížeč a adresu souboru. Při blokování úložiště se zobrazí upozornění.

Jedinou hlavní linkou je nová verze Pěti plamenů. Záznam ref v quest.json odkazuje na společnou repliku. Při importu ji načti přes resolveLine z engine.mjs. Společné pasáže scén 31–34, 50–51 a 79–80 používají ID z první varianty. Dabing má 200 položek včetně pěti rad. U starých projektů se pro tyto pasáže použijí cesty z první varianty. Případné odlišné nahrávky dalších variant zůstanou v původním projektu.

Při návratu ke stejné scéně zůstávají volby, ale pole lines je prázdné. Zobrazení view a screen je pouze pro čtení. Zvuk spouštěj při skutečné změně hlavní scény, nikdy při překreslení ani při aktualizaci vedlejšího úkolu. Radu lze vyžádat opakovaně. Janova úvodní věta se v závěru vrací v Patrikově podání.

Po úpravách dat spusť node export.mjs, python3 web.py, node test.mjs, node integration.test.mjs a node web.test.mjs. Poslední test simuluje rozhraní bez prohlížeče.

# Patrik II | Pět plamenů bytí • verze 2

Otevři Editor.html v prohlížeči. Obsahuje výchozí data. Při další práci načti naposledy exportovaný project.json. Po změně stáhni JSON, zazálohuj původní konfiguraci a nahraď soubor ve složce. Po změně dialogů v budoucnu aktualizuj i datovou kopii v Editor.html. Zdroj hry zde není přiložen.

## Zadání pro Codex

Přečti START.md, ZADANI_PRO_CODEX.md a INTEGRACE.md. Nová pravidla v START.md mají přednost. Projdi místní pravidla a najdi reálné assety, NPC, objekty, deník a ukládání. Napoj runtime.mjs a project.json, případně přenes kontrakt a testy do jazyka hry. Zachovej všech 90 scén, texty a ID. Jan a Honza označují jedinou postavu npc.jan. Nesmí existovat druhá nezávislá cesta k přijetí ani přes staré skripty. Ověř v mapě příslušnost objektů, jejich dostupnost a správné nahrávky. Neaktivuj žádnou šablonu bez obsahu schváleného autorem.

    node test.mjs
    node integration.test.mjs
    node --input-type=module -e "import {create} from './runtime.mjs'; create()"
    node play.mjs

Poslední příkaz spouští původní textový průchod hlavní linkou. Nová vrstva má samostatné rozhraní v runtime.mjs. Test vedlejší linie používá dočasnou konfiguraci tří ukázkových úkolů, vždy nad výchozím projektem. Po úpravě projektu používej pro tento test původní kopii. Vyžaduje Node 22.12 nebo novější.

## Rozhraní pro hru

    import {create} from './runtime.mjs'
    const api = create()
    let state = api.start()
    const ui = api.screen(state)
    const result = api.apply(state, {
      id: 'ohen.intro/talk', revision: ui.revision,
      place: 'trosky.fire', target: 'npc.jan', type: 'choice'
    })
    state = result.state
    const saved = api.encode(state)
    state = api.decode(saved)

Příklad předpokládá výchozí vazby. Předávej ID skutečného cíle a místa z události ve světě. Nepředávej slepě nabídnutou akci. Místo, dosah, souhlas, déšť, pohyb a dokončení animace ověřuje adaptér hry. Kontroluj typ události, ID a revizi. Při změně revize obnov UI, při načtení zahoď staré callbacky. Zabraň dvěma současným zápisům. Pouze apply smí posunout stav. Všechny odměny a výsledný stav ulož společně v jedné transakci. completed uvádí právě uzavřené úkoly. Po obnovení načti world a flags bez opětovného udělení odměn. Přehled příznaků je v quest.json u každé akce v add. Pole when se vyhodnocují současně.

screen vrací journal, očekávanou place a anchor hlavní scény, její lines s audio a společnou nabídku choices. Při rozhovoru nejprve filtruj podle reálného místa, postavy a typu. Nedávej hráči všechny akce naráz. Při přechodu na vzdálenou scénu zobraz jen cíl v deníku. Dialog spusť teprve na místě. Akce hint je nově fyzicky u Jana u ohně. resume obnoví cíl. Nápověda uprostřed scény nesmí předběhnout odevzdání. Při visiting nevykresluj původní repliky. Q0 je úvod, Q1–Q5 jsou plameny, Q6 epilog. Stav turnin značí návrat, active rozpracování, available nabídku, locked skrytý úkol a done uzavření. Epilog nezablokuje aktivní ani nové vedlejší úkoly. V režimu world.free nespouštěj závěrečnou repliku znovu po každé vedlejší akci.

## Obsah editoru

bindings mapuje logické klíče na ID v herním projektu. V editoru vyber scénu a zvlášť cíl každé volby. Pro nové objekty doplň další logické klíče v project.json a načti ho do editoru. Místo scény se mapuje přes globální klíč oblasti. Čísla scén souhlasí s PDF. ID hlasů jsou společná s dabing.csv. Cesty vo/ jsou plánované, při chybějícím zvuku použij titulky. Při změně scény nebo objektu ověř, že postava nezmizí před potvrzením. Například kontakt s Ornithus ve scéně 48 musí fungovat uvnitř kurníku. Vzpomínka ve scéně 80 nevyžaduje její přítomnost.

Vedlejší úkoly jsou lineární. Každý vyžaduje stálé ID, skutečné ID zadavatele a lokace a aspoň jeden krok. Každý krok má label, místo place a cíl target. Herní signál nese type side a unikátní ID S01/-1 pro přijetí, S01/0 pro první krok, dále index kroku a po posledním kroku počet kroků pro odevzdání u původního zadavatele. Přijímej pouze signál skutečně splněného cíle. Přiděl odměnu jednou podle completed. Side používá přímo fyzická ID. V režimu after uveď všechna povinná dokončená ID Q0–Q6 nebo dřívější aktivní S úkoly. Pouze výslovně vybrané anytime jsou dostupné i před prologem. Nevytvářej vedlejší úkol pro každého aktéra příběhu. Martin, Ornithus a sad jsou navazující části hlavní linie.

Formát v2 umí načíst v1 z tohoto balíčku. Při změně pořadí již hraných kroků, odebrání aktivního úkolu nebo změně ID proveď verzovanou migraci nad kopií. Před nasazením spusť celé testy včetně vypnutí a načtení hry. Neupravuj originál starého savu.
