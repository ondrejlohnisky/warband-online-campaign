# Warband Online Campaign

**Česky** · [English](#english)

Celá kampaň Mount & Blade: Warband s přáteli: jeden společný svět, víc lordů, všechno jako ve vanille. Každý hráč je
vlastní lord (od zchudlého šlechtice po vlastní království), lordi, války, města a vesnice běží pro všechny společně
a čas plyne, když se někdo hýbe. Bitvy a obléhání hrajete společně a ke kamarádově bitvě se dá přidat i za běhu.

- **Web, stažení a stav vývoje:** <https://wbmp.bestcraft.cz>
- **Vydání:** záložka [Releases](../../releases) (instalátor hráče a instalátor serveru s kontrolními součty)
- **Seznam změn:** [CHANGELOG.md](CHANGELOG.md) (česky a anglicky)
- **Chyby a nápady:** v launcheru klikni na **Odeslat logy** a do záložky [Issues](../../issues) napiš, co se stalo
  a v kolik hodin.

## Co potřebuješ

- Mount & Blade: Warband ze Steamu (verze 1.174) s modulem Native.
- Windows 10 nebo 11.
- Hra se po instalaci aktualizuje sama. Každé vydání je podepsané.

## Hraní

1. Stáhni instalátor hráče z webu nebo z [Releases](../../releases) a nainstaluj ho.
2. Spusť launcher, vyber server ze seznamu (nebo zadej kód či adresu od kamaráda) a připoj se.

Varování Windows, první kroky a co dělat, když to nejde: [Pomoc pro hráče](docs/cs/playing.md).

## Vlastní server

Instalátor serveru je na webu i v Releases. Server běží na Windows (i jako služba), otevírá jen UDP porty světa a bitev
(výchozí 7777 a 7240) a z launcheru ho jde nastavit a spustit. Hostitel může serveru přidat vlastní pravidla, události,
úkoly a příkazy ve skriptech Lua, aniž by hráči cokoli instalovali:

- [Jak hostovat svět](docs/cs/hosting.md): krok za krokem, kód pro kamarády, VPN a porty, zálohy, co dělat, když se kamarád nepřipojí
- [Jak napsat skript pro server](docs/cs/scripting.md)
- [Reference Lua API](docs/cs/lua_api.md)
- [Hotové skripty](scripts/) (uvítání a pravidla, daňový den, lov odměn, doprovod karavany a další; komentáře
  česky i anglicky, hráč vidí zprávy v jazyce své hry)

## Poděkování: Diplomacy

Dvůr a diplomacie (komoří, konstábl, kancléř, smlouvy mezi královstvími, vyslanci) vycházejí z módu **Diplomacy 4.3**, který
vytvořili **Waihti** a **zParsifal**. Obsahuje i práci dalších autorů: hessuu (Recruiter Kit), fisheye (autoloot), rubik
(vylepšení autolootu, autosell, prohlížení výzbroje vojáků), jrider (přehled vztahů) a Caba\`drin (tituly vazalů). Vlákno autorů:
[About Diplomacy](https://forums.taleworlds.com/index.php?threads/about-diplomacy-4-3-for-1-153-updated-22-september-2012.116424/).
Warband Online Campaign není oficiální součástí Diplomacy.

## Zdrojový kód

Zdrojový kód hry není veřejný. Tento repozitář obsahuje vydání, seznam změn, hlášení chyb a skripty pro hostitele.
Projekt je neoficiální a s TaleWorlds Entertainment nijak nesouvisí. Mount & Blade a Warband jsou jejich ochranné
známky. Licence: [LICENSE](LICENSE) (anglicky, s českým překladem).

---

## English

[Česky](#warband-online-campaign) · **English**

The whole Mount & Blade: Warband campaign with friends: one shared world, many lords, everything as in vanilla. Every
player is a lord of their own (from an impoverished noble to a kingdom of their own). Lords, wars, towns and villages
run for everybody together, and time runs while somebody moves. Battles and sieges are fought together, and you can
join a friend's battle while it is running.

- **Website, downloads and development status:** <https://wbmp.bestcraft.cz/en/>
- **Releases:** the [Releases](../../releases) tab (the player installer and the server installer with checksums)
- **Changelog:** [CHANGELOG.md](CHANGELOG.md) (in Czech and English)
- **Bugs and ideas:** in the launcher click **Send logs**, then write in the [Issues](../../issues) tab what happened
  and at what time.

### Requirements

- Mount & Blade: Warband from Steam (version 1.174) with the Native module.
- Windows 10 or 11.
- The game updates itself after the install. Every release is signed.

### Playing

1. Download the player installer from the website or from [Releases](../../releases) and install it.
2. Start the launcher, pick a server from the list (or enter a friend's code or address) and connect.

Warnings from Windows, the first steps and what to do when something stops you: [Help for players](docs/en/playing.md).

### Your own server

The server installer is on the website and in Releases. The server runs on Windows (also as a service), opens only the
UDP ports of the world and of the battles (7777 and 7240 by default), and the launcher can set it up and start it.
Hosts can add their own rules, events, quests and commands in Lua scripts without the players installing anything:

- [Hosting a world](docs/en/hosting.md): step by step, the code for friends, a VPN and ports, backups, what to do when a friend cannot connect
- [How to write a server script](docs/en/scripting.md)
- [Lua API reference](docs/en/lua_api.md)
- [Ready-made scripts](scripts/) (a welcome and rules, a tax day, a bounty hunt, a caravan escort and more; comments
  in English and Czech, players see the messages in their own game language)

### Credits: Diplomacy

The court and the diplomacy (the chamberlain, the constable, the chancellor, treaties between kingdoms, envoys) are based on the
mod **Diplomacy 4.3** by **Waihti** and **zParsifal**. It includes work by other authors: hessuu (Recruiter Kit), fisheye
(autoloot), rubik (autoloot improvements, autosell, viewing troop equipment), jrider (relation presentation) and Caba\`drin
(vassal titles). The authors' thread: [About Diplomacy](https://forums.taleworlds.com/index.php?threads/about-diplomacy-4-3-for-1-153-updated-22-september-2012.116424/).
Warband Online Campaign is not an official part of Diplomacy.

### Source code

The game's source code is not public. This repository holds the releases, the changelog, bug reports and the scripts
for hosts. The project is unofficial and not affiliated with TaleWorlds Entertainment. Mount & Blade and Warband are
their trademarks. License: [LICENSE](LICENSE) (in English, with a Czech translation).
