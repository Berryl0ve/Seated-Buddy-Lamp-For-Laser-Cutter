# Sliceform Buddy Lamp

A slot-together wooden figure that sits on a shelf or table edge with its knees up. Its round
head is a lampshade with an LED bulb inside. There is also a 60% **mini buddy** (unlit) to sit
beside it, plus **spare parts** for both.

Everything is cut from **1/8" (3 mm) plywood** on a laser cutter (designed on a Glowforge).
The pieces lock together with slots, so you need no screws, and glue is optional.

| | Main buddy lamp | Mini buddy |
|---|---|---|
| Height | about 11" | about 6.5" |
| Pieces | 69 | 52 |
| Light | E26 socket + LED bulb | none (optional LED tea light) |
| Plywood | four 12"×12" squares | three 6"×12" strips |
| Cut files | 4 sheets, 11"×11" each | 3 sheets, 5.25"×11" each |

---

## Contents

```
sliceform-buddy-lamp/
├── README.md                     ← these instructions
├── 0_CUT_FIRST_fit_test.svg      ← cut this before anything else
├── 1_main_buddy_lamp/            ← the full-size lamp
│   ├── preview_3d.html           ← 3D model: open in a web browser
│   └── fit1/ fit2/ fit3/ fit4/   ← sheet1–sheet4 in each (use ONE folder; see Step 1)
├── 2_mini_buddy/                 ← the 60% unlit buddy
│   ├── preview_3d.html
│   └── fit1/ … fit4/             ← sheet1–sheet3 in each
├── 3_spare_parts/
│   └── fit1/ … fit4/             ← main_lamp_spares + mini_buddy_spares in each
├── make_figure.pl                ← generator script (optional, for changing the design)
└── preview_template.html         ← used by the generator
```

**The 3D previews:** double-click `preview_3d.html` to open it in a web browser. Drag to turn
the model, scroll to zoom, and **hover over any piece to see its label**. Keep it open while
you assemble; it's the best map of where each piece goes.

---

## What you need

### Materials
- **1/8" (3 mm) plywood.** One 30"×30" sheet is enough for everything: four 12"×12" squares for
  the lamp, then the 6"-wide leftover strips for the fit test, the mini buddy and the spares.
  Birch plywood or Proofgrade "Medium Plywood" both work.
- **For the lamp's light:**
  - **A lamp cord kit with an E26 socket that has a threaded "shade ring."** These are often
    sold as "pendant light cord kits." Get a plug-in kit with an inline switch, so there's no
    wiring to do.
    - The socket's threaded part must fit through a **1.65"** hole.
    - The socket body below the ring must be no more than about **1.5"** wide and **2.2"** long,
      so it fits in the channel inside the chest.
  - **An LED bulb only**, 4–6 W, no more than 3.2" across. A G25 globe or a filament "Edison"
    bulb looks best.
- Optional for the mini buddy: a battery LED tea light.
- Wood glue or thin super glue (see "Gluing").

### Tools
- A laser cutter with at least an 11"×11" bed (every Glowforge model works)
- A utility knife and a straightedge (for cutting the plywood sheet into squares)
- Fine sandpaper (220 grit) or a sanding stick
- Tweezers (helpful for the mini buddy's tiny arm pieces)
- Calipers (optional, for measuring the plywood)
- Hammer (will be helpful when putting pieces togather)

---

## Laser settings

Every file uses **only two colors**:

| Line color | What it is | Set it to |
|---|---|---|
| **Red** | piece outlines and slots | **Cut** (all the way through) |
| **Blue** | the part labels (single lines, like "LL3" or "T10") | **Score**, a light surface mark |

**The labels must never be cut or deeply engraved.** On the small pieces they sit close to the
slots, and a deep mark weakens the wood.

In the Glowforge app:
1. Upload the SVG. The app lists one step per color.
2. Set the **blue** step to **Score**. If the app set it to Cut or Engrave, change it.
   - Proofgrade plywood: use the default Score setting.
   - Other plywood: use a light setting, low power and fast. You want a thin brown line, not a
     groove.
3. Set the **red** step to **Cut** with the plywood setting (Proofgrade "Medium Plywood," or
   your usual 1/8" plywood setting).
4. **Put Score first in the step order** (drag it to the top). Scoring after the cut can shift
   the small, loose pieces.

**Check the score depth on the fit test first.** It has two sample labels ("LL3" and "T10")
scored with the same blue lines. If they're hard to read, raise the power a little. If they
look like grooves or the wood went dark around them, lower it.

Every sheet fits inside an 11"×11" area. If your plywood is warped, hold it flat with
hold-down pins. **Stay with the laser while it runs.**

---

## Step 1: cut the fit test (always first)

Plywood sold as "1/8 inch" really varies from about 0.10" to 0.13" thick, and each laser burns
away a slightly different amount. So every design comes in four slot widths, in folders
`fit1`–`fit4`. The fit test tells you which one matches your wood and your laser.

1. Cut **`0_CUT_FIRST_fit_test.svg`** from a scrap of **the same plywood** you'll use. It's a
   5.4"×2.7" piece and takes about two minutes.
2. You get a strip with **four slots**, marked with 1, 2, 3 and 4 dots, plus a small loose
   rectangle.
3. Push the rectangle into each slot.
4. Pick the **snuggest slot the rectangle still slides into by hand without forcing it**.
   Between two? Choose the tighter one: a tight slot can be sanded, a loose one can't.

| Slot | Use folder | Fit | Typical plywood thickness |
|---|---|---|---|
| 1 dot | `fit1` | tightest | about 0.105" |
| 2 dots | `fit2` | | about 0.113" |
| 3 dots | `fit3` | | about 0.120" |
| 4 dots | `fit4` | loosest | 0.128" or more |

**From now on, use that same fit folder in all three folders** (`1_main_buddy_lamp`,
`2_mini_buddy` and `3_spare_parts`), as long as you're using plywood from the same sheet. If you
switch to a different sheet of plywood, cut a new fit test.

---

## Step 2: prepare the plywood

Score and snap a 30"×30" sheet with a utility knife and a straightedge (several light passes,
then bend it over a table edge), or saw it. Cut:

| Piece | Size | For |
|---|---|---|
| 4 | 12"×12" | main lamp sheets 1–4 |
| 3 | 6"×12" | mini buddy sheets 1–3 |
| 2 | 6"×6" | main lamp spares, mini buddy spares |
| leftover | | fit test, re-cuts |

---

## Step 3: cut the main buddy lamp

From `1_main_buddy_lamp/fitN/`, where N is your fit number, cut all four sheets:

| File | Contains |
|---|---|
| `sheet1_11x11.svg` | the 8 head ribs (`H`), left leg spine `LL`, torso slice `T9`, both arm spines `LA` and `RA`, slices `LL1` and `LA6` |
| `sheet2_11x11.svg` | right leg spine `RL`, head plate `HP`, head top ring `HR`, `T8`, and leg and arm slices |
| `sheet3_11x11.svg` | torso spine `T`, shoulder piece `T10`, torso slices `T1`–`T4` and `T7`, leg slices, and arm slice `LA4` |
| `sheet4_11x11.svg` | torso slices `T5` and `T6`, and most of the small arm and leg slices |

After each sheet, **check that every piece fell free** before moving the material. If one
didn't, run the cut again without moving the sheet.

Put the pieces from each sheet in a container or bag so the small ones don't get lost.

---

## Reading the labels

Each piece has a short scored label. It's the same scheme on both figures.

| Label | Part | How many |
|---|---|---|
| `T` | **torso spine**: the side-view torso, with two neck posts sticking up | 1 |
| `T1`, `T2`, … | **torso slices**, numbered from the bottom up. The **last one is the wide shoulder piece** | lamp 10, mini 7 |
| `LL`, `RL` | **leg spines**, the side view of each leg (left and right are identical) | 2 |
| `LL1`…, `RL1`… | **leg slices**, numbered from the **foot** upward | lamp 11 per leg, mini 8 per leg |
| `LA`, `RA` | **arm spines** (identical) | 2 |
| `LA1`…, `RA1`… | **arm slices**, numbered from the **hand** upward | lamp 11 per arm, mini 7 per arm |
| `H` | **head ribs**, the curved bands of the head | 8 |
| `HP` | **head plate**, the bottom of the head (the socket goes through it) | 1 |
| `HR` | **head ring**, the top of the head | 1 |

**Left and right pieces are the same shape.** An `LA3` fits where an `RA3` goes, and an `LL5`
fits where an `RL5` goes. Only the numbers matter.

On the **mini buddy**, some pieces were too small for the full label:
- the arm slices are labeled with just a number, **1–7**
- leg slice 2 is labeled just **2**

---

## Step 4: assemble the main buddy lamp

**Dry-fit everything first. Glue only at the end** (see "Gluing").

How the slots work: every slot goes halfway into each piece. A slice's slot slides onto the
matching slot in its spine until the edges are flush, like a cardboard box divider. Push near
the joint with a flat fingertip. Don't pry by the edges.

### 4.1 Hips and torso
1. Stand the **torso spine `T`** upright on the table, with its two neck posts at the top. Use
   the 3D preview to check which edge faces front.
2. Place a **leg spine** (`LL`, `RL`) on each side of it, about 1.1" away, parallel to `T`.
   The legs point forward, and the feet rest on the table.
3. Slide **`T1`** on from below at the hips. Its three slots lock `T` and both legs together.
   Then add **`T2`**, **`T3`** and so on, working up the torso. The lower slices have three
   slots (torso and both legs); the upper ones have one (torso only).
4. Continue through **`T9`**. The upper slices have a round hole in the middle: that's the
   channel for the socket and cord.

### 4.2 Shoulders and arms
5. Hold the **arm spines** `LA` and `RA` at the figure's sides, hanging down, with the hands
   at the bottom.
6. Slide the **wide shoulder piece `T10`** on top. It locks the torso and **both arms** at once.
   This is the trickiest step; a helper's extra hands make it easier.

### 4.3 Arm and leg slices
7. Add the **arm slices** onto each arm spine: `LA1` at the hand, up to `LA11` at the shoulder.
   Do the same on the other arm with `RA1`–`RA11`.
8. Add the **leg slices**: `LL1` at the foot, up to `LL11` near the hip. Same for `RL1`–`RL11`.
   The **knees have no slices on purpose**: slices there would collide where the leg bends.

### 4.4 The head
9. **Mount the socket:** push the socket's threaded end **up** through the 1.65" hole in
   **`HP`** from underneath. Screw the shade ring on from above to clamp it.
10. **Add the ribs:** slide the 8 **`H` ribs** onto `HP` and **`HR`**, with the curved edge facing
    out and the slots in the rib ends facing the center. Put on two opposite ribs first, then
    two more at right angles, then the last four. `HR` goes on top.

### 4.5 Neck, cord and bulb
11. Lower the head onto the body so the two slots in `HP` drop onto the **two neck posts** at the
    top of `T`. The socket hangs down into the channel inside the chest.
12. Lead the **cord** down the channel and out the **back**, between two torso slices low on the
    figure.
13. Screw the **LED bulb** in through the top ring (`HR`).

**Don't glue the head to the neck.** That way you can lift it off later to get at the socket
or cord.

---

## Step 5: the mini buddy

### Cut
From `2_mini_buddy/fitN/` (same N), cut each sheet from a **6"×12" strip**:

| File | Contains |
|---|---|
| `sheet1_5.25x11.svg` | 8 head ribs (`H`), leg spine `LL`, torso spine `T`, leg slices, one arm slice |
| `sheet2_5.25x11.svg` | leg spine `RL`, `HP`, `HR`, `T2`, `T6`, `T7` (shoulders), leg slices |
| `sheet3_5.25x11.svg` | `T1`, `T3`–`T5`, arm spines `LA` and `RA`, most of the tiny arm slices, a few leg slices |

Sheet 3 only fills the top half of its strip. You can place the mini buddy spares file
(Step 6) in the empty bottom half in the Glowforge app and cut both together.

**Keep the mini pieces separate from the main lamp's.** They use the same labels.

### Differences from the main lamp

| | Main lamp | Mini buddy |
|---|---|---|
| Torso slices | `T1`–`T10`; **T10** = shoulders | `T1`–`T7`; **T7** = shoulders |
| Arm slices | `LA1`–`LA11`, `RA1`–`RA11` | 7 per arm, labeled **1–7** only (either arm) |
| Leg slices | `LL1`–`LL11`, `RL1`–`RL11` | `LL1`–`LL8`, `RL1`–`RL8` (slice 2 is labeled **2**) |
| Head | socket through `HP` | nothing: `HP` has a plain hole |

### Assemble
1. Stand **`T`** up with **`LL`** and **`RL`** beside it. Slide on **`T1`–`T6`** from the bottom up.
2. Hold **`LA`** and **`RA`** at the sides and slide on **`T7`** to lock the shoulders.
3. Add the **arm slices 1–7** to each arm, starting at the hand. Tweezers help.
4. Add the **leg slices** to each leg, starting at the foot (`LL1`).
5. Build the head (8 `H` ribs on `HP` and `HR`) and press `HP` onto the neck posts.
6. Optional: set a battery LED tea light on `HP` inside the head.

---

## Step 6: spare parts (`3_spare_parts/fitN/`)

The small slices snap or get lost most easily, especially under the laser's honeycomb tray.
Cut the spares with the same fit folder, each on a **6"×6"** piece:

| File | Contains |
|---|---|
| `main_lamp_spares_5.25x5.25.svg` | one extra of **every arm slice** (1–11) and the **7 smaller leg slices** (LL2–LL8) for the main lamp |
| `mini_buddy_spares_5.25x5.25.svg` | one extra of **every mini leg slice** (1–8) and **two** extra of **every mini arm slice** (1–7) |

Because left and right pieces are identical, a spare `LA3` replaces a broken `LA3` **or** `RA3`.
You'll have leftover spares; that's expected. Keep the two spare sets apart: same labels,
different sizes.

---

## Gluing

Glue **after** everything is assembled and you're happy with the fit, never as you go.
Super glue sets in seconds, and an early piece glued slightly off can stop later pieces
(like the shoulder piece) from fitting.

- **Wood glue** (easiest): after the dry fit, put a tiny dab on each joint. It sets in about 30
  minutes, and you can wipe off the excess with a damp cloth.
- **Thin super glue:** with everything assembled, touch one small drop where two pieces cross.
  It wicks into the joint by itself. Use only a little, because it can leave white haze on wood.
  Work in a ventilated room and keep your fingers away from wet joints.
- Most important: the hips (`T1`–`T3`), the shoulder piece, and any joint that wobbles.
  Tight joints barely need glue.
- **Leave the head unglued** on the lamp so you can get at the socket.

---

## Troubleshooting

| Problem | Fix |
|---|---|
| Slots are too tight everywhere | Use the next fit folder up (for example `fit3` instead of `fit2`), or sand the tight slots lightly. |
| Slots are loose and pieces fall off | Use a tighter fit folder, or add a drop of glue to the loose joints. |
| A piece didn't cut all the way through | Don't move the material; run the cut again. Next time use a little more power or a slower speed. |
| Labels are too deep or burned | Lower the Score power. Labels should be light marks only. |
| Labels are too faint to read | Raise the Score power slightly, and test on the fit test first. |
| A small slice broke or got lost | Cut it from `3_spare_parts`. Left and right are the same piece. |
| Can't tell where a piece goes | Hover over pieces in `preview_3d.html` to see their labels in place. |
| The shoulder piece won't go on | Check that the arm spines hang straight down and every torso slice is pushed fully home. |
| The socket doesn't fit the head plate | See "Changing the design": set the hole size to match your socket. |
| The figure wobbles | Check that the feet (bottoms of the leg spines) and the seat (`T1`) are pushed fully down. |

---

## Safety

- **Use LED bulbs only.** Incandescent and halogen bulbs get hot enough to scorch or ignite wood.
- Use a ready-made **plug-in cord kit** and don't cut or splice the cord. If you're not sure
  about anything electrical, ask someone experienced.
- Don't leave the lamp on unattended until you know how warm the head gets.
- Keep the mini buddy's tiny pieces away from small children.
- Stay with the laser cutter while it runs.

---

## Changing the design (optional)

`make_figure.pl` generates every file in this folder. It works out each slot, checks that no
pieces collide, adds the labels and lays out the sheets. To change anything, such as the head
size, the **socket hole** (`$SOCK`), the slice spacing or the slot widths (`@FITS`), edit the
"design parameters" near the top of the script and run, in this folder:

```sh
perl make_figure.pl        # main buddy lamp + its spares + fit test
perl make_figure.pl mini   # mini buddy + its spares
```

Perl comes with Git for Windows (in Git Bash), macOS and Linux. The script needs no extra modules.
