"""Re-extract from the supplied first edition with Poppler. No network."""
import re, json,subprocess,sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
def write(name,data):
 (ROOT/'game/flames'/name).write_text(json.dumps(data,ensure_ascii=False,indent=1)+'\n',encoding='utf8')
chapters="""Než vzniklo slovo|Před zrozením myšlenky|Proč vzniká otázka?|Jméno, symbol a imaginace|Hvězdy a zrození světa|Velikost bezmalosti|Divadlo okamžiku|Prázdnota, ve které nic nechybí|Světlo za zavřenýma očima|Paměť bohů a hranice poznání|Otevřenost bez slepé jistoty|Strach, emoce a převzaté slovo|Odevzdání a vlastní hora|Zrcadlo živého|Zahrada stvoření|Život, smrt a to, co zůstává|Pět plamenů|Poslední myšlenka""".split('|')
# page.sequence, topic, interpretive context, possible conversation, possible action
NOTES="""4|Bytí|Pozorovatel a vlastní životopis|Přežil Patrik své přezdívky?|Nechat chvíli volnou před prvním úkolem
5|Zrození myšlenky|Vědomá formulace může přijít později|Vzpomínka na zvuk západky|Vyslovit odhad před pohledem do tůně
6|Obraz a řeč|Logika sdělení a stav mluvčího|Popsat probuzení beze slov|Zkusit druhou kresbu
7|Otázka|Zkušenost naráží na hranici výkladu|Co opravdu potřebuje vědět Martin?|Změnit předpověď ozvěny
8|Celek|Souvislost příčiny a očekávání|Dva svědci u skály|Srovnat dvě výpovědi
8.2|Čtení|Pochopení vyžaduje souvislosti|Kdo smí dočíst dopis?|Ponechat Chesed čas
9|Pojmenování|Jméno pomáhá orientaci i svádí k závěru|Kde se vzala věž?|Změnit břeh
10|Symbol|Význam vzniká činností a pamětí|Spirála, Sukumbai a Šunguluku|Srovnat dva výklady znamení
11|Hvězdy|Vztah pohledu a spatřeného|Má hvězda oči?|Pozorovat světlo u ohně
12|Prožívaný svět|Zkušenost nezakládá fyzický vesmír|Čí je cesta mezi vesnicemi?|Prohlédnout stejné místo podruhé
12.2|Domov|Bezpečí i vztah k místu|Co si kohout odnesl ze dvora?|Návrat k jabloni
13|Bezmalost|Hodnota bez žebříčku rozměrů|Váha peří|Porovnat pohledy z výšek
14|Podoba a projev|Substance jako filozofický obraz|Lze změnit vlastní roli?|Opustit naučenou odpověď
14.2|Obrat|Ráno jako změna pohledu|Znovuzrození při soumraku|Změnit osvětlení
15|Role|Divadlo neznamená podvod|Kdo zbude po poslední scéně?|Pozorovat proměny duší
15.2|Zlom|Odklon od navyklého scénáře|Náhlé rozhodnutí u dveří|Zůstat místo odchodu
16|Čas|Prožitek a fyzikální délka|Čekání na zazvonění|Odložit další otázku
17|Prázdnota|Dočasné odložení nároků|Co dnes nemusíš dokázat?|Sedět u ohně
17.2|Klid|Dobrovolné přerušení tázání|Nechat doznít tón|Poslouchat bez dalšího úderu
18|Umlčení|Klid a nepřítomnost živého zvuku|Kdy se les odmlčel?|Rozlišit vítr a úder
18.2|Ticho druhého|Mlčení neznačí souhlas|Dopis po sestře|Vyčkat na vlastní gesto
22|Moc|Provokace o ceně vševědoucnosti|Odpovědnost za cizí bolest|Dojít za vlastní zahradu
22.2|Oběť|Autorský dramatický obraz|Čí život chci obětovat?|Vyslechnout druhého před rozhodnutím
25|Strach|Nebezpečí a obava z následků|Prázdná klec|Rozpoznat převzaté varování
25.2|Emoce|Rozlišení pocitu a reakce|Co udělat s hněvem?|Vyčkat před zásahem
25.3|Konflikt|Autor na další straně odmítá obviňování trpících|Čí je vina za ztrátu?|Nabídnout pomoc bez hodnocení
26|Převzaté slovo|Neobvyklé znění je ponecháno|Od koho máš tu větu?|Dohledat dvě verze téhož příběhu
27|Odevzdání|Přijetí hranic vlivu|Je otevřená klec svobodou?|Vydat se bez ukazatele
27.2|Žádost|Právo požádat a tíha očekávání|Jak říci o pomoc?|Dovolit odmítnutí
28|Vlastní hora|Směr beze znalosti všech zatáček|Vzpomínka na sestup|Vyjít na vyhlídku
29|Zrcadlo|Čin jako odraz postoje, bez přisouzení viny oběti|Přemýšlet o dopadu vlastní pomoci|Vrátit se k lavičce
29.2|Pomoc|Potřeby určuje také příjemce|Kdy rada překáží?|Volit způsob nabídky
30|Vzájemnost|Možnost pomoc přijmout|Kdo pomáhá komu?|Nechat druhého vést
31|Stvoření|Živý svět se dál proměňuje|Koho se týká náhon?|Změnit tok a vrátit se
33|Pomíjivost|Otázka duše zůstává otevřená|Patrikův poslední nádech|Věnovat někomu dnešní večer
33.2|Odkaz|Následky činů a možnost jednat mají odlišné trvání|Komu po nás zbude práce?|Opravit lávku
37|Vlastní myšlenka|Po odložení přijatých rolí zbývá otázka|Co řekneš vlastním hlasem?|Zapsat vlastní větu
38|Imaginace|Návrat k témuž z jiné zkušenosti|Neuzavírat výklad poslední věty|Porovnat první a poslední stopu"""
EXCERPTS={4:"Ale příběh není totéž co jeho pozorovatel.",5:"Myšlenka se mi ukazuje jako setkání mnoha podnětů.",6:"Nechci tím zrušit význam logiky.",7:"Důkaz musí obstát také mimo můj osobní příběh.",9:"Mapa je užitečná právě proto, že není krajinou.",10:"Ne každé slovo musí být ihned přeloženo do jiného slova.",11:"Bez toho, kdo vidí, bych nemohl mluvit o vlastním vidění.",13:"Člověk nemusí být středem celku, aby byl jeho součástí.",16:"Přítomnost není majetkem.",18:"Úplné umlčení světa by nebylo totéž co jeho harmonie.",19:"Výzkum nedokládá vystoupení vědomí z těla.",20:"Světlo není odměna za správné provedení meditace.",21:"V hebrejských textech se výraz Elohim užívá mimo jiné pro Boha, ale podle kontextu také pro bohy či božské bytosti.",23:"Ani vojenský zájem však nenahrazuje nezávislé ověření.",24:"Vnitřní svoboda se týká i schopnosti změnit svůj názor.",26:"I odpor se může stát převzatým přesvědčením.",27:"Odevzdání není rezignace.",28:"Ze své hory se nakonec musím vrátit dolů, k lidem.",29:"Pomoc nemusí mít pro každého stejnou podobu.",30:"Přijmout pomoc není menší schopností než ji poskytnout.",31:"Zahrada není hotový předmět.",32:"Ne každou škodu dokážu odstranit sám.",33:"Jaký je rozdíl mezi životem, kterým právě procházím, a tím, co nazývám duší?",34:"Je možné žít s otevřenou otázkou a současně chránit život, který právě trvá.",35:"Pochybnost chrání před předčasným uzavřením otázky.",36:"Poznání nemá být pouze ozdobou vlastního ega.",37:"Nechci uzavřít bytí do jedné definice.",38:"Možná postačí jediná myšlenka, která je skutečně tvoje."}
def extract(pdf):
 pages=['']+[' '.join(s.split()) for s in subprocess.check_output(['pdftotext','-layout',pdf,'-']).decode().split('\f')]
 assert 'Ediční poznámka' in pages[40]
 quotes={(str(i) if j==1 else f'{i}.{j}'):s for i in range(4,39) for j,s in enumerate(re.findall('„(.*?)“',pages[i]),1)}
 db={}
 def insert(k,p,text,kind,theme,context,dialog,quest):
    assert text in pages[p] and k not in db
    db[k]=dict(id=k,page=p,chapter=chapters[min(17,(p-3)//2)],text=text,kind=kind,theme=theme,context=context,dialog=dialog,quest=quest)
 for line in NOTES.splitlines():
    k,*fields=line.split('|')
    insert('q'+k,int(k.split('.')[0]),quotes.pop(k),'výrok',*fields)
 assert not quotes
 for p,s in EXCERPTS.items():
    c=chapters[(p-3)//2]
    context={4:"Z čeho se skládá vlastní příběh",5:"Co se v nás setkává dříve, než najdeme slovo",6:"Překvapivý nápad a jeho ověřování",7:"Vysvětlení prožitku má jinou váhu než prožitek sám",9:"Jméno jako pomůcka k orientaci",10:"Ponechat chvíli volný význam slova",11:"Okamžik, kdy světlo potká zrak",13:"Hodnota jedné malé součásti celku",16:"Pokus přítomnost zachytit a udržet",18:"Jak může v tichu doznívat svět",19:"Hranice výkladu změněného prožívání času",20:"Odlišnost osobních zkušeností při meditaci",21:"Významy jména v jazyce a osobní interpretace",23:"Doložený zájem institucí a důkazy",24:"Změnit názor i po silném prožitku",26:"Rozpoznat převzatou jistotu v odporu",27:"Jednat bez nároku na výsledek",28:"Návrat mezi ostatní po vlastní zkušenosti",29:"Přání druhého při nabídce pomoci",30:"Vzájemnost při přijímání pomoci",31:"Co jsme převzali do péče",32:"Následky každodenních rozhodnutí",33:"Setkat se s druhým ještě za života",34:"Péče o člověka tváří v tvář nejistotě",35:"Pět souvisejících schopností",36:"Přiznání a náprava vlastní chyby",37:"Jak se změní původní otázka",38:"Po zavření knihy zbývá vlastní zkušenost"}[p]
    insert('e'+str(p),p,s,'esej',c,context,'Rozvinout téma vlastní zkušeností','Srovnat se zápisem po návratu')
 for k,d in db.items():
    others=sorted((x for x in db if x!=k),key=lambda x:(db[x]['chapter']!=d['chapter'],abs(db[x]['page']-d['page'])))
    d['related']=others[:2]
 assert db['q38']['text']=='Světlo přichází s imaginací pochopení téhož.'
 write('prameny.json',db)
if __name__=='__main__':extract(sys.argv[1])
