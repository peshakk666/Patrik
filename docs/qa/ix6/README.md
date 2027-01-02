# Patrik IX · Pět pohledů do krajiny

Vlevo je vydaná verze 9.3.0, vpravo 9.6.0. Kliknutím otevřeš původní snímek ze hry. Oba sloupce vznikly v Godotu ze souborů Patrik.pck určených pro Windows.

| 9.3.0 | 9.6.0 |
|:---:|:---:|
| [![Oheň na Troskách před úpravou](pred/ohen.jpg)](pred/ohen.jpg) | [![Oheň na Troskách s novou dlažbou](po/ohen.jpg)](po/ohen.jpg) |
| **Trosky** · Jan u ohně | Mezi kameny jsou vidět spáry. Postava vrhá měkký stín pod pařáty. |
| [![Skály před úpravou](pred/skaly.jpg)](pred/skaly.jpg) | [![Skály s novou kresbou pískovce](po/skaly.jpg)](po/skaly.jpg) |
| **Martinův kruh** · skalní město | Okolní zem je tlumenější. Světelné stopy tak lépe vystupují proti terénu. |
| [![Cesta před úpravou](pred/obec.jpg)](pred/obec.jpg) | [![Cesta za jasného dne](po/obec.jpg)](po/obec.jpg) |
| **Sýkořice** · jarní odpoledne | Tráva, cesta i světla u zahrady nyní respektují denní dobu. |
| [![Podzim před úpravou](pred/sad.jpg)](pred/sad.jpg) | [![Světlina kolem Patrika mezi jabloněmi](po/sad.jpg)](po/sad.jpg) |
| **Žernov** · podzimní sad za zlatého soumraku | Přes koruny stromů je lépe vidět na Patrika. Nízké slunce zvýrazňuje řady jabloní. |
| [![Noc před úpravou](pred/noc.jpg)](pred/noc.jpg) | [![Měsíční světlo u zahrady](po/noc.jpg)](po/noc.jpg) |
| **Sýkořice** · stejná cesta za měsíčního světla | Směr stínů i barva světla se mění. Rozvrh obyvatel dál určuje herní čas. |

## Jak snímky zopakovat

Godot 4.7.2, GL Compatibility, Mesa llvmpipe na Linuxu, 960 × 540, střední předvolba. Stejný skript, kamera, semínko a požadované počasí. V obci běží před záběrem 55 fyzikálních kroků a skript kontroluje kontakt se zemí. Poloha pohyblivých postav a částic se může lišit.

Z kořene projektu v grafickém prostředí Linuxu spusť následující příkazy. Proměnná PACK má obsahovat absolutní cestu k souboru Patrik.pck příslušného vydání. Pro každou verzi použij nový adresář.

```bash
qa=$(mktemp -d)
mkdir -p "$qa/obraz"
VI_ISOLATED=yes XDG_DATA_HOME="$qa/data" XDG_CONFIG_HOME="$qa/config" \
XDG_CACHE_HOME="$qa/cache" IX_SHOTS="$qa/obraz" IX_QUALITY=1 \
godot --path game --main-pack "$PACK" --script "$PWD/tools/qa_ix/svetlo.gd" \
  --rendering-method gl_compatibility --resolution 960x540 --fixed-fps 30 --audio-driver Dummy
```

Pevný časový krok slouží k porovnání scén. [Měření a omezení](../../TEST-REPORT.md) uvádějí samostatně počet vykreslovacích volání a výsledky testů.
