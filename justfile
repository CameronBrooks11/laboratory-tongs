default:
    @just --list

# Render every part, then check the arms never touch and the hinge gap holds
test:
    @just _render print
    @just _render pin_arm
    @just _render socket_arm
    @just _render hinge_section
    @# Defaults: print_open_angle = 5, clearance = 0.35.
    @just _gap "arms apart when closed" "-D ang=0" binstl apart
    @just _gap "arms apart at the 5 deg print angle" "-D ang=5" binstl apart
    @just _gap "hinge gap at least 0.33 mm" "-D grow=0.33" svg apart
    @just _gap "hinge gap under 0.37 mm" "-D grow=0.37" svg touch

# Everything CI runs, bar the tests
check: fmt-check

# Format the .scad sources with topiary (.topiary/languages.ncl)
fmt:
    git ls-files -z '*.scad' | xargs -0 -r topiary format

# Check the .scad sources are formatted, without changing them
fmt-check:
    git ls-files -z '*.scad' | xargs -0 -r -n1 topiary format --check

# Render the print file into out/
stl:
    @mkdir -p out
    openscad -o out/laboratory-tongs.stl laboratory-tongs.scad

# Render the README picture into assets/
images:
    @mkdir -p assets
    @openscad --render --camera=0,0,0,40,0,20,0 --viewall --autocenter --imgsize=900,450 -o assets/laboratory-tongs.png laboratory-tongs.scad 2>/dev/null && echo "assets/laboratory-tongs.png"

[private]
_render part:
    @# A failed assert leaves OpenSCAD's exit status at 0, so its stderr is read too.
    @stl=$(mktemp --suffix .stl); err=$(openscad --hardwarnings -D 'part="{{part}}"' --export-format binstl -o "$stl" laboratory-tongs.scad 2>&1); rc=$?; rm -f "$stl"; if [ $rc -ne 0 ] || echo "$err" | grep -E '^(ERROR|WARNING)'; then echo "FAIL render {{part}}"; exit 1; fi; echo "ok   render {{part}}"

[private]
_gap name defines format expect:
    @# An empty intersection is "apart"; OpenSCAD exits 1 and says the object is empty.
    @out=$(mktemp); err=$(openscad --hardwarnings {{defines}} --export-format {{format}} -o "$out" tests/clearance.scad 2>&1); rm -f "$out"; if echo "$err" | grep -E '^(ERROR|WARNING)'; then echo "FAIL {{name}}"; exit 1; fi; if echo "$err" | grep -q 'top level object is empty'; then got=apart; else got=touch; fi; if [ "$got" = "{{expect}}" ]; then echo "ok   {{name}}"; else echo "FAIL {{name}}: arms {{expect}} expected, got $got"; exit 1; fi
