# Nono Lens

A [QuarterMaster](https://github.com/Gamiseus/QuarterMaster) mod for Mud and Blood that adds a few lines to
the soldier tooltip. Each line is an option under Mod Options. It needs no other mod.

![The lines Nono Lens adds: cover value, cam net state and the cover fix check](images/tooltip-lines.png)

The lines sit in a small panel against the right edge of the game's own tooltip, in the game's font and style.

| Line | What it shows | Default |
|---|---|---|
| CVR | The cover the soldier stands in. With [HappiCroco's Fixes](https://github.com/HappiCroco/happi-fixes)' cover fix on, the best of overlapping covers (what the game rolls against); otherwise the first one, as in the unmodded game. | on |
| NET | Classic: "hidden" when a cam net keeps him out of the 6-man squad count, "spotted" while an Sd.Kfz 222 has revealed the nets. | on |
| FIX | In overlapping cover only: the lower cover the game used before the cover fix ("was N%"), or "off, best N%" with the fix off. A check for the curious. | off |

The cover number is the cover's full value: side cover only counts against shots from the far side, and
snipers ignore cover.

## Install

In the QuarterMaster launcher: Mods > Browse, find Nono Lens, install it and tick it in your profile.
Or download `nono-lens.zip` from the latest release and unpack it into your mods folder.
