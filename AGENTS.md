# AGENTS.md

Instructions for AI coding agents working in this repository.

## Project

Print-in-place laboratory tongs in OpenSCAD: one file, `laboratory-tongs.scad`,
with its parameters at the top for the Customizer. The README describes the
design.

## Commands

```sh
just check        # topiary formatting check (CI-equivalent)
just test         # render every part, check the arms stay apart and the hinge gap
just fmt          # format the .scad files
just stl          # write out/laboratory-tongs.stl
just images       # render assets/laboratory-tongs.png
```

## Conventions

- The hinge is defined by two r-z profiles, `pin_arm_cut_2d()` and
  `socket_arm_cut_2d()`; the socket is the pin grown by `clearance`. Change the
  profile, not the clearance, to change the hinge shape.
- Every overhang is 45° or steeper: the tip underside, the pin's flare, the
  socket's lower cone. Keep it so; the part prints without supports.
- Each arm is wrapped in `render()`, so the preview shows the finished mesh.
  Without it, the preview draws the hidden copy of each hub and the two arms
  flicker where their hubs coincide.
- A file that `use`s the design must set `$fn = 64` itself: `$fn` does not
  carry through `use`, and a coarse hinge reads as a smaller gap.
- `just test` checks the defaults. After changing `clearance`, update the
  bracket in the `test` recipe.

## Constraints

- Do not commit STL files; `just stl` reproduces them into the ignored `out/`.
- Do not add AI attribution to commits or PR descriptions — no co-author
  trailers, session links, or "generated with" footers.
- Do not let a check report success when it could not run.
