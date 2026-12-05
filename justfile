default:
    @just --list

# Render every part, then check the arms never touch and the hinge gap holds
test:
    @just _render print
    @just _render pin_arm
    @just _render socket_arm
    @just _render hinge_section
    @# Defaults: print_open_angle = 5, clearance = 0.35.
    @just _gap "arms apart when closed" arms_apart "-D ang=0" binstl apart
    @just _gap "arms apart at the 5 deg print angle" arms_apart "-D ang=5" binstl apart
    @just _gap "hinge gap at least 0.33 mm" hinge_gap "-D grow=0.33" binstl apart
    @just _gap "hinge gap under 0.37 mm" hinge_gap "-D grow=0.37" binstl touch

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
_gap name test defines format expect:
    @# An empty intersection is "apart": OpenSCAD exits 1 and says the object is empty.
    @# Only an export that succeeds and writes a file is "touch"; anything else could not run.
    @out=$(mktemp); err=$(openscad --hardwarnings {{defines}} --export-format {{format}} -o "$out" tests/{{test}}.scad 2>&1); rc=$?; if echo "$err" | grep -q 'top level object is empty'; then got=apart; elif [ $rc -eq 0 ] && [ -s "$out" ] && ! echo "$err" | grep -qE '^(ERROR|WARNING)'; then got=touch; else got=error; fi; rm -f "$out"; if [ "$got" = "{{expect}}" ]; then echo "ok   {{name}}"; elif [ "$got" = error ]; then echo "FAIL {{name}}: could not run"; echo "$err" | tail -5; exit 1; else echo "FAIL {{name}}: arms {{expect}} expected, got $got"; exit 1; fi
