# Pomoc pro hráče

**Česky** · [English](../en/playing.md)

Od stažení po první společnou vyjížďku a co dělat, když se něco zasekne. Jestli svět poběží u tebe, přečti si i
[Jak hostovat svět](hosting.md).

## Co potřebuješ

- Počítač s Windows 10 nebo 11.
- Vlastní Mount & Blade: Warband ze Steamu, verze 1.174 (tu dnes Steam instaluje). Warband z GOG ani z webu TaleWorlds nefunguje
  a Bannerlord také ne.
- Spuštěný Steam, ve kterém jsi přihlášený, po celou dobu hraní.
- Sériový klíč hry, ověřují ho společné bitvy. Ukáže ho Steam: Knihovna → pravým tlačítkem na hru → Spravovat → Klíče CD. Když ho
  hra ještě nemá, launcher se na něj zeptá.

## Stažení a varování

**WBMP-Setup.exe** stahuj jen z [webu](https://wbmp.bestcraft.cz/) nebo z
[GitHubu](https://github.com/ondrejlohnisky/warband-online-campaign/releases). Programy nemají placený podpis, Windows proto neví,
kdo je vyrobil, a řekne to:

- **Prohlížeč** píše, že se soubor běžně nestahuje: otevři seznam stažených souborů, klikni na tři tečky u souboru a zvol
  **Zachovat**.
- **„Systém Windows ochránil váš počítač“:** klikni na **Další informace** a pak na **Přesto spustit**.
- **Antivir smazal wbmp.dll nebo instalátor:** obnov soubor z karantény a přidej výjimku pro složku `%LOCALAPPDATA%\WBMP`. WBMP
  vkládá do hry vlastní knihovnu a to některé antiviry považují za útok.
- **Chyba 0xc0e90002:** Řízení inteligentních aplikací blokuje každý program bez podpisu a výjimky nezná. Jde jen vypnout celé
  (Zabezpečení Windows → Řízení aplikací a prohlížečů) a to rozhodnutí je na tobě.

Instalátor přidá vedle Native vlastní modul. Tvoje hra pro jednoho hráče i uložené pozice zůstanou, jak jsou.

## První spuštění

1. Otevři z plochy **WBMP - Warband co-op**.
2. Vyber server v seznamu, nebo do pole **Adresa serveru** napiš adresu, kterou ti poslal kamarád.
3. Vymysli si **jméno** do hry a **PIN** aspoň o 3 znacích. PIN chrání tvou postavu na tom serveru: zapamatuj si ho, na jiném
   počítači ho budeš potřebovat. Na cizím serveru použij jiný PIN než u kamarádů; launcher si pamatuje pro každý server jeho.
4. Klikni na **Připojit**. Hra se spustí a připojí sama. Poprvé si vytvoříš postavu jako ve hře pro jednoho hráče.

Warband neznáš? **Výuka boje** v launcheru tě naučí bojovat a jezdit, i bez serveru.

## První minuty na mapě

- **Enter** otevře chat, **Tab** ukáže, kdo hraje.
- Čas běží, jen když se někdo hýbe nebo čeká. Když všichni stojí, stojí i svět. To není chyba.
- S kamarádem se domluv na městě a dojeďte tam. Když vjedeš do jeho družiny, můžete mluvit, obchodovat, cestovat spolu nebo
  bojovat.
- Bitva jiného hráče je na mapě vidět. Dojeď k ní a vyber si stranu.
- Skonči, kdy chceš. Postavu má uloženou server a na tvou družinu zatím nikdo nezaútočí.

## Když se nemůžeš připojit

| Co vidíš | Co s tím |
|---|---|
| Warband se nenašel | Nainstaluj hru ze Steamu, launcher ji najde sám. Když ji máš a pořád ji nenašel, klikni na **Připojit** a ukaž mu mb_warband.exe. Ve verzi 1.0 místo toho napiš cestu ke složce hry do souboru `game_dir.txt` vedle launcheru. |
| Jiná verze hry | Ve Steamu klikni pravým tlačítkem na hru → Vlastnosti. V části Bety zvol žádnou a v části Nainstalované soubory dej ověřit soubory hry. |
| Neběží Steam | Spusť Steam, přihlas se a klikni znovu na **Připojit**. |
| Špatný PIN | Jsi na serveru poprvé? Jméno už má někdo jiný, vyber si jiné. Je-li tvoje, zadej PIN z tohoto serveru: na jeho jiné adrese (síť doma, VPN, internet) platí stejný. Zapomenutý smaže hostitel. |
| Server má jiný klíč než minule | Zeptej se hostitele, jestli server zakládal znovu nebo měnil počet míst. Když ano, potvrď připojení. Když o ničem neví, nepřipojuj se: někdo se za jeho server může vydávat kvůli tvému PINu. |
| Server je plný | Vyber jiný server, nebo počkej, až někdo odejde. Když jsou obsazená všechna místa pro postavy, uvolní je jen hostitel. |
| Server neodpovídá | Ověř si u hostitele adresu a jestli server běží. S VPN v ní musíte být připojení oba. |
| Jiná verze WBMP | Zavři hru a otevři launcher: aktualizuje se sám. Máš-li novější verzi ty, server se aktualizuje, až na něm nikdo nebude hrát. |
| Hra chce sériový klíč | Steam → Knihovna → pravým tlačítkem na hru → Spravovat → Klíče CD. Klíč zkopíruj a vlož v launcheru. |
| Spojení vypadne během hry | Hra počká a nabídne nový pokus. Postava je na serveru v bezpečí. |

## Napiš nám

V launcheru klikni na **Odeslat logy** a pak na
[GitHub Issues](https://github.com/ondrejlohnisky/warband-online-campaign/issues) napiš, co jsi dělal, co se stalo a v kolik hodin.
Logy říkají, co dělal program; co vypadalo špatně, víš jen ty.

## Odinstalace

Nastavení Windows → Aplikace → WBMP → Odinstalovat. Warband i uložené pozice pro jednoho hráče zůstanou. Tvoje postava zůstane na
serveru a počká na tvé jméno a PIN.
