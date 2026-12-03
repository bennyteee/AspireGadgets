# Aspire Gadgets

## Drawer Face Builder

Lay out slab and simulated MDF shaker drawer fronts in an Aspire 9.5 job. Enter finished sizes and quantities, choose pull-hole spacing and placement, and select the three shaker cutters from the tool database. Illustrated help is available in the dialog.

![Example batch with slab and shaker drawer fronts and horizontal pulls](images/drawer-faces.png)

### Install

Download [DrawerFaceBuilder.vgadget](https://github.com/bennyteee/AspireGadgets/raw/refs/heads/main/DrawerFaceBuilder.vgadget) and select **Gadgets → Install New Gadget**. For manual installation, copy the [Drawer Face Builder](Drawer%20Face%20Builder/) folder into `C:\Users\Public\Documents\Vectric Files\Gadgets\Aspire V9.5\` and restart Aspire.

### Use

Open an empty material sheet and run **Drawer Face Builder**. Enter dimensions in the current job units. Slab and shaker rows can share a batch. Shaker rows use editable rail, stile, recess and chamfer settings.

Preview the three shaker operations in order: panel clearing, corner cleanup, and inside chamfer. Use the outside profile and pull-hole vectors to set up your cutout and drilling toolpaths separately.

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
