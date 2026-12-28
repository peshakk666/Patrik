# Žernov RPG V5 – Zahrady a divočina

## Spuštění
Rozbalte archiv, v Godotu 4.3 nebo novějším importujte `game/project.godot` a stiskněte F5. Data jsou již připravena; Python není ke hraní potřebný. Ovládání V4 zůstává stejné: V kamery, J sezóna, K počasí, L čas, M mapa, N minimapa, F6 kvalita, F7 automatická kvalita, H nápověda.

## Nový vzhled
- 286 původních staveb zůstává ve stejných polohách a s původní kolizní geometrií. Procedurální vzhled rozlišuje obytné a hospodářské objekty. Nové roubení, omítky, zdivo, šindele, barevné okenice, kování, římsy, střešní přesahy a hřebeny, žlaby, truhlíky, malé vstupní stříšky a lucerny. Nejedná se o individuální historickou rekonstrukci konkrétních domů ani o interiéry.
- 13 druhů stromů, 13 druhů květin včetně leknínů, další keře, houby, rákosí, orobinec, vysoké trávy, zahradní plodiny, květináče, sudy a mrtvé dřevo. Nové prvky jsou rozmístěny po biotopech, se zohledněním cest, staveb a vody. 82 011 nových dekorativních záznamů, 141 668 záznamů celkem; trsy a modely mohou obsahovat více jednotlivých rostlin.
- Voda: původních 71 558 pixelů masky, nových 210 964 pixelů celkem; při 0,5 m/pixel jde přibližně o 17 890 a 52 741 m². Rozšíření je fiktivní grafická vrstva kolem původní vody a nezasahuje nově do rasterizovaných silnic, staveb a stezek. Shader simuluje barevnou hloubku podle vzdálenosti od břehu, pěnu, pohyblivé vlnky, odlesky, malované dno a zimní odstíny. Není to fyzikální vodní simulace ani nezávislá rovinná vodní hladina; stále jde o materiál na původním terénu.
- Vylepšené cesty s kamenitou kresbou, lokálně zarostlými okraji a světlejší štěrkovou strukturou. 6 nových textur, 5 přemalovaných. Mapa a minimapa obsahují rozšířenou vodu. Původní geografické soubory v `game/generated/` zůstaly bitově stejné.
- Zachován GL Compatibility a předvolby kvality. MultiMesh dávky podle oblastí 128 m, vzdálenostní skrývání a procentuální hustota podrostu. Výkon závisí na konkrétním GPU; doporučený první start je střední kvalita.

## Inspirace a původ
Vlastní procedurální modely a textury. Vizuální inspirace: uživatelův referenční low-poly obrázek, roubená lidová architektura Podkrkonoší (VisitCzechia, Folk architecture in the Krkonoše Mountains; KRNAP, Four Historical Houses in Vrchlabí). Žádné cizí herní textury ani modely nebyly importovány.

## Testování
`python -m unittest discover -s tests -v` – 21 kontrol dat (včetně 7 nových), rozšíření vody, ochrana cest, přesné výšky, zdrojové hashe, textury a vazby na zdroje. Archiv testován samostatně. Godot nebyl v prostředí nainstalovaný a GitHub nebyl dostupný přes DNS; nelze potvrdit kompilaci GDScript/shaderů, výsledný 3D obraz ani FPS. Pro lokální běhovou kontrolu: `godot --headless --path game --editor --import --quit` a poté `godot --headless --path game --script res://tests/smoke_v4.gd` (ukončete editor pomocí `--quit` při importu). Stávající smoke test prověřuje herní systémy V4; přidán samostatný smoke test V5: `godot --headless --path game --script res://tests/smoke_v5.gd`.
