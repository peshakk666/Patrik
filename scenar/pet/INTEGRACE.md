# Napojení na hru

## Rozhraní
Referenční modul používá čisté přechody. Stav ukládej do vlastního prostoru hry pod klíčem patrik.fiveFlames. Verze 1 má stabilní identitu scény a volby v jejím kontextu. Vyhodnocení probíhá při události, nikdy každý snímek.

    import {initial, view, step, save, restore} from './engine.mjs';
    let state = initial();
    const ui = view(state);
    // Po ověření skutečné polohy, NPC a dokončení interakce
    state = step(state, 'talk', 'trosky.fire', ui.revision);
    const payload = save(state);
    state = restore(payload);

view vrací očekávanou lokaci place, node, lines, goal, choices, flames, world, revision a complete. Vykresluj jen vrácené volby. Podmínky when v JSON se musí splnit všechny najednou. ! neguje příznak, all znamená současně matter, silence a free. add vytváří trvalé příznaky. V každém stavu vyhodnoť nově dostupné možnosti. complete nastane až po welcome.

step ověřuje očekávané místo zdrojové scény, revizi a platnost ID. Fyzickou polohu musí ověřit hostitelská hra. Cílová scéna v jiné oblasti je zatím jen cíl v deníku. Dialog spusť až po příchodu. Po načtení odpoj stará tlačítka a časovače, znovu načti revizi. Nelze použít starou revizi jako trvalý identifikátor. Ukládají se volby, přerušení meditace a dokončené odbočky pro radu se při uložení zkrátí. Neměň historii ručně.

Při opuštění nehotové výpravy zobraz u Jana volbu hint. Je to navigační požadavek z původní scény. Při odchodu do ohně proveď hint ještě v původní oblasti, případně obnov tento kontext jako logický při příchodu k Janovi. Během visiting je node původní, vykresluj pouze lines a choices z view. resume vrátí stejný cíl bez duplikace odměn. Vyšší prioritu má řádné odevzdání, pokud cílem už je oheň.

## Scény a podmínky
| Místo | Událost v mapě | Stav po akci |
|---|---|---|
| trosky.fire | Interakce s Janem, potvrzení accept1 až accept5 | q1 až q5, vždy po předchozím plameni |
| zernov.pond | Binah, vrba, tři označené pohledy | scope, now, past, light. Po odložení odemkni jednu ze tří vzpomínek |
| skaly.kruh | Martin, hřeben, oltář, průchod a vrchol | jedna dokončená cesta stačí, tři vyvolají tanec, puklina uzavře návštěvu |
| skaly.kurnik | Přepážka, lampa, stěna, práh | gate otevírá vstup, proof uvolní východ. outside a stay se vzájemně vylučují |
| sykorice.sad | Stromy, práh, náhon, postavy a přístřešek | bank, drain, talk v libovolném pořadí, jedna dohoda, déšť a oprava |
| trosky.fire | Volba vlastní identity, ticho, jadérko a kámen | f5 před epilogem, witness po závěrečné replice |

Při příchodu do skály před q2 je Martin volně přístupný pro pozdrav. U kurníku před q3 lze slyšet mechanismus. V sadu před q4 ponech obyvatele v běžném režimu. Předčasné návštěvy nikdy nespotřebují questové objekty. Po odchodu se objekty obnoví podle příznaků. Při načtení po tmě musí být vždy dostupné rozsvícení. Přechod do jiné oblasti nezávisí na přítomnosti společníka.

## Zvuková režie
Jan mluví klidně, občas se sám podiví. Patrik je zvídavý, humor říká vážně. Martin během hraní ponechává prostor pro odpověď. Ornithus zachovává profesorskou důstojnost i při pochybnostech. Režie a Deník nemají dabing. Jedna nahrávka na ID, WAV mono 48 kHz. Titulky odděl od případného hlasu. Zkratka k přeskočení repliky nevolí odpověď.

Prototyp rytmu počítá šest dob při 72 BPM. Jedna doba trvá 60/72 sekundy, cyklus pět sekund. Použij hodiny zvukového systému, start + index × délka doby. Pro dvojice jsou akcenty na 1, 3, 5 a pro trojice na 1, 4. Na první době se potkají. V meditaci zahraj dva pravidelné cykly a v dalším vynech šestou dobu včetně haptiky. V improvizaci použij intervaly posledních kroků a plynulou změnu tempa. Při zastavení nechej doznít jediný úder. Snížený pohyb vypne rotaci oblohy a záblesky. Alternativou je šest statických bodů s označením akcentů a volby bez časového limitu. Není nutný mikrofon.

## Následky
Odemykej schopnosti podle world.abilities. Pozorování zvýrazní zdroj stínu, naslouchání odhalí západku a odtok, porozumění otevře dohodu, tvoření dovolí zasadit jadérko. Jde o schopnosti dostupné všem po daném plameni. Volitelná zkratka je vždy bonus. Pokud hráč v tůni zvolil touch, ukaž odraz věže v misce. watch dává volbu wing, hear dává listen. dance přidává shortcut a gear.

| Dohoda | Po dešti | Trvalá změna po fix |
|---|---|---|
| ration | Suchá pěšina a žíznivé stromy | U misky stojí konev, ráno připomenout službu |
| open | Uvolněné prkno a poškozený záhon | Opravená lávka a nová řádka |
| garden | Voda teče starým korytem | Průlez v plůtku, sdílená mez |
| council | Provizorní přechod | Nášlapné kameny a setkání po dalším dešti |

Při stay jsou v sadu pouze průzkumná kuřata, Ornithus nikdy fyzicky nepřenášej. Při outside jí dovol občasný doprovod. Hráč si může déšť přivolat čekáním v přístřešku. Následné ranní služby nemají blokovat pátý plamen. world.seed je none, held, plant, send nebo gift. Pouze plant zakládá stromek, po prvním herním ránu zobraz klíček. Volba sit uchová semeno stejně jako keep.

## Uložení, migrace a kontrola
Ulož společně stav questu a změny světa. Při načítání obnov cílový stav, nepřehrávej znovu jednorázové odměny. Hlas ve world.free spusť při vstupu po welcome, potom vrať ovládání. Dvojník na cestě je pouze obraz bez AI, kolizí nebo inventáře. Po dohrání lze dál navštívit změněný sad, Jana i Martina. Při opětovné návštěvě ohně použij Janovu původní repliku „Dnes sis přinesl jiné ticho.“

V1 čte výhradně vlastní historii. Při změně ID zaváděj novou verzi a migraci. Původní save nejdřív zálohuj. Staré položky ohen.*, plamen.*, martin.*, ton.* a coop.* zkontroluj v projektu. Bez prokazatelné ekvivalence nenastavuj souhlas, rozhodnutí ani dokončené plameny. Nabídni oddělený nový průchod a zachovej původní slot. V souboru s neplatným formátem nic nepřepisuj.

Automatické testy projdou všech 15 neprázdných uspořádaných výběrů Martinových větví v 60 variantách. Měří pokrytí všech statických voleb, nikoli všech kartézských kombinací. Ručně ověř první pohled a poslední záběr stejnou cestou, načtení před šestou dobou, tichý režim, zavření dialogu před přijetím, opakované stisky, přechod mezi mapami, déšť při odchodu, návrat k prázdné misce, grafiku a zvuk po načtení. Hra musí zachovat možnost volného pohybu po epilogu.
