# reG2 dedicated server

A dedicated server runs a reG2 network game for everyone, with no window, no sound and nobody playing on it. It is the
game's own program started with `--server`, so it is always exactly the same build as the game of the same release.

It comes for Linux (`reG2-server-linux-x86_64.tar.gz`) and Windows (`reG2-server-windows-x64.zip`):

| File | What it is |
|---|---|
| `reg2-server` (Linux), `reg2-server.bat` (Windows) | the start script: the port, the maps and the player count are at its top |
| `reg2-server.service` (Linux) | a systemd unit, to run the server as a service that starts with the machine |
| `bin/` (Linux), `reg2-server.exe` and its DLLs (Windows) | the program and its libraries |

## What you need

- Linux: an x86_64 machine with glibc 2.29 or later (Debian 11, Ubuntu 20.04 or anything newer). A small VPS is
  enough. No desktop, graphics or sound libraries are needed.
- Windows: Windows 10 or later, 64-bit.
- The GTA2 data files. **reG2 does not include or distribute the game**: you bring the data files, from your own
  copy or from GTA2's free 2004 release (below).
- One open UDP port, 27920 by default.

### The data files

The server needs only the files at the top of GTA2's `data/` folder, about 35 MB, not its subfolders (audio, movies,
menus). Put them in a `data/` folder next to the start script.

Rockstar gave GTA2 away in 2004; its installer, `GTA2INSTALLER.exe`, is kept on the Internet Archive
([gta2_rockstar-classics](https://archive.org/details/gta2_rockstar-classics)).

**On Windows**, the simplest is to install the game first. reG2's own setup (start `reg2.exe` of the game's Windows
package, **Install from a file**, then `GTA2INSTALLER.exe`) puts the files in `%APPDATA%\reG2\data`; the free
release's installer, run normally, puts them in the `data` folder of the GTA2 folder it shows (under Program Files).
Then, in a command prompt in the server's folder, copy the files at the top of that folder (not its subfolders) into
`data\`:

```
robocopy "%APPDATA%\reG2\data" data
```

**On Linux, from the free release.** The installer is a Windows program, but its game files sit at fixed places
inside it, as InstallShield cabinets that `unshield` reads. First install unshield, with the line for your system:

```bash
sudo apt install unshield          # Debian, Ubuntu
sudo dnf install unshield          # Fedora
sudo pacman -S unshield            # Arch
```

Then, in the server's folder, run:

```bash
# Download the installer (346 MB); with wget: wget https://archive.org/download/gta2_rockstar-classics/GTA2INSTALLER.exe
curl -fLO https://archive.org/download/gta2_rockstar-classics/GTA2INSTALLER.exe
# Check it is the right file: this must print 0cd380498dfbe62448d56aaddd3e36593cfda324aa8a3972b06a02d015b083a0
sha256sum GTA2INSTALLER.exe
# A temporary folder
mkdir gta2-tmp
# The installer's first cabinet, at this place in this exact file
dd if=GTA2INSTALLER.exe of=gta2-tmp/data1.cab iflag=skip_bytes,count_bytes skip=394410 count=582812
# The cabinets' index
dd if=GTA2INSTALLER.exe of=gta2-tmp/data1.hdr iflag=skip_bytes,count_bytes skip=977262 count=71292
# The cabinet that holds the game's files
dd if=GTA2INSTALLER.exe of=gta2-tmp/data2.cab iflag=skip_bytes,count_bytes skip=1048598 count=359762427
# Extract the game's files
unshield -g "App Executables" -d gta2-tmp x gta2-tmp/data1.cab
# Copy the files at the top of its data folder (35 MB) into data/
mkdir -p data
find gta2-tmp/App_Executables/data -maxdepth 1 -type f -exec cp {} data/ \;
# Delete the temporary folder and the installer
rm -r gta2-tmp GTA2INSTALLER.exe
```

It needs about 1.1 GB free while it runs. The free release has the English and Spanish texts only, which is all a
server needs.

**On Linux, from a PC where reG2 is set up** (its setup put the files in `~/.local/share/reG2/data/` on Linux,
`%APPDATA%\reG2\data\` on Windows). From Linux:

```bash
rsync -a --exclude='*/' ~/.local/share/reG2/data/ user@server:reG2-server-linux-x86_64/data/
```

From Windows (PowerShell, with the OpenSSH client), copying the whole folder is simpler (about 400 MB):

```
scp -r "$env:APPDATA\reG2\data" user@server:reG2-server-linux-x86_64/
```

The data must be the same as the players'. A player whose `data/nyc.gci` differs is refused.

## First start

On Linux:

```bash
tar -xzf reG2-server-linux-x86_64.tar.gz
cd reG2-server-linux-x86_64
# copy the data files into data/ (above), then:
./reg2-server
```

On Windows: extract the zip, copy the data files into its `data` folder (above), then double-click `reg2-server.bat`.

The server prints its log in the terminal or its window. It is ready when it prints a line like
`net: server on port 27920, 6 player slots, downtown-6P.scr, reG2 0.2.0 1a2b3c4d5e`: players can join. Ctrl-C (or
closing its window, on Windows) stops it, after telling the players.

## Open the port

Players reach the server on **UDP 27920**. Open it at every step between them and the server:

- **The machine's firewall**, if it has one: `sudo ufw allow 27920/udp` (ufw), or
  `sudo firewall-cmd --permanent --add-port=27920/udp && sudo firewall-cmd --reload` (firewalld). Windows asks at the
  server's first start: allow it, on public networks too for players from the internet. Or, in a command prompt run
  as administrator:
  `netsh advfirewall firewall add rule name="reG2 server" dir=in action=allow protocol=UDP localport=27920`
- **The provider's firewall** (a VPS's "security group" or "firewall" page): allow UDP 27920 in.
- **A home router**, for a server at home: forward UDP 27920 to the server machine's LAN address (192.168.x.y). The
  address to give to players is then the router's public address (what a "what is my IP" page shows).

On a LAN, nothing needs forwarding: players use the server's LAN address.

## How players join

Players need **the same reG2 release** as the server (the same version and commit); any other build is refused.
In the game: **Multiplayer** in the start menu, type the server's address and a name, then **Join game**. From a
terminal: `./reg2 --connect <address>`. For a server on another port, add it to the address: `<address>:27921`.

## Settings

Edit the top of `reg2-server` (Linux) or `reg2-server.bat` (Windows, the same names after `set`):

```sh
PORT=27920
MAPS=
PLAYERS=6
OPTIONS=""
```

Options given to the script are added after these and win, so you can try one without editing it:
`./reg2-server --maps res-6p --players 4` (Windows: `reg2-server.bat --maps res-6p --players 4`).

| Option | What it does |
|---|---|
| `--maps a,b,c` | the map rotation, a round on each in turn |
| `--players N` | player slots, 1 to 10. The game's maps are made for 6 |
| `--gametype 1-3` | 1 frags (the default), 2 points, 3 tag |
| `--fraglimit N` | frags to win a round, 10 (in a points game it is money, 10000) |
| `--timelimit min` | a round's time limit in minutes |
| `--police [stars]` | police on (off by default) |
| `--arena hunter,hunter` | bots on the server, one per name, so one person has someone to play against. A person who joins takes a bot's place |
| `--port N` | another UDP port |

**Maps.** With `MAPS` empty the server plays every map in `data/`, in turn, by name. A map is named by its `.mmp`
file without `.mmp`: `ls data/*.mmp` (Windows: `dir data\*.mmp`) lists them, and the log shows the rotation
(`net: maps in turn: ...`). To play only some, list them: `MAPS=res-6p,mp1-6p`. A map added to `data/` (its `.mmp`
and the files it names) is played too.

Examples, in `OPTIONS` or after `./reg2-server`:

```bash
--gametype 2 --timelimit 10            # a points game, 10 minute rounds
--fraglimit 20 --police                # 20 frags to win, with the police
--arena hunter,hunter,soldier          # three bots
```

`./bin/reg2 --help` (Windows: `reg2-server.exe --help`) lists every option.

## Run it as a service (Linux)

To keep the server running after you log out and start it with the machine, install it in `/opt/reg2-server` with a
user of its own (it writes in its folder):

```bash
sudo mv reG2-server-linux-x86_64 /opt/reg2-server
sudo useradd --system --home-dir /opt/reg2-server --shell /usr/sbin/nologin reg2
sudo chown -R reg2: /opt/reg2-server
sudo cp /opt/reg2-server/reg2-server.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now reg2-server
```

| | |
|---|---|
| the log, live | `journalctl -u reg2-server -f` |
| is it running? | `systemctl status reg2-server` |
| after editing `reg2-server` | `sudo systemctl restart reg2-server` |
| stop it | `sudo systemctl stop reg2-server` |

### Updating

Players and server must move to a new release together. Replace only `bin/`, which keeps your `data/` and your
settings in `reg2-server`:

```bash
tar -xzf reG2-server-linux-x86_64.tar.gz
sudo systemctl stop reg2-server
sudo rm -rf /opt/reg2-server/bin
sudo cp -r reG2-server-linux-x86_64/bin /opt/reg2-server/
sudo systemctl start reg2-server
```

## Troubleshooting

- **"the server runs reG2 X, you run Y"**: the player's game is another build. Everyone needs the release the server
  runs; update the server or the game.
- **"your data/nyc.gci differs from the server's"**: the player's GTA2 data is not the server's. Copy the data files
  from the same GTA2 copy.
- **Nobody can join, the join times out**: the port is closed somewhere. Check the machine's firewall, the provider's
  firewall and, at home, the router's forwarding (UDP, not TCP). Check that players use the right address.
- **The server stops at once** (exit code 1; on Windows its window stays open to read it) with:

  ```
  Server: no data/fstyle.sty in /opt/reg2-server
  Server: no data/nyc.gci in /opt/reg2-server
  Server: no data/e.gxt, f.gxt, g.gxt, i.gxt or s.gxt in /opt/reg2-server
  Server: that is the --data; --data <folder> or GTA2_DIR=<folder> for another (the one holding data/)
  Server: copy the files at the top of your GTA2 data/ folder (about 35 MB) to /opt/reg2-server/data, see the server's README.md
  ```

  The data files are not in `data/` next to the start script, or not all of them. Copy them there ("The data files"
  above). A server never starts the game's setup screens: it only says what is missing and where.
- **The server stops at once with "net: no map data/<name>.mmp"**: a map name in `MAPS` is misspelled (see `ls
  data/*.mmp`), or its files are missing from `data/`.

More about hosting and the network game: [netcode.md](https://github.com/reG2-project/reG2/blob/main/port/docs/netcode.md#hosting-a-game).
