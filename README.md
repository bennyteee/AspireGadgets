# Aspire Gadgets

## Door & Drawer Face Builder V2

[Download DoorDrawerFaceBuilderV2.vgadget](https://github.com/bennyteee/AspireGadgets/raw/refs/heads/main/DoorDrawerFaceBuilderV2.vgadget) · [Read the V2 guide](Door%20%26%20Drawer%20Face%20Builder%20V2/Guide.md)

Build inset cabinet doors and drawer fronts together in Aspire 9.5. V2 installs alongside the original Drawer Face Builder, so you can keep using both.

### Features

- **Doors and drawers** — Mix slab and simulated MDF shaker fronts in one batch. Set pull locations, mirror matched pairs, and customize rails, stiles, recesses and chamfers.
- **Blum inset hinges** — Choose screw-on, press-in or INSERTA fixings for CLIP top BLUMOTION 110° hinges. Set the reveal and frame overhang for blocking or extended plates, or choose direct face-frame or frameless mounting.
- **Hinge layout** — Space hinges evenly or enter individual cup centers from the door top. Aspire uses the job’s flip direction to place cup and fixing vectors on the back.
- **Mounting jigs** — Generate compact reversible or full-height drilling templates on a separate sheet. Direct face-frame adapters require Blum PLATEMATE.
- **Assembly reports** — Print or save an offline HTML report with hardware totals, blocking thicknesses, reveal adjustments and dimensioned diagrams for each door and mounting surface.

### Install

1. Download the V2 package above.
2. In Aspire 9.5, select **Gadgets → Install New Gadget** and choose `DoorDrawerFaceBuilderV2.vgadget`.
3. Open **Gadgets → Door & Drawer Face Builder V2**. Restart Aspire if the entry doesn’t appear.

For manual installation, copy the entire [V2 folder](Door%20%26%20Drawer%20Face%20Builder%20V2/) into `C:\Users\Public\Documents\Vectric Files\Gadgets\Aspire V9.5\` and restart Aspire. Use only one installation method.

### First run

Enter finished dimensions in the current job units, with reveals already deducted. For a matched pair, enter the size of one leaf and the pull position on the left leaf. Select **Set hinges** to configure the pair.

Choose **Front only** to skip hinge drilling. For **Faces + back hinge vectors**, start on the front of an empty double-sided job. Create your own toolpaths for hinge holes, pulls, cutouts and jigs. Preview both sides and test on scrap before cutting.

## Drawer Face Builder

Lay out slab and simulated MDF shaker drawer fronts in an Aspire 9.5 job. Enter finished sizes and quantities, choose pull-hole spacing and placement, and select the three shaker cutters from the tool database. Illustrated help is available in the dialog.

![Example batch with slab and shaker drawer fronts and horizontal pulls](images/drawer-faces.png)

### Install

Download [DrawerFaceBuilder.vgadget](https://github.com/bennyteee/AspireGadgets/raw/refs/heads/main/DrawerFaceBuilder.vgadget) and select **Gadgets → Install New Gadget**. For manual installation, copy the [Drawer Face Builder](Drawer%20Face%20Builder/) folder into `C:\Users\Public\Documents\Vectric Files\Gadgets\Aspire V9.5\` and restart Aspire.

### Use

Open an empty material sheet and run **Drawer Face Builder**. Enter dimensions in the current job units. Slab and shaker rows can share a batch. Shaker rows use editable rail, stile, recess and chamfer settings.

Preview the three shaker operations in order: panel clearing, corner cleanup, and inside chamfer. Use the outside profile and pull-hole vectors to set up your cutout and drilling toolpaths separately.

## Modified Box Creator V2

[Download ModifiedBoxCreatorV2.vgadget](https://github.com/bennyteee/AspireGadgets/raw/refs/heads/main/ModifiedBoxCreatorV2.vgadget) · [Read the V2 guide](Modified%20Box%20Creator%20V2/Guide.md)

Lay out a batch of drawer boxes on one Aspire 9.5 sheet and machine test joints before cutting the full batch. V2 installs alongside the original Modified Box Creator.

### Features

- **Drawer batch** — Enter outside dimensions and quantities by row. Copy a configuration, select individual parts and check that the batch fits the sheet.
- **Box construction** — Choose square fingers or dovetails, an open top or a flat or tabbed lid, and a joined or grooved bottom. Lay out thin bottom panels on a separate sheet.
- **Configure / Test** — Generate 2–9 matching pairs from a drawer row. Set the starting clearance and increment, then engrave the signed value on both halves with the same end mill used for cutout. Click the best-fitting pair to apply its clearance to the row.
- **Joint fit** — V2 splits the total clearance equally between the tab and socket. For a 0.625 in joint with +0.008 in clearance, the tab is 0.621 in and the socket is 0.629 in. Adjust dogbone relief independently or leave it on **Auto**.
- **Machining** — Choose vectors only or generate toolpaths. Hover over controls for help. V2 remembers inch and metric settings separately.

### Install

1. Download the V2 package above.
2. In Aspire 9.5, choose **Gadgets → Install New Gadget** and select `ModifiedBoxCreatorV2.vgadget`.
3. Open **Gadgets → Modified Box Creator V2**. Restart Aspire if the entry doesn’t appear.

For manual installation, copy the entire [Modified Box Creator V2 folder](Modified%20Box%20Creator%20V2/) into `C:\Users\Public\Documents\Vectric Files\Gadgets\Aspire V9.5\` and restart Aspire. Use only one installation method.

### First run

Start on an empty sheet with the actual wall thickness. Enter a drawer row, select your end mill and open **Configure / Test**. Preview **Engrave + cut out** in Aspire before machining scrap. Dry-fit the matching pairs at 90 degrees, then reopen the same series and click the best fit.

When making your own paths, profile **outside** the relieved part outlines once and engrave **on** the lettering. Use automatic toolpaths for dovetail sockets. Create groove and separate bottom-panel toolpaths yourself.

## Modified Box Creator

Build a box or drawer with square-tab or dovetail wall joints, then choose how the bottom fits.

![Traditional grooved drawer bottom settings with plan and cross-section drawings](images/modified-box.png)

- **Joined bottom.** Cut the bottom from the same thickness of stock as the walls. The selected square tabs or dovetails join the bottom to the walls.
- **Traditional grooved bottom.** Cut a separate panel from thinner stock. It fits into grooves in the front and both side walls and stops against the full-height back. Enter the actual panel thickness, the height of the groove above the wall’s bottom edge, the depth it cuts into the wall, and the fit allowance. Select **Make Bottom** to generate the panel outline.

For a grooved bottom, use the vectors on **Drawer Bottom Dados** to set up the groove toolpath and the outline on **Drawer Bottom Panel** to cut the separate panel. The illustrated guide shows where to measure the box dimensions and joint width, with a cross-section of the groove and a top view of the panel fit.

[Download Modified Box Creator](https://github.com/bennyteee/AspireGadgets/raw/refs/heads/main/ModifiedBoxCreator.vgadget) · [Source](Modified%20Box%20Creator/)

## Cbuilder 4.0

Generate cabinet vectors from cabinet dimensions, material thickness, joinery, face-frame, drawer, and shelf settings. The gadget organizes its output on cutout, dado, hole, and drawer layers. The installed folder is named Cbuilder 4.0 and its dialog identifies the Lua version as Cabinet Builder 3.3.

![Cabinet Builder setup for an 18-inch-wide base cabinet with a toe kick](images/cabinet-builder.png)

[Download Cbuilder 4.0](https://github.com/bennyteee/AspireGadgets/raw/refs/heads/main/Cbuilder4.0.vgadget) · [Source](Cbuilder%204.0/)

Install either package through **Gadgets → Install New Gadget**. For manual installation, copy its source folder into the Aspire 9.5 gadgets directory and restart Aspire.
