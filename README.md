# laboratory-tongs

Print-in-place laboratory tongs, made in OpenSCAD. The two arms print as one
piece, joined by a captive hinge pin, with no assembly.

<img src="assets/laboratory-tongs.png" alt="The tongs, the two arms in orange and blue, printed slightly open" width="600" />

## How it works

- **Hinge.** A double-cone pin hangs from one arm through a matching socket in
  the other: a bulb on the bed, a 45° taper in to a 5 mm neck, and a 45° flare
  back out into the arm. The socket is the pin's profile grown by `clearance`,
  so the gap is the same on every face, and every overhang is 45°.
- **Printed open.** The socket arm prints turned `print_open_angle` degrees
  open, so the arms' side faces print apart rather than 0.6 mm from each other.
- **Jaws.** The jaw tips turn up at 45°, and the closed jaws form a round
  17.8 mm grip hole.

The print is 168.4 × 61.5 × 19.3 mm.

## Make one

Open `laboratory-tongs.scad`, set the parameters in the Customizer, render,
and export an STL, or run `just stl` to write `out/laboratory-tongs.stl`.
Print it flat, as it comes out. Every overhang is 45°, so it needs no supports.

If the hinge fuses, raise `clearance` (0.4 to 0.45 mm); if it is loose, lower it.

## Parameters

| Parameter          | Default | Meaning |
| ------------------ | ------- | ------- |
| `part`             | `print` | `print` for the print, `pin_arm` or `socket_arm` for one arm, `hinge_section` to cut the hinge in half for inspection. |
| `print_open_angle` | 5       | How far open the socket arm prints, in degrees. |
| `clearance`        | 0.35    | Gap square to every hinge face, in mm. |
| `jaw_gap`          | 0.6     | Gap between the jaws' inner faces when closed, in mm. |
| `top_chamfer`      | 1.0     | 45° chamfer on the top edges, in mm. Must be more than 0. |
| `bottom_chamfer`   | 0.4     | 45° chamfer on the bottom edges, against elephant's foot, in mm. Must be more than 0. |
| `thickness`        | 10      | Arm thickness, in mm. |
| `jaw_length`       | 80      | Pivot to the start of the upturned tip, in mm. |
| `jaw_width`        | 4       | Jaw width, in mm. |
| `grip_d`           | 17.8    | Diameter of the grip hole the closed jaws form, in mm. |
| `grip_x`           | 54.2    | Pivot to the grip hole's centre, in mm. |
| `grip_ring`        | 4       | Wall around the grip hole, in mm. |
| `loop_center`      | [57, -14.3] | Finger loop centre, in mm. |
| `loop_outer`       | [36, 28] | Finger loop outside size, in mm. |
| `loop_inner`       | [28, 20] | Finger loop hole size, in mm. |
| `handle_width`     | 4       | Handle beam width, in mm. |
| `tip_run`          | 12.5    | Length of the 45° upturned tip, in mm. |
| `tip_height`       | 6.8     | Tip height at its end, in mm. |
| `hub_d`            | 13      | Hinge hub diameter, in mm. |
| `pin_neck_d`       | 5       | Pin neck diameter, in mm. |
| `pin_lip`          | 1.5     | How far the pin's bulb reaches under the socket, in mm. |
| `pin_neck_h`       | 1.5     | Pin neck height, in mm. |

## Development

With [just](https://just.systems/) and OpenSCAD, `just test` renders every
part with no error or warning, checks the arms do not touch when closed or at
the print angle, and checks the hinge gap is between 0.33 and 0.37 mm on a
slice through the pivot. `just check` checks the `.scad` files are formatted
with [topiary](https://github.com/tweag/topiary) 0.8.0; `just fmt` formats
them. `just images` renders the picture in `assets/`.

## License

MIT. See [LICENSE](./LICENSE).
