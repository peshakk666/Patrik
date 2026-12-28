# Žernov RPG V4 – Pohádkové údolí

## Rychlý start

1. Rozbalte celý ZIP do nové složky (nepřepisujte V2/V3).
2. V Godot 4.3 nebo novějším, doporučeno Godot 4.5+ Standard, importujte `game/project.godot`.
3. Po prvním importu prostředků spusťte **F5**. Mapa je již vygenerovaná; Python není ke hraní potřeba.

V4 používá renderer GL Compatibility stejně jako V3. Vzhled je vlastní stylizovaná low-poly grafika inspirovaná dodaným obrázkem, ne převzaté modely nebo textury z jiných her. Skutečné výšky terénu nebyly změněny na fiktivní terasy.

## Ovládání

| Klávesa | Funkce |
|---|---|
| WASD, Shift, mezerník | Pohyb, běh, skok |
| Q/E, kolečko myši | Otočení kamery, plynulé přiblížení izometrie / vzdálenost třetí osoby |
| V | Izometrie → třetí osoba → první osoba |
| Myš | Rozhlížení při první a třetí osobě; Esc uvolní kurzor, kliknutí jej znovu zachytí |
| F, R/C | Volná izometrická kamera, zvýšení/snížení výšky |
| M, N | Celá mapa (dvojklik teleportuje), zapnutí/vypnutí minimapy |
| T | Teleport zadáním zeměpisné šířky a délky |
| J | Jaro → léto → podzim → zima |
| K | Jasno → déšť/sněžení → bouřka → údolní mlha |
| L | Posun herního času o tři hodiny |
| P | Zapnutí/vypnutí automatického počasí |
| B | Ztlumení zvuků |
| F6 | Nízká → střední → vysoká grafická předvolba |
| F7 | Automatická změna předvolby podle naměřeného FPS |
| H | Přehled ovládání |
| 1–5 | Zapnutí/vypnutí budov, vegetace, silnic, vody, plotů |

## Vylepšení

- 15 vlastních grafických textur: až 512×512; tři střechy, kamenné sokly, tráva a lesní půda, silnice a štěrk, dřevo, denní i osvětlené noční okno, dveře. K domům jsou přidané 3D okenice, parapety, obložení, rámy a okapové hrany; střechy mohou mít v zimě sníh.
- 13 314 dodatečných stromů (listnáče a jehličnany), 47 094 nových dekorativních záznamů celkem, včetně kapradin, keřů, kamenů, květin, 242 zahradních záhonů a 1 713 plodin. Nové lesní stezky tvoří 14 okruhů napojených na existující cesty. Kvůli průchodnosti nové vrstvy je z původní vykreslované vegetace vynecháno 42 záznamů; původní geografické soubory se nemění.
- Nové herní stezky a zahrady jsou fiktivní dekorace, nikoli nová geodetická data. Tráva se nevytváří na budovách, vodě ani cestách. Vegetace a zahradní dekorace jsou vizuální objekty bez nových fyzikálních kolizí.
- Jeden herní den trvá přibližně 18 minut skutečného času; sezóna se automaticky změní každý třetí herní den. Déšť v zimě přechází do sněžení, bouřka má blesky a hrom. Mlha používá výškové nastavení, nikoli objemový fog rendereru Forward+. Voda zůstává animovaným stylizovaným povrchem na terénu.
- Vlastní procedurálně syntetizované zvukové smyčky větru, ptáků, noční přírody, deště a samostatný hrom (bez externích licencovaných nahrávek).
- Celý terén je vykreslen v hrubší vzdálené úrovni detailu; v blízkosti hráče jsou načteny detailní sektory s kolizemi. Vegetace a doplňky používají MultiMesh po prostorových skupinách. Grafické předvolby mění hustotu a dosah dekorací, částice, stíny a vyhlazování. Střední předvolba je výchozí. Skutečný výkon závisí na GPU a CPU.

## Přegenerování grafických podkladů (nepovinné)

Z kořene projektu v terminálu:

```sh
python -m pip install -r requirements.txt
python tools/v4_art.py
```

Původní příkaz `python -m tools.generate generate` po dokončení plné mapy přegeneruje také odvozenou vrstvu V4. Grafika je v `game/assets/`; původní zdrojová data a vygenerovaná geografie jsou v `data/raw/` a `game/generated/`.

## Testování a stav

V tomto prostředí byly úspěšně spuštěny všechny datové testy (14/14) a porovnány SHA-256 kontrolní součty 23 původních souborů z `data/raw/` a `game/generated/` proti V3. Podrobnosti viz `V4-TESTY.txt`.

**Godot nebyl v prostředí k dispozici a nepodařilo se jej stáhnout.** Proto nebylo možné spustit běhový test, kompilaci GDScriptu/shaderů, vizuální kontrolu v enginu ani měření FPS. Nejde o ověřený binární build. Na počítači s Godotem spusťte nejdříve import a poté běhové testy:

```sh
python -m unittest discover -s tests -v
# Příkazy z kořene projektu; godot nahraďte cestou k vaší binárce.
godot --headless --path game --editor --import
godot --headless --path game --script res://tests/smoke_v4.gd
```

Poté otevřete scénu normálně pomocí F5 a ověřte, že všechny materiály fungují bez červených chyb v Godot Output/Debugger. Pro vizuální kontrolu použijte J, K, L, V, M, F6 a F7. Headless test sám o sobě neověří obraz ani grafický výkon.

Geografické zdroje, licence a historická dokumentace viz `docs/zdroje.md`, `README.md` a `docs/rozhodnuti.md`.
