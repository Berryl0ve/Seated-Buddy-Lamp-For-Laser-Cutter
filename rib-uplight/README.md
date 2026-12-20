# Rib Uplight table lamp: Glowforge files

A 10"-tall vase-shaped lamp made of **8 vertical ribs** that slot into **3 horizontal rings**.
An LED puck light sits on the base disc and shines **up** through the open center. Light also
glows out sideways between the ribs. Maximum diameter is about 6.3".

![side view](preview_side_view.svg)

## What you need
- 1/8" plywood: three 12" × 12" squares (a 30" × 30" sheet gives four, plus strips for test cuts).
- **An LED puck light**, battery or USB, no more than 3" across and about 1" tall. Plenty are sold
  as "under-cabinet LED puck lights". **Use only LED, never an incandescent or halogen bulb:**
  they get hot enough to scorch the wood.
- Wood glue (optional, a dab per joint) and fine sandpaper.

## Step 1: cut the sheet down
Every file here fits in **11" × 11"**, so it works on any Glowforge model (Basic, Plus, Pro
or Aura) and most other lasers. If your plywood is bigger, cut it into **12" × 12" squares**
first: 1/8" plywood can be scored and snapped with a utility knife and a straightedge. Use a
leftover strip for the test coupon.

## Step 2: cut the fit test FIRST (about 2 minutes)
Plywood sold as "1/8 inch" is really anywhere from 0.10" to 0.13" thick, and the laser burns
away a little extra. Cut **`0_CUT_FIRST_fit_test.svg`** from a scrap of *the same sheet*.
Push the little rectangle into each slot. The dots under each slot (1–4) give its number.

- Pick the **snuggest slot that the tab still goes into by hand without forcing it**.
- That number is the folder you use: `fit1` (tightest) … `fit4` (loosest).

## Step 3: cut the lamp (from the folder you picked)
| File | Material | Contents |
|---|---|---|
| `1_ribs_x8.svg` | 12×12 square | 8 ribs |
| `2_base_disc_and_middle_ring.svg` | 12×12 square | solid base disc + middle ring |
| `3_top_ring.svg` | 12×12 square (or a 5.5" scrap) | top ring |

In the Glowforge app (app.glowforge.com): upload the SVG, set every red line to **Cut**, and
choose the plywood setting (Proofgrade "Medium Plywood" if it's Proofgrade, otherwise your
makerspace's recommended setting for 1/8" ply). Check that the cut went all the way through before
you take the tray out. Hold the material flat with hold-down pins if the sheet is warped.
**Stay with the machine while it cuts.**

## Step 4: assemble
1. Lightly sand off any scorch marks.
2. Lay out the three rings: the **solid base disc** (bottom), the **larger ring** with a hole
   (middle), the **smaller ring** (top).
3. Each rib has 3 slots on its **straight** edge, which faces the center. The curved edge faces out.
   The rib's short "foot" below the bottom slot is what the lamp stands on.
4. Hold the three rings level (stack them on cans or books at the right heights, or get a
   helper). Slide one rib in from the outside so all three of its slots engage the rings at
   once. Then do the rib on the **opposite** side, then the two at 90°, then the last four.
5. If a joint is loose, add a dab of wood glue. If it's too tight, sand the slot lightly.
6. Drop the LED puck in through the top onto the base disc. A USB cord can leave between two
   ribs just above the base disc.

## Changing the design
`make_lamp.awk` makes every file. Edit the numbers at the top of its `BEGIN` block (height,
rib profile, ring heights, number of ribs, slot widths) and run `awk -f make_lamp.awk` in this
folder (Git Bash).
