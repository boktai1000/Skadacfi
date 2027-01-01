# Raka's Skada Chat Frame Integrator for WoW Forever

Puts [Skada](https://github.com/zarnivoop/skada) windows into chat tabs. This is an unofficial version of [Raka's addon](https://www.curseforge.com/wow/addons/rakas-skada-chat-frame-integrator) that works on World of Warcraft: Forever.

## Install

You need Skada. With [instawow](https://github.com/layday/instawow):

```
instawow install github:boktai1000/Skadacfi
```

If the folder is already there from a zip: `instawow install --replace github:boktai1000/Skadacfi`. After that, `instawow update` is enough.

By hand: download the zip from the [newest release](https://github.com/boktai1000/Skadacfi/releases/latest) and unzip the folder `Skadacfi` into `_forever_\Interface\AddOns`.

## Use

Create a chat window called `Skada`, then type `/scfi`.

| Command | What it does |
|---|---|
| `/scfi` | Put all saved Skada windows into their chat tabs |
| `/scfi 2 threat` | Put the second Skada window into the chat tab "Threat" |
| `/scfi stat` | List the Skada windows and the offsets |
| `/scfi rm 2` | Release the second Skada window |
| `/scfi offset 0 1 1 0` | Move the left, right, top and bottom edge outward (negative: inward) |
| `/scfi offset reset` | Offsets back to 0 |
| `/scfi reset` | Forget everything and reload the UI |

## What's different from the original 0.5.5

See the [changelog](CHANGELOG.md). Loading on Forever is confirmed in the game. `/scfi offset` has only been tested outside the game so far.

## Credits and license

Made by Raka (Rakaloah on CurseForge), [MIT license](LICENSE). Changes for WoW Forever by boktai1000. Please report problems with this version [here](https://github.com/boktai1000/Skadacfi/issues), not to Raka.
