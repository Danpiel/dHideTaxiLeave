# dHideTaxiLeave changelog

## 1.1.0

- **Settings in the shared settings window.** `/dhtl` and the addon compartment open the addon's page
  in the settings window Danpiel's addons share (`/daddons`), in EllesmereUI's colours. What `/dhtl`
  printed before, the addon's view of the button and the frames under the mouse, is now `/dhtl dump`.
- The first release on GitHub.

The `.toc` lists a new file, `LibDanpielUI.lua`: restart the game after updating, `/reload` is not enough.

## 1.0.0

First version, for **WoW: Forever** (Interface 16001). On a flight-master flight Blizzard's leave button
sits beside the early exit button of EllesmereUI's Flight Timer, and both ask for the same early landing:
Blizzard's one is made invisible and unclickable while Flight Timer's button is on screen. Off the taxi
everything is given back, and whenever Flight Timer's button isn't positively seen, Blizzard's stays, so
there is always a way to land early.
