# Deník poutníka

### První výprava

Oslov Jana u ohně, zeptej se na cestu a přijmi výpravu. Zkontroluj J. Otevři kategorii Jan a vyber úkol. Volba Sledovat úkol zapne trasu. Ukázat na mapě otevře místo i bez změny sledování. Esc vrátí detail. Připomenout rozhovor zobrazí dříve prošlé repliky hlavní kapitoly bez opakování hlasu, předání předmětů nebo volby. Podrobnosti výpravy zpřístupní původní obsah úkolu.

### Jak deník čte postup

- Vlevo jsou kategorie s počty. Všechny aktivní sdružuje rozpracované úkoly i úkoly k odevzdání. Hlavní příběh a Jan ukazují stejnou kampaň. Martin filtruje druhou kapitolu. Dokončené a nesplněné mají vlastní historii. Jedna kapitola může patřit do několika filtrů.
- Uprostřed je výběr. Detail obsahuje dostupné údaje o zadavateli, místě, cíli, rozhodnutích, příběhových předmětech a odměně. Plný přepis podporuje hlavní scénář. U per se připomíná známá část cesty. Další úkoly používají své původní podrobnosti. Úkoly konkrétních obyvatel se načítají s obcemi.
- Nabídky zůstávají u postav. Stav available ani dosud nepřijatý prolog se v deníku nevypisují. Značka cíle a sledování se mění podle skutečného stavu. T mění jen rozsah navigace. Přestat sledovat ruší zvolenou trasu. Tyto volby přežijí načtení.
- Schopnosti čtou deset tělesných akcí, pět plamenů a čtyři pera. Získaná pera a plameny jsou samostatné. Změny světa poznáš také podle pěti světel na nádvoří. V Poznání najdeš poznámky z průzkumu, v Duších známé svědky a dostupné vzpomínky.

### Pro editora

Vstupní předlohou kampaně jsou soubory v scenar/pet. Postup publikování je v [Patrik-V.md](Patrik-V.md). V VII se nemění ID, pořadí vyhodnocení, znění replik ani požadavky dabingu. Nevytvářej druhý záznam úkolu pro odbočku v labyrintu.

- `byti/state.gd` zůstává autoritou pro kapitoly Q0 až Q6. `pilgrimage/journey.gd` spravuje pera. `labyrinth/logbook.gd` čte i povolené vedlejší výpravy, definice RPG, výpravy u ohně a úkoly obyvatel. Minulost hlavních scén přehrává na dočasném stavu z historie voleb. Při nové kapitole rozšiř mapování předmětů a zkontroluj indexy odměn.
- `labyrinth/menu.gd` skládá pohled, neuděluje odměny. `byti/controller.gd` rozhoduje o interakcích se skutečnými objekty podle polohy, směru a kontextu. N předsune další volbu. E spustí právě vybranou akci.
- `pilgrimage/tracker.gd` zajišťuje sledování. Rozlišuj automatický návrh a výslovný výběr. Aktivní navigace neobchází cestovní kameny. Úsek přes rozhraní oblastí míří nejprve k průchodu, podzemí má samostatnou polohu.
