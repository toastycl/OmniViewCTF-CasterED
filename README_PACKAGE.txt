OmniViewCTF - Caster Edition v2.3
====================================

Edit by ToastyCL
Build date: 7 December 2026

ABOUT
-----
OmniViewCTF - Caster Edition is a broadcast-oriented spectator HUD for Unreal Tournament 99 CTF.

This package focuses on a cleaner caster layout, compact SmartCTF statistics, item timers, Player Cam, comparison tools, and improved spectator controls.

Tournament broadcasts in v2.3

In Stream Settings, enable Show tournament series, enter a title, both team names and up to five unique map filenames, then select Apply. For example, Pace and CTF-Pace.unr match the same map. Include edition suffixes such as Bleak-CE100. Keep the same team colors throughout the series.

Each map row shows flag captures. The header counts maps won. Keep the spectator HUD active through the end of each map to record its result. Results are saved locally and follow the map when you reorder the list. Review held lets you confirm an interrupted result. If a BO3 ends 2–0, remove the unplayed map and apply the edit to finish the series.

The scoreboard marks the player on camera with a pointer and an amber row. The kill feed can color each player by team. The compact series panel shares the lower HUD with Last cap and MVP. In Free Spect, floating player names give the AMP and BELT panels room.

With General → Show accuracy info enabled, the spectator bar can show the observed player's hit percentage for the equipped weapon, accumulated over the current map. The indicator appears when the server supplies a reading and the bar has room.

Installation and optional server features

Close UT and copy the contents of the release ZIP's System/ folder to the caster's UnrealTournament/System/. On upgrade, keep your existing .ini to preserve your settings. Open Mod → OmniViewCTF - Caster Edition → Start.

Server administrators can install the following features independently. Their compiled packages are in OptionalServer/System/ in the release ZIP. Copy the selected package to the server's System/ folder and restart the server after configuring it.

- Weapon accuracy requires an existing UTSAccuBeta4_2 installation. Under [Engine.GameEngine], enable the following entries once.

ServerPackages=UTSAccuBeta4_2
ServerActors=UTSAccuBeta4_2.UTSDamageMut
ServerPackages=OVAccuracy
ServerActors=OVAccuracy.OVAccuracyRelay


- Confirmed headshots require ServerPackages=OVHeadshots in the same section and OVHeadshots.OVHeadshotRelay in the startup mutator list. If the server uses a download redirect, distribute the matching client-downloadable packages there.
- Custom Unreal Arena AMP timer uses ServerActors=OVAmpTimer.OVAmpTimerActor in the same section on servers running UAAmplifier. This keeps the map pickup visible to the caster throughout its respawn. Servers with the stock AMP already use the regular item timer.

STARTING THE MOD
----------------
Open:

Mod -> OmniViewCTF - Caster Edition -> Start

Caster Edition does not use AutoStart.

RECOMMENDED KEYS
----------------
Open:

Mod -> OmniViewCTF - Caster Edition

Configure:

- Player Compare key
- MVP Focus key
- Player Cam key
- View toggle key

PLAYER CAM
----------
1. Spectate a player.
2. Press the configured Player Cam key.
3. The secondary camera locks to that player.
4. You can change your main spectator target without moving Player Cam.
5. Press the same key again to close it.

VIEW TOGGLE
-----------
The View toggle key switches the main spectator camera between:

BehindView 0
BehindView 1

WEAPON / AMMO
-------------
While spectating a player, the lower HUD shows the current weapon on the same line.

Example:

Spectating PlayerName [RED] | Flak Cannon 7

For weapons without a meaningful ammo counter:

Spectating PlayerName [RED] | Impact Hammer

The information updates automatically when the player changes weapon or ammunition changes.

SCOREBOARD
----------
Columns:

# | Player | CAP | GRB | FK | COV | SEA | FRG | EFF

The scoreboard supports up to 16 players per team.

CHAT / KILL FEED
----------------
- Chat is positioned below the RED scoreboard.
- Kill feed is positioned below the BLUE scoreboard.
- Say: has a dedicated row.
- The positions automatically follow the current team-table height.

JUMP BOOTS
----------
While spectating a player with Jump Boots:

Boots

is shown in the lower spectator HUD.

When the remaining replicated charge is available:

Boots 3
Boots 2
Boots 1

is shown instead.

FILES
-----
OmniViewCTF_CasterED.u
OmniViewCTF_CasterED.int
OmniViewCTF_CasterED.ini
README_PACKAGE.txt

CREDITS
-------
Original OmniView4CTF:
Waylander / double_u

Previous fork:
v1.1 rX edit

Caster Edition development:
ToastyCL

Please preserve the original credits and fork history when redistributing modified versions.
