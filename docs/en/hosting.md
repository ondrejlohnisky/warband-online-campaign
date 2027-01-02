# Hosting a world

**English** · [Česky](../cs/hosting.md)

A guide for the one in the group who runs the world: how to start it, how friends get in, and what to do when they cannot.
Everything here is done from the launcher, no commands needed. The last chapters are for servers that run all day.

## What you need

- Windows 10 or 11 and Mount & Blade: Warband from Steam (version 1.174), with Steam running and signed in.
- 8 GB of memory is the least when you host and play on one PC. With 16 GB it runs comfortably.
- For an evening with friends the **player's launcher** is enough (since version 1.0.7). The first time you click **Host and
  play** it says what it will download and how big it is (about 4 MB), and when you agree it puts the server beside itself. Your
  friends install the same.
- For a server that runs all day there is **WBMP-Server-Setup.exe** from [the website](https://wbmp.bestcraft.cz/en/#server). It
  contains the launcher for playing, so you do not need the player's installer then.

Do you have both? The desktop shortcut opens the one installed last. They share the same world.

## The two ways to host

| | Host and play | Start server |
|---|---|---|
| For | an evening with friends | a world that is there even without you |
| Runs | while you play; when you quit the game, the world is saved and the server ends | until you stop it, also with the launcher closed |
| Public list | never listed | listed, unless you turn it off in **Server settings** |
| Admin | you, automatically | whoever knows the admin password |

Both use the same world: you can start with one and go on with the other.

## Host and play, step by step

1. Open the launcher and fill in your in-game name and a PIN (at least 3 characters, you make it up, it guards your character).
2. In the panel **Host a server** at the bottom click **Host and play**. In the player's launcher agree to the download of the server the first time; the rest goes by itself.
3. The first time Windows asks up to two questions. Say **Yes** to the one about wbmp-server.exe and **Allow** to the one of the
   firewall about Warband. Without them nobody else gets in.
4. The world loads for about a minute, then your game starts by itself and you make your character.
5. A code like ABCD-EFGH-JKLM shows next to **Address for friends** in the launcher. Click the button: the code is copied, and you send
   it to your friends.
6. Your friends open their launcher, paste the code into **Server address**, fill in their own name and PIN and click **Connect**. The
   code stays the same next time.

When you are done, quit the game. The world is saved and next time you all carry on where you stopped.

## Friends in the same house

On the same home network nothing needs to be set up. Your server appears in their list by itself, marked "in your network".

## Friends over the internet

The easiest way is the code from the launcher. When a friend cannot join with it, there are two other ways: a VPN and forwarded ports.

### The code: nothing to set up

Your friend types the code in place of an address, and you set up nothing on your router. The friend connects straight to your PC, and
when your networks do not allow that, the game goes through the project's server. Host and play has the code by itself. For a server
you start with **Start server**, turn it on in **Server settings**, in the line Joining by a code.

### A VPN

Your router does not let strangers in, and it cannot tell your friends from them. A VPN makes one network of you all.

Everybody installs the same free program (Radmin VPN or ZeroTier) and joins one network in it. Your server then appears
in your friends' lists as if they sat next to you. If it does not, give them your address from the VPN program. With Tailscale
always type the address.

### Forwarding the ports on your router

1. Find your PC's address at home: Windows Settings → Network & internet → Properties → IPv4 address, four numbers with dots, for example 10.0.0.20.
2. Open the router's settings in a browser. Its address and password are usually on a label on the router.
3. Find **Port forwarding** (also called Virtual server or NAT) and add two rules for your PC's address: **UDP 7777** (the
   world) and **UDP 7240** (the battles). It must be UDP, not TCP.
4. If the router can, reserve the address for your PC, so that it does not change after a restart.
5. Start the server, wait a minute and click **Address for friends**. The line next to it says whether the server is reachable
   from the internet.

**It still says not reachable?** Compare the address in the launcher with the internet (WAN) address your router shows. When they
differ, your provider shares one address among more customers and forwarding cannot work. Ask the provider for a public IP
address, or use a VPN.

Friends open nothing on their side.

## A friend cannot connect

First ask what exactly the launcher says.

| What the friend sees | What to do |
|---|---|
| The server does not answer | Is your server running? It needs about a minute after the start. Then check the code or the address, the two Windows questions (below) and the ports or the VPN. |
| No host has this code right now | Are you hosting right now? Send your friend the code your launcher shows today. |
| The server runs another version | The launcher updates itself when it opens: both of you close the game and open the launcher again. |
| Wrong PIN | Somebody already uses that name, or the friend forgot the PIN. Pick another name, or as an admin clear the PIN: `/resetpin Name` in the chat. |
| The server is full | All character slots are taken. Free the slot of someone who no longer plays: F9 on the map, tab Players, or `/freeslot Name yes`. That character is gone for good. |
| The map works, joint battles do not | UDP 7240 is not forwarded, only 7777. |
| Joint battles ask for a key | The friend's Warband has no serial key: Steam → Library → right-click the game → Manage → CD keys; then paste it in the launcher. |
| The friend is stuck in a scene or a menu | As an admin type `/unstuck Name` into the chat. |
| You see your friend's name, the friend sees a black screen or a crash | The friend clicks **Send logs** in the launcher. |

**You refused one of the Windows questions?** Open Windows Security → Firewall & network protection → Allow an app through
firewall, click Change settings and tick **wbmp-server.exe** and **mb_warband.exe**, both columns.

## A server that runs without you

**Start server** in the same panel starts the server in the background. You may close the launcher. The server keeps running and
saves the world by itself. **Console** shows what it does, **Stop server** saves the world and ends it.

To play on it yourself, pick it in the list (it is on top, marked "on this PC") and connect.

The server is in the public list, where everybody sees its name and your IP address. To keep it among friends, untick **Show it
in the public server list** in **Server settings**.

## Settings

**Server settings** in the launcher has five tabs: Basics, Battles, World, Diplomacy and Advanced. Each setting says what it
does and what its default is. They apply at the next start of the server.

- **Player slots:** 8, 16 or 32. Another number is another world: the current one waits for its number.
- **Soldiers in a battle at most:** 20 to 200 on the battlefield at a time, by default 63 as in the original game (whose most is
  about 126). A larger battle loads the server's PC more.
- **Difficulty** holds for everybody in the world, whatever they have in their own game.

Everything else is in the file `server.cfg`, which the button **Server folder** shows. Open it in Notepad. It describes each of its
lines. The ones hosts change most:

| Line | What it does |
|---|---|
| `welcome = text` | the greeting every player reads after joining |
| `max_players = 6` | how many may play at once |
| `admin = Name` | this player is always an admin |
| `require_pin = 0` | names without a PIN; anybody can then take anybody's character |
| `auto_update = 0` | the server does not update itself |
| `world_port = 7777`, `battle_port = 7240` | the ports; the launcher sets them too |

## Who may join

Without anything set, everybody who knows the code or the address. To let in only some, write them into the file `whitelist.txt` in the
server's folder, one a line: the name in the game and a password for it.

```
Anna   anna-secret
Boris  boris-secret
```

Lines with `#` are comments. The launcher then asks each of them for the password. The list applies from the next start of the
server.

## Being an admin

With **Host and play** you are the admin. On a server of its own set an admin password in **Server settings**, and in the game
type `/login password` into the chat (Enter opens it).

**F9** on the map opens the admin window: players, the world, battles. From there you can kick or ban a player, clear a PIN, free
a slot or save the world. The same works as commands in the chat (`/help` lists them) and in the server's console.

## Backups, and going back

The world saves itself at least every 10 minutes and when the server stops. After a crash the server goes on from the last save.
Four are kept: the newest, one from the last hour, one about an hour or two old, and the last save of the previous evening (a day
begins at 6 in the morning here).

Everything is in your Documents, in `Mount&Blade Warband Savegames\WBMP` (worlds for 16 and 32 players in `WBMP16` and `WBMP32`).
**Once in a while copy that whole folder somewhere else** while the server is stopped: it holds the world, the characters and the
PINs. Copy `server.cfg`, `whitelist.txt` and the folder `scripts` from the server's folder too, if they are there, and `wbmp-relay.key`, so that your code stays the same. Give the file `wbmp_pins.txt` of that folder to nobody: it holds the players'
PINs and your server's key, without which they do not work.

**Coming from version 1.0?** At its first start the server also keeps the original file beside it as `wbmp_pins_1.0.txt`. You need it
only to go back to 1.0: stop the server, delete `wbmp_pins.txt` and rename the copy to `wbmp_pins.txt`. Players who set their PIN
later set it again. **Once you know you will not go back, delete the copy, and until then give it to nobody:** the players' PINs are
much easier to guess from it than from the new file.

**The players' launcher notices when the server is not the one it was last time** and asks them whether to give it their PIN. This
happens when you delete the world's folder or change the number of slots (8, 16, 32). Tell them beforehand. Moving the whole folder to
another PC, a new address or "New world" does not cause it.

- **To go back to your copy:** stop the server, put the copied folder in place of the current one and start the server.
- **To move the world to another PC:** install the server there and put everything you copied in the same places. Without
  `whitelist.txt` anybody can join.
- **To go back only a little:** stop the server, open a command line in its folder and type `wbmp-server.exe --battle --arena --load 11`. The
  console command `backups` shows how old each of the slots 10 to 13 is and which day of the campaign it holds. The save you left
  stays until the next day, so you can go back to it the same way.
- **When the world keeps crashing after its start:** the server tries the newest save three times in a row, then goes back to a
  slightly older one by itself. It says so in the console and to every player who joins, with the number of game hours lost. Nothing
  is deleted: the save the world crashed from is in the folder `suspect_<date_time>` beside the others, with a note on how to try it
  again. If you do not want this, put the line `backup_fallback = 0` into `server.cfg`.
- **To start again:** tick **New world** before starting. The old saves are overwritten one by one, so copy the folder first. The
  console command `wipe yes` starts a new campaign too, but the players keep their characters.

## Updates

The server looks for a new version by itself. It downloads it at once but installs it only when nobody plays. Then it saves the
world and starts again in about a minute. Your friends' launchers update when they open.

A server the player's launcher downloaded is updated with the launcher. When you no longer want to host, the button **Remove the
server** deletes it. The worlds and the settings stay.

When a friend already has the new version and cannot get in, do not wait: type `/restart` in the game as an admin, or `update` in the
console.

## All day long: a Windows service

A server that should start with the PC and get up after a crash can run as a Windows service. Open the server's folder, start
a command line **as an administrator** in it and type:

```
wbmp-server.exe --install-service --battle --arena
```

Somebody must be signed in to Windows on that PC (the screen may be locked), because the game needs a desktop. The console works as
before. `wbmp-server.exe --uninstall-service` removes the service, the world stays.

Each battle is a whole game in memory: count about 1.3 GB for the world and 1.4 GB for every battle that runs at the same time.

## Your own rules and events

A server can have its own commands, events and quests written in Lua. Players install nothing. Ready-made ones are in the server's
folder under `scripts\examples`. How to begin: [the guide to server scripts](scripting.md).

## When nothing helps

Click **Send logs** in the launcher on the PC with the server, and write what happened and when to
[GitHub Issues](https://github.com/ondrejlohnisky/warband-online-campaign/issues). Without your message we do not know what to look
for in the logs.
