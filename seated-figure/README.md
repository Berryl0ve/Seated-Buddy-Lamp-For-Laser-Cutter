# Seated figure lamp: Glowforge files

An original "sliceform" figure about 11" tall, sitting on the table with its knees up and its
hands resting beside it. Its 6" round head is the lampshade, with an LED bulb inside.
**Open `preview_3d.html`** to turn the model around. Hover over a piece to see its label.

Every body part is built the same way: a flat side-view **spine** with oval **slices** slotted
across it. All slots are half-depth, so two pieces lock together like a cardboard box divider.

## Shopping list
- **Lamp cord kit with an E26 socket that has a threaded "shade ring"** (often sold as a
  "pendant light cord kit", about $10–15; get one with an inline switch).
  The head plate hole is **1.65"** across. Before cutting, check that the socket's threaded
  part fits through a 1.65" hole and that the body under the ring is no more than about 1.5"
  wide and 2.2" long.
- **An LED bulb only**: a filament "Edison" G25 globe or A19, 4–6 W, no more than 3.2" across.
  Never use an incandescent or halogen bulb, because they get hot enough to scorch wood.
- Wood glue (a dot on each joint once you're happy with the fit), fine sandpaper.

## Material
All four sheets fit inside **11" × 11"**, so you need **four 12"×12"
squares** of 1/8" plywood. A 30"×30" sheet gives four squares, plus 6"-wide strips for the fit
test, spares and the mini buddy.

## Step 1: fit test (cut this first)
Cut `cut_files/0_CUT_FIRST_fit_test.svg` from a strip of the *same* sheet. Push the loose
tab into each slot (the slots are marked with 1–4 dots). Use the folder for the **snuggest
slot the tab still goes into by hand**: `fit1` is the tightest and `fit4` the loosest.

## Step 2: cut the 4 sheets
From your `fitN` folder, cut `sheet1` to `sheet4`. In the Glowforge app:
- **Red lines → Cut**
- **Blue lines → Score**. These are the part labels, so keep them: you'll need them.

Use your usual setting for 1/8" plywood. Check that each piece fell free before
you move the sheet.

## What the labels mean
| Label | Part |
|---|---|
| `T` | torso spine (the side-view torso with two neck posts) |
| `T1`…`T10` | torso slices, bottom to top. **T10** is the wide shoulder piece (buddy: `T1`…`T7`, **T7** is the shoulders) |
| `LL`, `RL` | leg spines (the two are identical) |
| `LL1`…, `RL1`… | leg slices, numbered from the **foot** upward |
| `LA`, `RA` | arm spines (identical) |
| `LA1`…, `RA1`… | arm slices, numbered from the **hand** upward |
| `H` ×8 | head ribs |
| `HP` | head plate (the bulb socket mounts here) |
| `HR` | head top ring |

## Step 3: assemble
Dry-fit everything first and glue at the end. Each slice's slot meets the matching slot in its
spine. Push them together until the edges are flush.

1. **Hips and torso.** Stand the torso spine `T` up, with a leg spine (`LL`, `RL`) on each
   side about 1.1" away. The legs point forward and the feet rest on the table. Slide on `T1`
   (bottom) through `T9` in order. The lower slices have **three** slots: they lock the torso
   and both legs together.
2. **Shoulders and arms.** Hold the arm spines `LA` and `RA` at the sides and slide on `T10`
   (the wide one). It locks the torso and both arms together.
3. **Arm and leg slices.** Add `LA1`, `RA1`, `LL1`, `RL1` and so on onto their spines, smallest
   numbers at the hands and feet. The knees are left bare on purpose.
4. **Head.** Push the socket up through the hole in `HP` from below and screw the shade ring
   on from above. Slide the 8 `H` ribs onto `HP` and `HR`, with the curved edge facing out and
   the slots in the straight end facing the center. Do two opposite ribs first, then the rest.
5. **Neck.** Lower the head so the two slots in `HP` lock onto the two neck posts at the top of
   `T`. The socket hangs down into the channel inside the chest. Lead the cord down that
   channel and out the back between two torso slices.
6. Screw in the LED bulb through the top ring.

Once you're happy with the fit, take each joint apart in turn and add a small dot of glue.

## Safety
LED bulbs only, never incandescent or halogen. Don't leave the lamp on unattended until you've seen how warm the head gets.
If you're unsure about any part of the wiring, use a plug-in cord kit (it comes prewired) and
don't cut or splice the cord.

## Spare parts
`cut_files/fitN/spares_5.25x5.25.svg` has one extra of every **arm slice** (`LA1`–`LA11`)
and the seven smaller **leg slices**. Left and right pieces are identical, so a spare
`LA3` also replaces a broken `RA3`. It needs a 5.25" × 5.25" area (a 6" × 6" offcut works).

## Mini buddy (60% size, no light)
A small, unlit copy of the figure, about 6.5" tall, to sit next to the lamp. Open
`mini/preview_3d.html` to see it.
- Files: `mini/cut_files/fitN/sheet1`–`sheet3`, each **5.25"×11"**, so each fits a
  6"×12" strip of plywood. Use the **same fit folder** as the lamp.
- It has fewer slices than the lamp (7 torso slices, wider spacing) so the small pieces stay
  strong. The tiniest arm slices are labelled with just a number.
- The labels match the lamp's labels, so **keep the buddy's pieces in a separate pile**.
- **Buddy spares are on its sheet 3**, in the space that was empty: one extra of every leg
  slice and **two** extra of every arm slice. You'll have leftover pieces; that's expected.
- A battery LED tea light can sit on its head plate if you want it to glow.

**Buddy assembly.** It goes together in the same order as the lamp (Step 3), with these
differences:

| | Lamp | Buddy |
|---|---|---|
| Torso slices | `T1`–`T10`, **T10** = shoulders | `T1`–`T7`, **T7** = shoulders |
| Arm slices | `LA1`–`LA11` / `RA1`–`RA11` | 7 per arm, labelled only **1**–**7** (left and right are the same, so either arm) |
| Leg slices | `LL1`–`LL11` / `RL1`–`RL11` | `LL1`–`LL8` / `RL1`–`RL8`; slice 2 is labelled only **2** |
| Head | socket goes through `HP` | no socket: skip the wiring |

1. Stand `T` up with `LL` and `RL` beside it. Slide on `T1`–`T6`.
2. Hold `LA` and `RA` at the sides and slide on `T7` to lock the shoulders.
3. Add the arm slices 1–7 from the hand upward and the leg slices from the foot upward.
4. Build the head (8 `H` ribs on `HP` and `HR`) and press `HP` onto the two neck posts.

The pieces are small, so push them on with a flat fingertip, not by the edges. Tweezers
help with the arm slices.

**Tip:** the leftover strips from cutting the lamp's 12"×12" squares are often just the right
size: three 6"×12" pieces for the buddy plus a 6"×6" piece for the lamp spares.

## Changing the design
`make_figure.pl` builds all of these files. Change the numbers in its "design parameters"
section (head size, socket hole, arm or leg spacing, slot widths) and run `perl make_figure.pl` (or `perl make_figure.pl mini` for the buddy)
in this folder from Git Bash. It works out every slot again, checks that no pieces collide,
and lays the parts out on the sheets again.
