# dHideTaxiLeave

A small World of Warcraft: Forever addon. On a flight-master flight Blizzard shows its leave button next
to the early exit button of [EllesmereUI](https://www.curseforge.com/wow/addons/ellesmereui)'s Flight
Timer, and both ask for the same early landing. dHideTaxiLeave makes Blizzard's button invisible and
unclickable for as long as Flight Timer's button is on screen.

- **Fails safe.** The button goes only while Flight Timer's early exit button is positively seen: with
  Flight Timer off, its Early Exit Button off, its bar lost after a reload mid-flight, or EllesmereUI's
  internals renamed, Blizzard's button stays, so there is always a way to land early.
- **Alpha and mouse, not Hide.** The button's visibility belongs to Edit Mode; off the taxi everything
  is given back and Blizzard drives the button as before.
- **Settings:** `/dhtl` or the addon compartment, a page of the settings window Danpiel's addons share
  (`/daddons`, [LibDanpielUI](https://github.com/Danpiel/LibDanpielUI)).
- **Diagnostics:** every change of state goes to `dHideTaxiLeaveDB.log` (written on `/reload` or
  logout); `/dhtl dump` prints and logs what the addon sees and the frames under the mouse.

На русском: в полёте на такси прячет кнопку Blizzard «Остановиться», пока Flight Timer из EllesmereUI
показывает свою кнопку досрочной посадки. Настройки — `/dhtl` или общее окно `/daddons`.

## Install

Unpack `dHideTaxiLeave-<version>.zip` from the
[latest release](https://github.com/Danpiel/dHideTaxiLeave/releases/latest) into
`World of Warcraft\_forever_\Interface\AddOns`; the folder must be called `dHideTaxiLeave`.

## Releases

A release goes out by itself: when `## Version:` in `dHideTaxiLeave.toc` names a version that has no tag
yet and `CHANGELOG.md` has its `## <version>` section, `.github/workflows/auto-release.yml` tags it and
starts `release.yml`, which checks the code and publishes the zip as a GitHub release. The embedded
`LibDanpielUI.lua` is a copy of [LibDanpielUI](https://github.com/Danpiel/LibDanpielUI); its `sync.py`
keeps the copies equal.

## Licence

MIT, see [LICENSE](LICENSE).
