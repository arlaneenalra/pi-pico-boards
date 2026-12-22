# HSTX Feather + Adalogger stack case

OpenSCAD case for an Adafruit **Feather RP2350 HSTX** stacked on an
**Adafruit Adalogger FeatherWing** with an **HSTX-to-DVI adapter** (6055)
connected by FFC.

## Stack

- Bottom: Adalogger FeatherWing (PID 2922)
- Middle: 2.54 mm machine-pin/socket headers (round pins)
- Top: Feather RP2350 HSTX (PID 6000)
- DVI adapter (PID 6055) on an internal lid-hung shelf, HDMI facing the long side wall

The model is parametric (`hstx_stack_case.scad`). Defaults assume the measured stack:

- ~3/4 in overall stack height
- ~3/8 in gap from top of lower board to bottom of upper board (9.525 mm)

## Files

- `hstx_stack_case.scad` - parametric case source (bottom, top, assembly)
- `FUSBH-case.stl` / `FUSBH-cover.stl` - existing bare-feather case STLs (kept for reference)

## External access

- USB-C (Feather, -X end)
- MicroSD card slot (Adalogger, +X end)
- HDMI (DVI adapter, +Y long side)
- BOOT / RESET button access holes (lid, near USB end)

## Build

```bash
openscad -D 'part="bottom"' -o bottom.stl hstx_stack_case.scad
openscad -D 'part="top"'    -o top.stl    hstx_stack_case.scad
openscad -D 'part="all"'    -o all.stl    hstx_stack_case.scad
```

## Notes / fit-check before printing

- **Button positions are approximate.** The BOOT/RESET slots are placed near the USB
  end based on Adafruit CAD STL inspection; confirm against your board and adjust
  `feather_buttons_cutout()` if needed.
- **DVI adapter shelf position is parametric** (`dvi_x`, `dvi_y`, `dvi_shelf_z`).
  The adapter is mounted on a shelf hung from the lid above the feather stack with
  the HDMI connector exiting the long side wall (to avoid conflict with the SD slot
  on the end wall). Adjust after a dry fit with your FFC cable length/routing.
- **SD slot cutout** is sized generously; verify alignment with your Adalogger.
- Screw holes are sized for M2.5/self-tapping screws (`screw_hole_d`, default 2.6 mm)
  with counterbores on both halves.
- The case was modeled from Adafruit CAD dimensions and the measurements in this
  request; OpenSCAD was not available in this environment for a render check, so
  do a quick preview/fit check in OpenSCAD before printing.
