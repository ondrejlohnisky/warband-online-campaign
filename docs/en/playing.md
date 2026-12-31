# Help for players

**English** · [Česky](../cs/playing.md)

From the download to the first ride with your friends, and what to do when something stops you. If you run the world for others,
read [Hosting a world](hosting.md) as well.

## What you need

- A PC with Windows 10 or 11.
- Your own Mount & Blade: Warband from Steam, version 1.174 (the one Steam installs today). Warband from GOG or from the TaleWorlds
  website does not work, and neither does Bannerlord.
- Steam running and signed in while you play.
- The game's serial key, which joint battles check. Steam shows it: Library → right-click the game → Manage → CD keys. If the game
  does not have it yet, the launcher asks for it.

## Download and warnings

Take **WBMP-Setup.exe** only from [the website](https://wbmp.bestcraft.cz/en/) or from
[GitHub](https://github.com/ondrejlohnisky/warband-online-campaign/releases). The programs carry no paid signature, so Windows does not
know who made them and says so:

- **The browser** says the file is not commonly downloaded: open the list of downloads, click the three dots next to the file and
  choose **Keep**.
- **"Windows protected your PC":** click **More info**, then **Run anyway**.
- **The antivirus deleted wbmp.dll or the installer:** restore the file from quarantine and add an exception for the folder
  `%LOCALAPPDATA%\WBMP`. WBMP loads its own library into the game, which some antiviruses take for an attack.
- **Error 0xc0e90002:** Smart App Control blocks every program without a signature and knows no exceptions. It can only be turned
  off as a whole (Windows Security → App & browser control). Defender stays on.

The installer adds its own module next to the game's Native. Your single-player game and saves stay as they are.

## The first start

1. Open **WBMP - Warband co-op** from the desktop.
2. Pick a server in the list, or type the code or the address your friend sent you into **Server address**.
3. Make up a **name** for the game and a **PIN** of at least 3 characters. The PIN guards your character on that server: remember it,
   you will need it on another PC. On a stranger's server use another PIN than with your friends. The launcher remembers one for
   each server.
4. Click **Connect**. The game starts and joins by itself. The first time you make your character as in single player.

New to Warband? **Combat tutorial** in the launcher teaches you to fight and ride, without a server.

## Your first minutes on the map

- **Enter** opens the chat, **Tab** shows who is playing.
- Time runs only while somebody moves or waits. When everybody stands, the world stands too. That is not a fault. On servers for 16
  and 32 players time runs all the time.
- To meet a friend, agree on a town and ride there. When you ride into the friend's party, you can talk, trade, travel together or
  fight.
- A battle of another player shows on the map. Ride up to it and choose a side to join it.
- Quit whenever you like, the server keeps your character. Lords and bandits leave your party alone, but another player may attack
  it. It is safe in a town or castle of your own. If you have none, it stays where it stands on the map.

## Keys

The other keys are the same as in Warband.

| Key | What it does |
|---|---|
| Enter | opens the chat |
| Tab on the map | shows who is playing |
| Right click on a player's party | offers **Travel together**: your party follows theirs |
| F at a player | a talk in a tavern, a hall or the street |
| F at a bench or a chair | you sit down; X or F gets you up again |
| G at a player | a toast, a bow, a handshake or an embrace |
| F4 in a field battle | the formation of the selected divisions |
| Backspace in a battle | the battle map with the orders |

## When you cannot connect

| What you see | What to do |
|---|---|
| Warband was not found | Install the game from Steam; the launcher finds it by itself. If it is installed and still not found, click **Connect** and show it mb_warband.exe. |
| Another version of the game | In Steam right-click the game → Properties. Under Betas choose none, under Installed Files click Verify integrity of game files. |
| Steam is not running | Start Steam, sign in and click **Connect** again. |
| Wrong PIN | First time on this server? Somebody else has that name: pick another one. If it is your name, enter your PIN of this server: it is the same at every address of the server (home network, VPN, internet). The host can clear a forgotten one. |
| The server shows another key than last time | Ask the host whether they set the server up again or changed the number of slots. If so, confirm the join. If they know of nothing, do not join: somebody may be posing as their server to get your PIN. |
| The server is full | Pick another server, or wait until somebody leaves. When every character slot is taken, only the host can free one. |
| The server does not answer | Check the code or the address with its host, and whether the server is running. With a VPN, both of you must be connected to it. |
| Another version of WBMP | Close the game and open the launcher: it updates itself. If you have the newer version, the server updates once nobody plays on it. |
| The game asks for a serial key | Steam → Library → right-click the game → Manage → CD keys. Copy the key and paste it in the launcher. |
| The connection drops while you play | The game waits and offers to try again. Your character is safe on the server. |

## Write to us

In the launcher click **Send logs**, then write on
[GitHub Issues](https://github.com/ondrejlohnisky/warband-online-campaign/issues) what you were doing, what happened and at what time.
The logs say what the program did, not what you saw on the screen.

## Uninstalling

Windows Settings → Apps → WBMP → Uninstall. Warband and your single-player saves stay. Your character stays on the server and waits
for your name and PIN.
