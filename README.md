# Kiln

A small 3D modeller, as Blender is, written in Cabby: only what's needed to
begin with, and more as it's needed. It reads and writes `.glb` files (the
3D quest's models are `.glb`), and it's scripted in Cabby, as Blender is
in Python.

Kiln needs [Cabby](https://github.com/cabby-lang/cabby) 1.70.0 or newer,
built with its world library (SDL 3). Then, in this folder:

```text
cabby kiln.cby [model.glb]      (the editor, interpreted)
make                            (kiln, compiled: one program)
make install                    (for you: ~/.local/bin/kiln, its launcher and icon)
make test                       (its tests, interpreted and compiled)
```

`make install` needs no sudo. It puts `kiln` in `~/.local/bin`, and
`kiln.desktop` and the icon in `~/.local/share`, so a launcher that reads
`.desktop` files (wofi, fuzzel, j4-dmenu-desktop, a desktop's menu) shows
Kiln with its icon, and opens a `.glb` with it. Plain `dmenu_run` (or
Sway's `wmenu`) runs programs by name from your PATH: there, `kiln` is
found when `~/.local/bin` is in your PATH. `make CABBY=path/to/cabby`
compiles with a cabby that isn't installed, and `make install
PREFIX=/usr/local` (with sudo) installs it for everyone. Started with no
model, Kiln starts a new one, and the first time it's saved, Kiln's
file box asks where (so nothing's saved over by mistake).

What's here:

| File | What it is |
|---|---|
| `kiln.cby` | starts the editor, on the model named (or a new one) |
| `editor.hby` | the editor: the window, the view, the toolbars, choosing, the keys; bones, posing and the animation |
| `tools.hby` | what's on the toolbars: each tool's label, key and hint |
| `photos.hby` | reference photos: where each view's goes, and the `.kiln` file they're kept in |
| `icons/tools/*.svg`, `icons.hby` | the toolbars' icons; `icons/make-icons.sh` makes `icons.hby` from them (PNGs in base64, so `kiln` carries them in itself): run it after changing one |
| `model.hby`, `model.cby` | the model: parts made of corners and faces, what's done to them, and `.glb` files read and written |
| `examples/` | scripts: `figure.cby` makes a small figure, rigged, that waves |
| `Makefile`, `kiln.desktop`, `icons/kiln.svg` | Kiln compiled and installed, with its launcher and icon |
| `tests/` | its tests, and `run.sh`, which runs them (interpreted, or `tests/run.sh cabby compile`) |

## The editor

Across the top are the modes (Object, Edit, Bones, Pose), and Undo, Save
and Script; down the left, the tools for the mode; down the right, the
views. Rest the mouse on a button and a hint says what it is, its key, and
what it does. A click on a button does what its key does.

The view: the **middle mouse button** (or **Alt** and the left) drags it
round what it looks at, and with **Shift** across (panning); the **wheel**
(or `=` and `-`) brings it nearer or further; the arrow keys turn it too,
and with **Shift** pan it. Or drag (the left button) on the **Pan**,
**Turn** and **Zoom** buttons at the top of the views, as Blender's are:
handy on a touchpad. The grid is a metre a square, the red line x, the
blue z.

| View | Key (as Blender's) |
|---|---|
| Back to the view it began with, all of the scene in it | **Home** |
| What's chosen (the part, the corners, the bone) in the middle, near | **Keypad .** |
| Orthographic (no perspective, as a plan), or perspective again | **Keypad 5** |
| From the top, or the bottom | **Keypad 7**, **Ctrl Keypad 7** |
| From the north (-z: the way models face, so their front), or the south | **Keypad 1**, **Ctrl Keypad 1** |
| From the east (+x), or the west | **Keypad 3**, **Ctrl Keypad 3** |

A view is named for the side it's seen from, not the way it looks: North
stands in the north, looking south, at the model's north side (its
front). So in the North view, east is on the left; in the West view
(looking east), north is on the left; in the East view (looking west),
north is on the right. From the top, north is up and east is to the
right, as on a map.

In **object mode**, a click chooses a part (its edges orange), and
**Shift**-click more parts (or takes one away); **A** chooses them all,
or none. What's done to the part chosen (moving, turning, scaling,
copying, deleting, its color) is done to all the parts chosen. **Tab**
edits the part chosen last, and back. In **edit mode**, **1**, **2** and
**3** choose corners, edges or faces; a click chooses the nearest to the
mouse, and **Shift**-click adds more (or takes one away); **A** chooses
all, or none.

A **drag** with the left button, begun on nothing, draws a box: what's
in it is chosen (parts, by their middles; or corners, edges or faces),
and with **Shift**, as well as what was.

**Tools.** The **Move**, **Turn** and **Scale** buttons (and, in bones
mode, **Move tail**, and in pose mode, **Turn**) choose a tool, lit
blue, rather than doing it at once: a drag in the view, begun on what's
chosen, uses it on that (begun on something not chosen, it's chosen
first), and letting go is done. Begun on nothing, a drag still draws a
box. A click on the button again puts the tool down. The keys (**G**,
**R**, **S**) still do it at once, following the mouse.

| Key | Does |
|---|---|
| **G**, **R**, **S** | Moves, turns or scales what's chosen, following the mouse; then **X**, **Y** or **Z** keeps it to that axis. A click or **Enter** is done; **Escape** (or the right button) puts it back. Turning goes round the axis most nearly towards you, unless one's said. Hold **Ctrl** to snap (below). |
| **E** | Extrudes the faces chosen, then pulls them out, along the way they face. |
| **F** | A face of the corners chosen, in the order they were chosen. |
| **M** | Merges the corners chosen into one, at their middle. |
| **W** | Subdivides: a corner in the middle of each edge between corners chosen, in every face along it. The new corners are chosen, to move. |
| **X**, **Delete** | Deletes what's chosen: a part, corners (and their faces), or faces. |
| **Shift-A**, then **1** to **6** | Adds a cube, plane, grid, cylinder, cone or sphere where the view looks: a new part, or (editing) more of this one. |
| **Shift-D** | A copy of the part, a metre along. |
| **C** | The part's next color. |
| **F5** | Runs the model's script on it (below). |
| **Ctrl-S**, **Ctrl-Shift-S**, **Ctrl-Z** | Saves the `.glb` (the first time, if Kiln wasn't given a name, its file box asks where); saves it somewhere else (Save as); undoes the last change. |
| **Ctrl-O** | Opens another model (a `.glb`, and its photos from its `.kiln`) in place of this one, from the file box. With changes not saved, it asks first. |

### Snapping, and sizes

Hold **Ctrl** while something follows the mouse, and it snaps. A move (or
an extrusion, or a bone's tail) puts the corner of what's moving that was
nearest the mouse onto a place: another part's corners, its edges' and
faces' middles, the bones' ends, or where the grid's lines cross. The
places near the mouse are shown as dots, the one it will snap to orange;
with none near, it snaps to the grid's lines (each way it moves). Turning
snaps to 5 degrees, scaling to tenths.

The words along the bottom say how big things are, in metres: the part
chosen (its box: across, up, deep), the corners chosen, a bone's length;
and while something follows the mouse, how far it's gone; and how big the
grid's squares are. The grid is a metre a square, and finer as the view
comes nearer (10 cm, 1 cm, 1 mm), coarser further away. The grid's lines,
the edges and corners drawn over a part, and the bones are the same size
on the screen however near the view is.

### The file box

Saving for the first time, Save as, Open, and choosing a photo open
Kiln's own file box, in its window (not a window of its own, which a
tiling window manager, as Sway is, would tile). It shows the folder (**Up** goes to the
one above), its folders and the files of the kind wanted; a click on a
folder goes into it, on a file chooses it. Type a name (one with a `/`
goes from the folder shown); **Enter** saves, or opens; **Escape**
cancels. Saving over a model that's there asks first, and so does opening
another with changes to this one not saved.

The name is edited as text is anywhere: the arrows, **Home** and **End**
move the cursor; with **Shift**, they choose some of it, as a drag,
**Shift**-click and **Ctrl-A** (all of it) do (typing replaces what's
chosen); **Backspace** and **Delete**, held, go on deleting. Saving, the
name starts chosen, so typing replaces it.

### Reference photos

**Photos mode** (its button at the top) shows a photo behind the model,
from each of the six views, seen only from that view, orthographic: to
model from. Going into it turns orthographic on (and the view to the
north, if it wasn't from one of the six).

| Key | Does |
|---|---|
| **Shift-A** | A picture, as the photo from this view (instead of the one there was), from the file box. |
| **G**, **S** | Moves it, or scales it (the mouse to the right, bigger), following the mouse; **Ctrl**: to tenths of a metre. |
| **C** | Fades it: 75%, 50%, 25%, then as it was. |
| **X** | Takes it away. |
| **Alt-Z** (any mode) | The parts see-through, to see the photo behind them; again, solid. |

The photos aren't in the `.glb`, which stays a model any program can read.
They're kept in the model's `.kiln` file, beside it (`house.kiln` for
`house.glb`): each picture's path (from there, if it's in the same folder,
so the folder can be moved, photos and all), where it is and how big; and
whether the parts are see-through. It's written when the model's saved,
and read when it's opened.

### Bones, skinning and posing (rigging)

| Key | Does |
|---|---|
| **B** (object mode) | Bones mode: the armature, at rest. A click chooses a bone (the one whose middle is nearest); **Shift-A** adds one where the view looks, a metre up; **E** extrudes a new bone from the chosen one's tail, and it follows the mouse; **G** moves the chosen bone's tail; **X** deletes it (those after it hang from what it hung from). **Tab** or **Escape**: back to objects. |
| **Ctrl-P** (object mode) | Skins the part chosen to the bones: each corner moved by the two nearest, the nearer more (automatic weights). A part edited since is at rest until it's skinned again. |
| **P** (object mode) | Pose mode: a click chooses a bone; **R** turns it round its head, following the mouse (round the axis most nearly towards you, or **X**, **Y**, **Z**); **Alt-R** puts it back at rest. The skinned parts move with the bones. |

### Animation

In pose mode, the time is at the top, in frames (24 a second):

| Key | Does |
|---|---|
| **,** and **.** | A frame back, or on; **Shift-,** back to the start. The bones are posed as the animation has them there. |
| **I** | Keys every bone's turn at this time, in the animation shown (`action`, made by the first key). |
| **Space** | Plays the animation, round and round, or stops it. |
| **N** | The animations: a click chooses one, and a click again opens it. Type a new name and **New** makes it (every bone at rest); **Rename** renames the one open; **Delete** deletes the one clicked. |
| **Page Up**, **Page Down** | The animation before, or the next. |
| **L** | The pose library: poses kept by name, to put the bones in again. **Save** keeps the bones' turns now under the name typed (the bone chosen and those below it, or every bone, none chosen); a click on one, and again, applies it; **I** then keys it. |

Between keys, each bone turns from one key's turn to the next's, the
shorter way round. Each animation keeps its own keys, and the footer says
which is shown (`wave (2 of 3)`). Saved, the bones are the `.glb`'s skin,
and the animations its animations: a game plays one with `play "wave"`.
The pose library is kept in the model's `.kiln` file, beside it, as the
photos are: it can be used in any of the model's animations, at any
frame.

### F5: a model's own script

A model's script is beside it, its name with `.cby`: `house.cby` for
`house.glb`. F5 saves the model, runs the script in the model's folder
with the model's path (`Argv[1]`), as running it there with `cabby` would,
and reads the model again, with whatever the script did (to its bones and
animations too). If
the script fails, the model is as it was. (`cabby` is run by name; set
`CABBY` to where it is, if it isn't found.) `tests/grow.cby` is one.

## The model, for scripts

A script is a Cabby program that uses the model, as the editor does:

```cabby
use local kiln/model            // (from the folder kiln is in)

int main {
	scene S = load_glb "house.glb"
	part Roof = cone_part 4, 1.2, 0.8
	Roof.Name = S.free_name("roof")
	Roof.Color = "#a0522d"
	Roof.AtY = 1.4
	S.Parts.add Roof
	S.save_glb "house.glb"
}
```

Distances are in metres, y is up and -z is forward, as in the world
library. A `.glb` is turned round as it's written and read (its front is
+z, as Blender's is), so what's in front in Kiln is in front in a game, and
in Blender.

A `.glb` from another program (Blender, Mixamo, Sketchfab) is read with
each node's place, turn and size (and its parents'), so each part is
where it's drawn there; a skinned part's corners where its bones put them
at rest; its bones where its joints are (each one's tail at the bone
after it, or along its own y); and its animations' turns, and moves, as
Kiln's bones have them (turned from rest), so they play as they did
there. Each bone's moves (a walk's hips going up and down) are kept and
written again; Kiln keys only turns.

### A scene

| Member | What it does |
|---|---|
| `scene load_glb const str &Path` | A `.glb` file, read: each mesh a part, its color and place. Corners in the same place are made one again, and the triangles of a face Kiln wrote are joined back into it. |
| `list part Parts` | Its parts. |
| `void save_glb const str &Path` | Written as a `.glb` file: each part a mesh, flat (each face its own way), its color and place. |
| `void keep`, `bool undo` | Keeps how it is now, before a change; and goes back to how it was before the last change (false: nothing to undo). |
| `int part_named const str &Name`, `str free_name const str &Name` | The part called that (-1: none); and a name not taken yet ("cube", "cube.2" ...). |

### Shapes to begin with

Each is a part, its middle at 0, 0, 0, grey (`"#c8c8c8"`):

| Function | What it makes |
|---|---|
| `part cube_part double Size` | a box, Size each way |
| `part plane_part double Size` | flat, facing up |
| `part grid_part int Across, double Size` | flat, in Across by Across squares |
| `part cylinder_part int Sides, double Radius, double Height` | standing up |
| `part cone_part int Sides, double Radius, double Height` | its point up |
| `part sphere_part int Rings, int Sides, double Radius` | a ball, in bands |

### A part

| Member | What it is, or does |
|---|---|
| `str Name`, `str Color` | Its name, and its color (`"#rrggbb"`). |
| `list point3 Points` | Its corners, each `X`, `Y`, `Z`, from its own middle. |
| `list list int Faces` | Its faces: each one's corners, counterclockwise seen from the side it faces (3 or more). |
| `double AtX`, `AtY`, `AtZ` | Where it is in the scene. |
| `int add_point double X, double Y, double Z`, `int add_face const list int &Corners` | A corner, or a face of corners: its number. |
| `void move_points const list int &Chosen, double Dx, double Dy, double Dz`, `void move_all ...` | Moves some corners (or all of them). |
| `void scale_points const list int &Chosen, double Kx, double Ky, double Kz, const point3 &Middle` | Each that many times as far from Middle, each way. |
| `void turn_points const list int &Chosen, const str &Axis, double Degrees, const point3 &Middle` | Turned round `"x"`, `"y"` or `"z"` through Middle. |
| `list int extrude const list int &Chosen` | The faces chosen pulled away from the rest: their corners copied, the faces moved onto the copies, and sides joining them. The new corners, to move. |
| `void delete_points const list int &Chosen`, `void delete_faces const list int &Chosen` | Corners gone (and the faces that used them); or faces gone (and the corners only they used). |
| `void merge_points const list int &Chosen` | The corners made one, at their middle. |
| `list int subdivide const list int &Chosen` | Each edge between chosen corners split at its middle: a new corner, in every face along it. The new corners. |
| `point3 normal_of int F`, `point3 normal_of_faces const list int &Chosen`, `point3 middle_of const list int &Corners` | The way a face faces (or some faces, together); the middle of some corners. |
| `list int edges` | Each edge once, two corners each. |
| `void triangles_into list double &Points, list int &Triangles` | Its faces as triangles, for the world library's `add_mesh`. |
| `part copy` | A copy of its own. |

`light_of "#rrggbb"` and `color_of R, G, B` turn a color into the light a
`.glb` keeps for it (0 to 1 each), and back.

### Bones (rigging) and animations

A scene's `Bones` are its armature; a part's `Joints` and `Weights` say
which bones move each corner, and how much.

| Member | What it is, or does |
|---|---|
| `int S.add_bone const str &Name, int Parent, const point3 &Head, const point3 &Tail` | A bone from Head to Tail, at rest, in the scene, hanging from Parent (-1: none): its number. |
| `B.Name`, `B.Parent`, `B.Head`, `B.Tail`, `B.Turn`, `B.Move` | A bone's name, parent, ends at rest, and its pose: a `quat`, turned from rest round its head, and how far its head's moved from where its parent puts it. |
| `void S.skin int Part` | Automatic weights: each corner moved by the two nearest bones, the nearer more. |
| `bool P.skinned` | Whether a part has a weight for each corner. |
| `list point3 S.posed_points int Part` | Its corners, as the bones have them now. |
| `quat S.posed_turn int B`, `point3 S.posed_head int B`, `point3 S.posed_by int B, const point3 &P` | A bone's turn with its parents', its head, and a place moved with it, posed. |
| `void S.rest` | Every bone at rest again. |
| `int S.action_named const str &Name` | The animation called that (made, if it isn't there): its number. |
| `void A.set_key int Bone, double Time, const quat &Turn`, `quat A.turn_at int Bone, double Time, const quat &As`, `double A.length` | A key; a bone's turn at a time, between keys; and the last key's time. |
| `void S.pose_at int Action, double Time` | The bones posed as the animation has them then. |
| `list move_key A.Moves`, `point3 A.move_at int Bone, double Time, const point3 &As` | An animation's moves (from a file), and a bone's move at a time. |

Turns are quaternions: `quat_turn "z", 90` is 90 degrees round z (as
`turn_points` turns), `quat_times A, B` is B and then A, `quat_apply Q, P`
turns a place, `quat_between A, B, T` is T of the way from A to B, and
`quat_back Q` undoes Q.

## License

MIT, as Cabby is: see `LICENSE`. By Thomas Paul Whalan.
