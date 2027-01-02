# Jak hostovat svět

**Česky** · [English](../en/hosting.md)

Návod pro toho, u koho svět poběží: jak ho spustit, jak se do něj dostanou kamarádi a co dělat, když to nejde. Všechno se dělá
v launcheru, bez příkazů. Poslední kapitoly jsou pro servery, které běží celý den.

## Co potřebuješ

- Windows 10 nebo 11 a Mount & Blade: Warband ze Steamu (verze 1.174), Steam běží a jsi v něm přihlášený.
- 8 GB paměti je nejméně, když na jednom PC hostuješ i hraješ. S 16 GB to běží pohodlně.
- Na večer s kamarády stačí **launcher pro hráče** (od verze 1.0.7). Při prvním kliknutí na **Hostovat a hrát** řekne, co
  stáhne a jak je to velké (asi 4 MB), a po tvém souhlasu si server přidá vedle sebe. Kamarádi si nainstalují totéž.
- Na server, který běží celý den, je **WBMP-Server-Setup.exe** z [webu](https://wbmp.bestcraft.cz/#server). Obsahuje i launcher
  pro hraní, takže instalátor hráče pak nepotřebuješ.

Máš oba? Zástupce na ploše otevírá ten, který byl nainstalovaný naposled. Svět mají společný.

## Dva způsoby hostování

| | Hostovat a hrát | Spustit server |
|---|---|---|
| Na co | večer s kamarády | svět, který běží i bez tebe |
| Jak dlouho běží | dokud hraješ; když hru vypneš, svět se uloží a server skončí | dokud ho nezastavíš, i se zavřeným launcherem |
| Veřejný seznam | nikdy v něm není | je v něm, pokud to nevypneš v **Nastavení serveru** |
| Správce | ty, automaticky | kdo zná heslo správce |

Oba hrají stejný svět: můžeš začít jedním a pokračovat druhým.

## Hostovat a hrát krok za krokem

1. Otevři launcher, vyplň jméno ve hře a PIN (aspoň 3 znaky, vymyslíš si ho, chrání tvou postavu).
2. Dole v panelu **Hostovat server** klikni na **Hostovat a hrát**. V launcheru pro hráče poprvé potvrď stažení serveru, dál to jde samo.
3. Poprvé se Windows zeptají nejvýš na dvě věci. Na wbmp-server.exe odpověz **Ano** a u otázky firewallu na Warband dej
   **Povolit**. Bez toho se k tobě nikdo nedostane.
4. Svět se asi minutu načítá, pak se tvoje hra spustí sama a vytvoříš si postavu.
5. V launcheru se vedle tlačítka **Adresa pro kamarády** ukáže kód, například ABCD-EFGH-JKLM. Klikni na tlačítko: kód se zkopíruje a
   pošleš ho kamarádům.
6. Kamarádi otevřou svůj launcher, vloží kód do pole **Adresa serveru**, vyplní vlastní jméno a PIN a kliknou na **Připojit**. Kód
   zůstává stejný i příště.

Až skončíte, vypni hru. Svět se uloží a příště budete všichni pokračovat tam, kde jste přestali.

## Kamarádi ve stejném domě

Ve stejné domácí síti se nenastavuje nic. Tvůj server se jim ukáže v seznamu sám s poznámkou „v místní síti“.

## Kamarádi přes internet

Nejjednodušší je kód z launcheru. Když se s ním kamarád nepřipojí, jsou tu dvě další možnosti: VPN a přesměrování portů.

### Kód: bez nastavování

Kamarád zadá kód místo adresy a na routeru nic nenastavuješ. Spojí se přímo s tvým PC, a když to vaše sítě nedovolí, jde hra přes
server projektu. Hostovat a hrát má kód zapnutý samo. Serveru, který spouštíš tlačítkem **Spustit server**, ho zapneš
v **Nastavení serveru** na řádku Připojení kódem.

### VPN

Router cizí lidi dovnitř nepouští a tvoje kamarády od nich nepozná. VPN z vás udělá jednu síť.

Všichni si nainstalujete stejný program zdarma (Radmin VPN nebo ZeroTier) a připojíte se v něm do jedné sítě. Tvůj server se pak
kamarádům ukáže v seznamu, jako by seděli vedle tebe. Když ne, dej jim svou adresu z programu VPN. S Tailscale se adresa
zadává vždycky.

### Přesměrování portů na routeru

1. Zjisti adresu svého PC doma: Nastavení Windows → Síť a internet → Vlastnosti → Adresa IPv4, čtyři čísla s tečkami, například 10.0.0.20.
2. Otevři v prohlížeči nastavení routeru. Jeho adresa a heslo bývají na štítku na routeru.
3. Najdi **Přesměrování portů** (také Port forwarding, Virtual server nebo NAT) a přidej dvě pravidla na adresu svého PC:
   **UDP 7777** (svět) a **UDP 7240** (bitvy). Musí to být UDP, ne TCP.
4. Jestli to router umí, rezervuj svému PC tuhle adresu, ať se po restartu nezmění.
5. Spusť server, počkej minutu a klikni na **Adresa pro kamarády**. Řádek vedle ní řekne, jestli je server z internetu dostupný.

**Pořád hlásí nedostupná?** Porovnej adresu v launcheru s internetovou (WAN) adresou, kterou ukazuje router. Když se liší, tvůj
poskytovatel dává jednu adresu víc zákazníkům a přesměrování nemůže fungovat. Požádej ho o veřejnou IP adresu, nebo použijte VPN.

Kamarádi u sebe nic nenastavují.

## Kamarád se nemůže připojit

Nejdřív se zeptej, co přesně mu launcher napsal.

| Co kamarád vidí | Co s tím |
|---|---|
| Server neodpovídá | Běží ti server? Po spuštění potřebuje asi minutu. Pak zkontroluj kód nebo adresu, obě otázky Windows (níže) a porty nebo VPN. |
| Hostitel s tímhle kódem teď není | Hostuješ právě teď? Pošli kamarádovi kód, který launcher ukazuje dnes. |
| Server má jinou verzi | Launcher se aktualizuje sám při otevření: oba zavřete hru a otevřete launcher znovu. |
| Špatný PIN | Jméno už má někdo jiný, nebo kamarád PIN zapomněl. Ať si vybere jiné jméno, nebo jako správce PIN smaž: do chatu `/resetpin Jméno`. |
| Server je plný | Všechna místa pro postavy jsou obsazená. Uvolni místo někoho, kdo už nehraje: F9 na mapě, záložka Hráči, nebo `/freeslot Jméno ano`. Postava tím zmizí navždy. |
| Mapa funguje, společné bitvy ne | Není přesměrovaný UDP 7240, jen 7777. |
| Společné bitvy chtějí klíč | Kamarádův Warband nemá sériový klíč: Steam → Knihovna → pravým tlačítkem na hru → Spravovat → Klíče CD; pak ho vloží v launcheru. |
| Uvízl ve scéně nebo v menu | Jako správce napiš do chatu `/unstuck Jméno`. |
| Ty jeho jméno vidíš, on má černou obrazovku nebo mu hra spadne | Ať v launcheru klikne na **Odeslat logy**. |

**Některou otázku Windows jsi odmítl?** Otevři Zabezpečení Windows → Firewall a ochrana sítě → Povolit aplikaci v bráně firewall,
klikni na Změnit nastavení a zaškrtni **wbmp-server.exe** a **mb_warband.exe**, oba sloupce.

## Server, který běží bez tebe

**Spustit server** ve stejném panelu spustí server na pozadí. Launcher můžeš zavřít, server běží dál a svět ukládá sám.
**Konzole** ukáže, co dělá, **Zastavit server** svět uloží a server ukončí.

Když na něm chceš hrát i ty, vyber ho v seznamu (je nahoře s poznámkou „na tomto PC“) a připoj se.

Server je ve veřejném seznamu, kde každý vidí jeho název a tvou IP adresu. Má-li zůstat mezi kamarády, zruš v **Nastavení serveru**
zaškrtnutí **Ukázat ve veřejném seznamu serverů**.

## Nastavení

**Nastavení serveru** v launcheru má pět záložek: Základní, Bitvy, Svět, Diplomacie a Pokročilé. U každé položky je napsané, co
dělá a jaká je výchozí. Platí od dalšího spuštění serveru.

- **Místa pro hráče:** 8, 16 nebo 32. Jiný počet je jiný svět: ten dosavadní počká na svůj počet.
- **Vojáků v bitvě nejvýš:** 20 až 200 naráz na bojišti, výchozí 63 jako v původní hře (její strop je asi 126). Větší bitva víc
  zatíží počítač serveru.
- **Obtížnost** platí pro všechny ve světě, ať mají ve své hře nastaveno cokoli.

Všechno ostatní je v souboru `server.cfg`, který ukáže tlačítko **Složka serveru**. Otevři ho v Poznámkovém bloku. Každý řádek je v
něm popsaný (anglicky). Hostitelé nejčastěji mění tyhle:

| Řádek | Co dělá |
|---|---|
| `welcome = text` | uvítání, které si každý hráč přečte po připojení |
| `max_players = 6` | kolik lidí smí hrát naráz |
| `admin = Jméno` | tenhle hráč je vždycky správce |
| `require_pin = 0` | jména bez PINu; kdokoli pak může vzít čísi postavu |
| `auto_update = 0` | server se sám neaktualizuje |
| `world_port = 7777`, `battle_port = 7240` | porty; nastavíš je i v launcheru |

## Kdo se smí připojit

Bez nastavení každý, kdo zná kód nebo adresu. Chceš-li pustit jen někoho, napiš je do souboru `whitelist.txt` ve složce serveru, každého na
jeden řádek: jméno ve hře a heslo k němu.

```
Anna   heslo-pro-annu
Boris  heslo-pro-borise
```

Řádky s `#` jsou poznámky. Launcher se pak každého z nich na heslo zeptá. Seznam platí od dalšího spuštění serveru.

## Jak být správcem

Když dáš **Hostovat a hrát**, jsi správce ty. U samostatného serveru si v **Nastavení serveru** zvol heslo správce a ve hře napiš do
chatu `/login heslo` (chat otevře Enter).

**F9** na mapě otevře okno správce: hráči, svět, bitvy. Hráče odtud vyhodíš nebo mu zakážeš vstup, smažeš PIN, uvolníš místo nebo
uložíš svět. Totéž umí příkazy v chatu (vypíše je `/help`) a konzole serveru.

## Zálohy a návrat zpátky

Svět se ukládá sám nejméně každých 10 minut a při zastavení serveru. Po pádu server pokračuje z posledního uložení. Zůstávají čtyři:
nejnovější, jedno z poslední hodiny, jedno asi hodinu až dvě staré a poslední uložení z minulého večera (den tu začíná v 6 ráno).

Všechno je ve tvých Dokumentech ve složce `Mount&Blade Warband Savegames\WBMP` (světy pro 16 a 32 hráčů ve `WBMP16` a `WBMP32`).
**Jednou za čas si celou tu složku zkopíruj jinam**, když server neběží: je v ní svět, postavy i PINy. Zkopíruj i `server.cfg`,
`whitelist.txt` a složku `scripts` ze složky serveru, pokud je tam máš, a `wbmp-relay.key`, ať ti zůstane stejný kód. Soubor `wbmp_pins.txt` z té složky nikomu nedávej: jsou v něm PINy hráčů a klíč tvého serveru, bez kterého neplatí.

**Přešel jsi z verze 1.0?** Server si při prvním startu uloží vedle i původní soubor jako `wbmp_pins_1.0.txt`. Potřebuješ ho jen k
návratu na 1.0: zastav server, smaž `wbmp_pins.txt` a kopii přejmenuj na `wbmp_pins.txt`. Kdo si nastavil PIN až potom, nastaví si ho
znovu. **Až budeš vědět, že se vracet nebudeš, kopii smaž, a do té doby ji nikomu nedávej:** z ní jdou PINy hráčů uhodnout mnohem snáz
než z nového souboru.

**Launcher hráčů pozná, že je server jiný než minule,** a zeptá se jich, jestli mu mají dát PIN. Stane se to, když smažeš složku se
světem nebo změníš počet míst (8, 16, 32). Řekni jim to předem. Přesun celé složky na jiné PC, nová adresa ani „Nový svět“ to nezpůsobí.

- **Návrat ke tvé kopii:** zastav server, dej zkopírovanou složku místo té současné a server spusť.
- **Přesun světa na jiné PC:** nainstaluj tam server a všechno zkopírované dej na stejná místa. Bez `whitelist.txt` se na server
  dostane každý.
- **Návrat jen o kousek:** zastav server, v jeho složce otevři příkazový řádek a napiš `wbmp-server.exe --battle --arena --load 11`. Příkaz konzole
  `backups` ukáže, které z míst 10 až 13 je jak staré a který den kampaně v něm je. Uložení, ze kterého jsi odešel, zůstane do dalšího
  dne, takže se k němu můžeš stejně vrátit.
- **Když svět po startu pořád padá:** třikrát za sebou se server pokusí o nejnovější uložení, pak se sám vrátí k o kousek staršímu.
  Napíše to do konzole i všem hráčům při připojení, i kolik herních hodin se ztratilo. Nic nemaže: uložení, ze kterého svět padal,
  je ve složce `suspect_<datum_čas>` vedle ostatních a uvnitř je návod, jak ho zkusit znovu. Kdo to nechce, dá do `server.cfg` řádek
  `backup_fallback = 0`.
- **Začít znovu:** před spuštěním zaškrtni **Nový svět**. Stará uložení se postupně přepíšou, proto si složku nejdřív zkopíruj. Novou
  kampaň začne i příkaz konzole `wipe ano`, ale hráčům při něm zůstanou postavy.

## Aktualizace

Server se po nové verzi dívá sám. Stáhne ji hned, ale nainstaluje ji, až nikdo nehraje. Pak svět uloží a asi za minutu běží znovu.
Launchery kamarádů se aktualizují při otevření.

Server, který si stáhl launcher pro hráče, se aktualizuje s launcherem. Když už hostovat nechceš, smaže ho tlačítko **Odebrat
server**. Světy a nastavení zůstanou.

Když už má kamarád novou verzi a nemůže dovnitř, nečekej: jako správce napiš ve hře `/restart`, nebo v konzoli `update`.

## Celý den: služba Windows

Server, který se má spouštět s počítačem a po pádu sám vstát, může běžet jako služba Windows. Ve složce serveru otevři příkazový
řádek **jako správce** a napiš:

```
wbmp-server.exe --install-service --battle --arena
```

Na tom PC musí být někdo přihlášený do Windows (obrazovka může být zamčená), protože hra potřebuje plochu. Konzole funguje jako
dřív. Službu zruší `wbmp-server.exe --uninstall-service`, svět zůstane.

Každá bitva je celá hra v paměti: počítej asi 1,3 GB na svět a 1,4 GB na každou bitvu, která běží naráz.

## Vlastní pravidla a události

Server může mít vlastní příkazy, události a úkoly napsané v Lua. Hráči nic neinstalují. Hotové jsou ve složce serveru v
`scripts\examples`. Jak začít: [návod na skripty serveru](scripting.md).

## Když nic nepomáhá

Na PC se serverem klikni v launcheru na **Odeslat logy** a napiš, co se stalo a kdy, na
[GitHub Issues](https://github.com/ondrejlohnisky/warband-online-campaign/issues). Bez tvé zprávy nevíme, co v lozích hledat.
