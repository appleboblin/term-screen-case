# Retro monitor case for the Corne screen dongle

A 3D-printed desk case shaped like an old CRT computer. It holds a Seeed XIAO nRF52840 and a
Waveshare 1.69" Touch LCD (27057). The screen's firmware is `zmk-term-screen`, built from `zmk-config`.

![The retro monitor case with the small keyboard stand](images/monitor.png)

These are pictures of the 3D model, not photos. To turn it around and try the options yourself, download
`viewer/dongle-housing.html` and open it in a browser.

| Pulled apart | Back |
| --- | --- |
| ![The frame, screen, bezel, shell and stand pulled apart](images/parts.png) | ![The back, with vents and the USB port](images/back.png) |

**Colours:** Beige + NES, NES, IBM Model M, BBC Micro

![The case in four colour themes](images/colours.png)

**Stands:** plain, small keyboard, large keyboard

![The case on each of the three stands](images/stands.png)

## Where things stand (Dec 4, 2026)

Nothing has been sliced or printed yet. The M2 screw kit is ordered. The screen arrives last.

**Next steps**

1. Print the shell, a stand, the knobs and the badge. None of them depend on the screen's thickness.
2. When the XIAO arrives, check that it clips into the shell, USB plugs in fully, and a paperclip reaches the reset button.
3. When the screen arrives, measure it (below), then print a bezel, and the frame if you want it.

**Measure before printing the bezel and frame**

| Measure | Expected | Setting in `hardware.scad` |
| --- | --- | --- |
| End of a brass post on the back → underside of the glass | 7.7 mm | `stack_h` |
| Glass thickness at the middle (post end → front of glass is about 9.5 mm in total) | 1.8 mm | `glass_t` |

If the first one is under 7.5 mm, don't tighten the screws: they would pull on the glass. Change `stack_h` and rebuild.
Also check that the screen's cable plug has room behind the screen.

**Still to decide**

- Stand: plain, small keyboard or large keyboard. The small keyboard is the favourite so far.
- Front: original bezel (black border shows) or centred bezel with the frame (border hidden).
- Colours: see the Colours menu in the 3D preview.

## What to print

All files are in `stl/`, already lying the way they should print. They are designed to need no supports.
Normal filament is fine; resin isn't needed.

| File | What it is | Colour in the "Beige + NES" theme |
| --- | --- | --- |
| `monitor-shell.stl` | Back of the monitor, holds the XIAO | Beige |
| `monitor-centered_bezel.stl` + `monitor-centered_frame.stl` | Front with the picture centred, and the press-in frame that hides the black border | Beige, black |
| `monitor-bezel.stl` | The other front: black border shows, no frame | Beige |
| `monitor-small_keyboard_stand.stl`, `monitor-keyboard_stand.stl` or `monitor-stand.stl` | Pick one stand | Dark grey-brown |
| `monitor-knobs.stl` | Three of each knob, so two sets are spares | Red |
| `monitor-badge.stl` | Blank badge | Black |

Overall size: 53 mm wide, 60 mm high, and 51 to 52 (plain stand), 69 (small keyboard) or 77 mm (large keyboard) deep.
The screen stands at 72° from the desk.

**Other parts**

- 8 × M2×6 button head screws: 4 for the screen, 2 for the bezel, 2 for the stand. Don't use washers.
- About 3 mm of red 1.75 mm filament for the power light. TPU works too.
- 4 × 8 mm stick-on rubber feet.
- A thin, flexible USB-C cable. The case is light, so a stiff cable can move it.

**Painting (optional)**

- Knob marks: push white acrylic paint into the groove, then wipe the top with a barely damp paper towel.
- Keys: paint only the tops. The gaps and sides stay the colour of the stand.

## Putting it together

1. Glue the knobs, badge and power light into their recesses on the bezel.
2. Put the screen into the bezel from the front, with its cable connector on the left seen from the front. On the centred bezel, a small round dot on the back marks that side.
3. Screw the screen on from behind with 4 screws.
4. Solder the wires to the XIAO (wiring: `zmk-config` `docs/term-screen/SPEC.md` §3) and test the firmware before closing the case. If the picture is upside down, set `DONGLE_SCREEN_FLIPPED`. Don't turn the screen around.
5. Clip the XIAO into the shell with its components facing down: USB end first, under the two lips at the back, then press the front down.
6. Slide the bezel into the shell and fix it with 2 screws from underneath.
7. Screw on the stand with 2 screws. It covers the bezel screws, so it goes on last.
8. Stick on the rubber feet and press in the frame.

To take the frame out, hook a fingernail under it at the slot below the screen. Don't push on the screen from behind.
The bezel and stand screws cut their own thread in the plastic, so tighten them gently.

## Changing the design

The design is OpenSCAD code:

| File | What it is |
| --- | --- |
| `monitor.scad` | The retro monitor |
| `hardware.scad` | Measurements of the screen and XIAO, shared by both designs |
| `case.scad` | The first design, a plain wedge. Kept as an alternative; prints from `stl/case-*.stl` |
| `parts/` | 3D models of the XIAO (official) and the screen (approximate) |
| `viewer/` | The 3D preview, its screenshots and the script that updates it |
| `images/` | The pictures in this README |

```bash
nix shell nixpkgs#openscad
./build.sh monitor          # rebuild the print files and check that no parts overlap (takes several minutes)
python3 viewer/update.py    # put the new parts into the 3D preview
viewer/pictures.sh          # redo the pictures in this README
```

Useful settings in `monitor.scad`:

- `fit` (0.2 mm): the gap on each side of every inserted part. Raise it if parts are too tight.
- `tilt` (72°): the screen's angle from the desk. Changing it means reprinting the shell.

The knobs sit in recesses instead of on pegs, so there is nothing thin to snap.

## Credits

The screen's mounting holes and outline come from the [Prospector](https://github.com/carrefinho/prospector)
case by carrefinho, licensed CERN-OHL-P-2.0.
