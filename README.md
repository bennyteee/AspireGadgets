# Aspire Gadgets

Add-ons for Vectric Aspire that lay out cabinet doors, drawer fronts, drawer boxes and cabinets. Each gadget ships as an installable package, with its source folder here.

## Pick a gadget

| Gadget | Use it to | Aspire version | Download |
|---|---|---|---|
| [Door & Drawer Face Builder V2](#door--drawer-face-builder-v2) | Lay out inset doors and drawer fronts, machine shaker and beadboard pockets, and prepare Blum hinge drilling | 9.5 and 12 | [DoorDrawerFaceBuilderV2.vgadget](https://github.com/bennyteee/AspireGadgets/raw/refs/heads/main/DoorDrawerFaceBuilderV2.vgadget) |
| [Modified Box Creator V2](#modified-box-creator-v2) | Lay out a batch of drawer boxes and cut square-finger or dovetail joints | 9.5 and 12 | [ModifiedBoxCreatorV2.vgadget](https://github.com/bennyteee/AspireGadgets/raw/refs/heads/main/ModifiedBoxCreatorV2.vgadget) |
| [Cbuilder 4.0](#cbuilder-40) | Generate flat part layouts for one cabinet | 9.5 | [Cbuilder4.0.vgadget](https://github.com/bennyteee/AspireGadgets/raw/refs/heads/main/Cbuilder4.0.vgadget) |

Face Builder V2 and Box Creator V2 each have one installer for both Aspire versions.

## What's new

- **2026-12-27** — Unified Face Builder V2 for Aspire 9.5 and 12. Includes native and custom Shaker chamfers, Standard mode, test samples and remnant offsets.

- **2026-12-23** — New Cbuilder window with a scale drawing, a live parts list and error marks.
- **2026-12-23** — Cbuilder cuts: the dados now match the plywood thickness, the panels are longer to reach into them, and the shelves in face frame cabinets now reach the pins on the sides.
- **2026-12-23** — Cbuilder rows now run top to bottom, so layouts with unequal rows cut differently than before.
- **2026-12-23** — New Face Builder V2 window with a row list, a side panel for face and hinges, a scale drawing and error marks.
- **2026-12-23** — Rebuilt the Modified Box Creator V2 window around a row list and a side panel with a front-wall drawing.
- **2026-12-20** — Added Beadboard faces to Door & Drawer Face Builder V2: paired V-grooves and trim guides for applied moulding.
- **2026-12-20** — Added a separate Face Builder V2 download for Aspire 12, with tool selection that works the way Aspire 12 expects.
- **2026-12-18** — Added Door & Drawer Face Builder V2 with Blum hinge layouts, drilling jigs and printable assembly reports.
- **2026-12-18** — Added Modified Box Creator V2 with batch layout and joint fit test pairs.

## How the windows work

All three windows work the same way:

- Each window has tabs across the top. Face Builder has **Doors & drawers** and **Frame & tools**; Box Creator has **Drawer batch**, **Configure / Test** and **Bottom panels**; Cbuilder has **Cabinet** and **Rows & slides**.
- A table lists your rows. In Face Builder and Box Creator, click a row to edit it in the panel on the right, and that panel draws the selected face or box. In Cbuilder, the row type and height are edited in the table itself, and the right side always shows the whole cabinet and its parts.
- Fields with a problem are marked in red, and the status line along the bottom names the first one.
- A **? Help** button in the header opens short help topics for the window.

## Install

Use one method only for each gadget.

1. Download the `.vgadget` package from the table above.
2. In Aspire, choose **Gadgets → Install New Gadget** and select the package.
3. Open the gadget from the **Gadgets** menu; restart Aspire if it does not appear.

For a manual install, copy the gadget's source folder into `C:\Users\Public\Documents\Vectric Files\Gadgets\Aspire V9.5\` (for another version, use that version's gadgets folder) and restart Aspire.

Open **Door & Drawer Face Builder V2** in either version. If you also see the old **Door & Drawer Face Builder V2 - Aspire 12** entry, verify the combined version first, then close Aspire and move the old edition’s folder outside the Gadgets directory.

## Door & Drawer Face Builder V2

Lays out a batch of inset cabinet doors and drawer fronts on a sheet, machines shaker and beadboard pockets, and prepares Blum hinge drilling.

![Face Builder V2 with a batch of shaker, beadboard and slab faces](images/face-builder-v2.png)

### Features

- **Face styles** — Slab, Shaker and Beadboard rows in one batch. Beadboard cuts paired V-grooves and leaves trim guides so applied moulding fits inside the pocket.
- **Pulls and pairs** — Pull holes with a chosen diameter and spacing, centered or at a custom position. A row set to **Pair** enters one leaf size; the right leaf mirrors the pull.
- **Blum hinges and mounts** — 110° inset CLIP top hinges with screw-on, press-in or INSERTA fixings, and flush blocking, extended plate, direct frame or frameless mounting.
- **Hinge spacing** — Even spacing from the top and bottom, or your own cup centers measured from the door top.
- **Jigs** — Compact reversible or full-height drilling templates drawn on a separate sheet.
- **Assembly report** — Hardware totals, a shopping list, a reveal fit table and a dimensioned diagram per door, ready to print or save as HTML.

### Hinges

Choose the hinge settings per row in the side panel: side, mount, fixing, door thickness, reveal and spacing. The gadget checks the reveal against the Blum minimum table for your door thickness.

![Hinge settings in the side panel for a paired shaker door](images/face-builder-v2-hinges.png)

### Report

The hardware summary shows totals by part number, blocking thicknesses for each mounting location, and a comparison in millimetres between each door's reveal and the catalog reference. Measure the installed gap first, then use that comparison to decide how far to move each door to hit its target reveal.

![Assembly report with hinge diagram and measurement table](images/face-builder-v2-report.png)

### First run

1. Open a job with material. For hinge work, start on the front of an empty double-sided sheet and set the flip direction and actual stock thickness.
2. Enter finished sizes in job units, with reveals already deducted. The gadget never resizes a door.
3. Select a row and open **Hinges** in the side panel to choose side, mount, fixing and spacing.
4. On the **Frame & tools** tab, pick the three cutters for shaker and beadboard rows: two end mills and a V-bit.
5. Choose an output mode, then preview the toolpaths before cutting.

### What you still do

- Create the cutout, pull-hole and jig toolpaths yourself; the gadget draws those vectors.
- Inspect the back-side cup, pilot or dowel vectors on the opposite side of a double-sided job before assigning your own paths. Aspire handles the flip; do not mirror again.

[Read the guide](Door%20%26%20Drawer%20Face%20Builder%20V2/Guide.md) · [Source](Door%20%26%20Drawer%20Face%20Builder%20V2/)

## Modified Box Creator V2

Lays out a batch of drawer boxes and boxes on one sheet, cuts square-finger or dovetail joints, and engraves joint test pairs so you can dial in the fit.

![Box Creator V2 batch window with two drawer box rows](images/box-creator-v2-batch.png)

### Features

- **Row list and side panel** — One row per box size. The side panel draws the front wall with the number of fingers or dovetails the joint width gives, and warns when no joint fits the height or when dovetails sit too close together.
- **Clear errors** — Invalid fields are marked individually and named in the status bar.
- **Construction choices** — Square or dovetail joints, open top or flat or tabbed lid, joined or grooved bottom, and per-part checkboxes for the walls, bottom and lid.
- **Fit test pairs** — Configure / Test engraves 2–9 matching tab and socket pairs with signed clearance. Click the best-fitting pair to apply its clearance to the source row.
- **Bottom panels** — Lay out separate grooved-bottom panels on their own sheet, or include their outlines in the batch.
- **Dogbone and machining** — Dogbone relief on Auto or a custom offset; choose vectors only or let the gadget create toolpaths.
- **Remembered settings** — The batch, settings and cutter persist, stored separately for inch and metric jobs.

Joint fit splits the total clearance in half: for a 0.625 in joint with +0.008 in clearance, the tab is 0.621 in and the socket is 0.629 in.

![Joint test pairs with engraved clearance values](images/box-creator-v2-test.png)

### First run

1. Open an empty sheet with the thickness of your actual walls, set zero, and choose your production end mill.
2. Enter a row of outside dimensions, then set joint, joint width, gap, bottom and top in the side panel.
3. Choose **Configure / Test** and **Engrave + cut out**, preview every path, and machine the pairs on scrap.
4. Dry-fit each pair at 90 degrees, then reopen Configure / Test and click the best-fitting pair to apply its clearance to the row.

### What you still do

- Make the bottom groove and separate panel toolpaths yourself; the automatic paths do not include them.
- Use **Create toolpaths** for dovetail sockets — vectors alone cannot cut them.
- Profile outside the relieved part outlines once, and engrave on the lettering, when working from vectors only.

[Read the guide](Modified%20Box%20Creator%20V2/Guide.md) · [Source](Modified%20Box%20Creator%20V2/)

## Cbuilder 4.0

Generates flat vector layouts for one cabinet: sides, face frame, bottom, back, top or stretchers, shelves and drawer boxes. The dialog shows the name Cabinet Builder 3.3.

![Cabinet Builder window: the Cabinet tab, a scale drawing of the front view and side panel, and the parts list](images/cabinet-builder.png)

### Features

- **Two tabs** — **Cabinet** holds the outside sizes, construction, top and toe kick. **Rows & slides** holds the rows, the pattern and the hardware.
- **Construction and joints** — Frameless (European) or face frame construction, dado or butt side joints, and a flush or rabbet back.
- **Tops, backs and toe kick** — Open top, stretcher frame or full plywood top, back panel thickness, and an optional toe kick with its own height and depth.
- **Shelf and drawer layouts** — Presets for equal drawers, equal shelves, **2 equal, 1 large at the bottom** and similar arrangements, or **Custom rows** that set the type and height of each row. Rows take shelf pins, fixed dados or a KV rail.
- **Row order** — Rows run from the top of the cabinet down, so row 1 is at the top, and with custom rows the free space stays at the bottom. Only **Custom rows** enables the **Copy** and **Remove** buttons on each row; with a preset, the pattern fills the rows for you.
- **Blum slide sizing** — Undermount (Tandem) or side-mount slides size the drawer boxes.
- **Scale drawing** — The **This cabinet** panel draws the front view and the side panel, front edge at the left.
- **Parts list** — The **Parts** table lists every part with its quantity and size.
- **Output layers** — Draws the vectors on four CAD layers: **CB - Cutout**, **CB - Dados**, **CB - Holes** and **CB - Drawers**.

![Rows & slides tab with the pattern 2 equal, 1 large at the bottom: two drawers of equal height above one taller drawer](images/cabinet-builder-rows.png)

### First run

1. Open a job in inches.
2. On the **Cabinet** tab, enter the outside sizes and the measured plywood thickness, then choose the construction: frame, side joints, back, top and toe kick.
3. On **Rows & slides**, pick a pattern or **Custom rows**, and choose the drawer slides and shelf support.
4. Compare the scale drawing and the parts list with your plan, then click **Create parts**.
5. Create a toolpath for each layer yourself: cutout, dados, holes and drawer boxes.

### What you still do

- Create every toolpath yourself; the gadget outputs vectors only.
- Arrange the parts on your sheets yourself. All parts are drawn in one line next to each other, not nested.
- Cut the dados half the plywood thickness deep, and the back rabbet as deep as the back is thick. The gadget sets no depths.
- Work in inches; the gadget has no unit conversion.
- The gadget does not remember values and starts with its example cabinet every time, so re-enter your sizes.

[Source](Cbuilder%204.0/)

## Before you cut

- Preview every toolpath in Aspire before machining.
- Test on scrap with your actual hardware, material and finish; dry-fit joints at 90 degrees and do not force tight ones.
- Check depths against your stock: recesses, grooves and engraving must leave material behind.
- The example sizes in this README and the guides are examples, not instructions. Confirm your openings, stock and hardware first.

## License and terms

The [Licence.txt](Modified%20Box%20Creator%20V2/Licence.txt) in the Modified Box Creator V2 folder applies to that gadget, which is provided "as-is" and used at your own risk. If you change or share it, keep the notice at the head of its source file.
