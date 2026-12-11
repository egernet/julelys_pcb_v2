# Enclosure: Raspberry Pi 4 + Julelys HAT v4 + 30 mm fan

`julelys_pi4_hat_case.scad` (OpenSCAD 2021.01+) is a two-part box: a base
that holds the Pi 4 with the HAT on top and the fan in a side wall, and a lid. All
dimensions are parameters at the top of the file.

Outside: 91.3 x 71.6 x 35 mm (base 33 mm + lid 2 mm).

```bash
openscad -D 'part="base"'   -o julelys_case_base.stl   julelys_pi4_hat_case.scad
openscad -D 'part="lid"'    -o julelys_case_lid.stl    julelys_pi4_hat_case.scad
openscad -D 'part="spacer"' -o julelys_case_spacer.stl julelys_pi4_hat_case.scad
openscad julelys_pi4_hat_case.scad          # preview with dummy boards
```

## Layout

- **Base:** Pi 4 on four 4 mm standoffs, screwed from below. No screw posts:
  the boards and their spacers hold the base and the lid together. Openings for
  USB-C, 2x micro-HDMI and audio (bottom edge), USB 2.0, USB 3.0 and Ethernet
  (right edge), microSD and the V_IN wires (left edge). The HAT's USB-C is
  only for debugging and has no opening. The
  fan grille is in the GPIO-side wall; exhaust slots high in the bottom wall
  and in the floor under the Pi.
- **Lid:** a window over the XH outputs J4-J11 and the V_IN terminals (the
  cables leave upwards, and the terminal screws can be reached), holes for the
  LEDs D1-D3, D5, D9 and the BOOT/RESET buttons, a slot over the J12 pin
  header (a Dupont plug on it is taller than the box), and exhaust slots over the
  USB/Ethernet end. 2 mm bosses under the lid rest on the upper spacers.
- **Fan:** 30 x 30 x 7 mm, holes 24 mm apart, standing inside against the
  GPIO-side wall and blowing in across the Pi and the HAT. It sits right of the
  2x20 header and socket (x 49-79), because they form a plastic wall along that
  edge and would block the air under the HAT. The box is 10 mm wider on that
  side for the fan and its nuts (3.8 mm from the fan to the board edge, about
  1.8 mm once the 2 mm nuts are on). The
  M2.5 x 14 mm screws that come with it go in from outside through the wall and
  the fan, with the nuts inside. Power it from the HAT's J12 (pin 1 GND, pin 2
  +5V): the Pi's own 5V pins are under the HAT. Mount it with the label (the
  outlet side) facing into the box.

## Stack

| Height above the floor | |
|---|---|
| 0-2 mm | floor |
| 6 mm | Pi underside (standoffs 4 mm) |
| 18.4 mm | HAT underside (11 mm above the Pi: the HAT's socket on the Pi header) |
| 20 mm | HAT top |
| 30 mm | top of the V_IN terminals |
| 33 mm | lid underside |

## Mounting

Per mounting hole two **M2.5 x 11 mm male-female hex spacers**, both male end
up (8 in all):

```
 nut      ═╦═  lid (2 mm) + boss (2 mm)
           ║   upper spacer, male end up through the lid
          ═╬═  HAT
           ║   lower spacer, male end up through the HAT
          ═╬═  Pi
           █   standoff in the base
 M2.5x10  ═╩═  from below, head recessed in the floor
```

1. Put the Pi (with its microSD card) on the standoffs.
2. From below: **M2.5 x 10 mm** through the floor and the Pi into the four
   lower spacers.
3. Press the HAT onto the GPIO header, over the male ends.
4. Screw the four upper spacers onto the male ends; that clamps the HAT.
5. Fan in the GPIO-side wall (M2.5 x 14 mm and nuts), its lead on J12.
6. Lid over the male ends, four **M2.5 nuts** on top.

A 6 mm male thread sticks out 2 mm above the lid. If the spacers have a
shorter thread, lower `lid_boss_h` (or the lid) to match.

## Printing (FDM)

Made for a 0.4 mm nozzle and 0.2 mm layers, PLA or PETG, no supports:

- **Base** floor down, **lid** top down (the STL is already turned over).
- The round holes in the walls (audio 7.5 mm, fan screws) are small enough
  to print without support, the fan grille is vertical slots, and the port
  openings have flat tops short enough to bridge (at most 17 mm).
- The screw recesses in the floor are closed by a two-layer bridge (a slot,
  then a square), so the layer over them does not sag into the hole.
- The bed-side edges have a 0.6 mm chamfer against elephant foot.
- Holes are 3.0 mm for M2.5 because printed holes come out small. If the lid
  is too tight or loose on the base, change `fit` (now 0.35 mm per side).

## Not yet checked on a print

Port positions come from the Pi 4 mechanical drawing and the HAT from
`Julelys.kicad_pcb`. Print the base first and check the fit of the ports before
printing the lid.
