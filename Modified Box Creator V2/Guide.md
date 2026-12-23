# Modified Box Creator V2

Install ModifiedBoxCreatorV2.vgadget through Gadgets → Install New Gadget in Aspire 9.5, or copy the complete Modified Box Creator V2 folder into the Aspire gadgets directory and restart Aspire. Choose one method. The existing Modified Box Creator remains independent.

## First test

1. Open an empty sheet with the thickness of your actual drawer walls. Set zero and choose your production end mill. Drawer batches default to vectors only. Configure / Test has its own output choice and defaults to Engrave + cut out.
2. Enter the drawer's outside width, depth and height. For an open drawer, the height is the finished wall height. For a lidded box, height includes the lid. Select a row, then set joint, joint width, gap, bottom and top in the panel on the right.
3. Choose **Configure / Test**. Source row 1 uses the first drawer's wall joint geometry. The test makes one tab piece and one matching socket piece for each setting. It omits the bottom and lid joinery so you can isolate the wall fit. Grip width adds solid stock behind the joint.
4. For an inch example with 1/2 inch stock, a 1/4 inch end mill and a 6 inch high open drawer, try a 0.625 inch square finger, 2 inch grip and 0.625 inch gap. Five pairs fit across a 32 × 8 inch sheet. The starting values are examples. Check workholding and actual stock.
5. Select **Engrave + cut out** to create a shallow offset engraving, any dovetail socket paths, then the cutout with one end mill. On the sheet, read from the lower left across, then move up. Each pair stays together, tabs on the left and sockets on the right. Both halves carry the signed total offset in the current job units. For example, +0.004 on an inch sheet means the socket is 0.004 inch wider than the finger.
6. Preview every path in Aspire. Check tabs, cutter reach, stock thickness and workholding. Machine sockets before cutting parts free. Clean up the edges and dry-fit each matching pair at 90 degrees. Do not force tight joints.
7. Open an empty production sheet with the same stock and cutter. Reopen **Configure / Test** with the same row and series settings. Click the best-fitting pair to apply its clearance to the source row. The dialog returns to Drawer batch. Copy that row to reuse its settings.

| Pair | Total clearance | Tab width | Socket width |
|---|---:|---:|---:|
| 1 | 0.000 | 0.625 | 0.625 |
| 2 | 0.002 | 0.624 | 0.626 |
| 3 | 0.004 | 0.623 | 0.627 |
| 4 | 0.006 | 0.622 | 0.628 |
| 5 | 0.008 | 0.621 | 0.629 |

Positive clearance narrows each tab by half the engraved number and expands its matching socket by the other half. Negative values tighten the fit. Each feature stays centered on its original pitch. Depth still follows wall stock. For dovetails the width is measured at the neck.

Earlier versions put the entire change in the socket. Retest saved settings on a fresh sheet before production. Discard old centerline exports. Do not combine them with the new outlines.

## Dogbone offset

Under **Machining**, set **Dogbone offset** in the current job units. This is the distance from the theoretical sharp corner to the deepest point of the circular relief along the corner bisector. Increasing the value removes more material at the corner. It leaves the arc endpoints, joint centers and specified tab and socket widths unchanged.

- **Auto** preserves the previous 4% of cutter radius. A 0.125 inch bit gives 0.0025 inch (0.0635 mm). Reset restores it.
- **0** keeps a relief arc reaching the corner with no extra overcut.
- A custom value replaces the automatic amount. V2 accepts up to one quarter of the cutter diameter (0.03125 inch with a 0.125 inch bit) to limit the extra cut.

The setting is shared across test pairs and drawer rows and remembered separately in inch and metric jobs. The completion message shows the actual offset. Engraved numbers still identify the total joint gap. Keep your cutter and relief setting consistent between the test and final cuts. Separate bottom panels do not use this setting.

## Run a batch

Use a row per size or configuration. Copy duplicates all settings. The panel shows the front wall with the number of fingers the joint width gives. Parts to include, in the panel on the right, controls individual walls, bottom and lid. Each sheet uses one wall thickness and one end mill. The batch is stored separately for inch and metric jobs. V2 arranges by height without rotating pieces. If a batch will not fit, split it across separate runs. This is a single-sheet layout, not optimized nesting.

- **Joined bottom** uses the wall stock and joint style.
- **Grooved bottom** adds groove vectors to the front and both sides. The back stays full height. The shared fit allowance widens the groove and reduces both panel dimensions. Make the groove toolpaths yourself at the entered depth before cutout.
- **Bottom panels** lays out separate grooved-bottom outlines. Use a new job with the panel thickness and confirm the original wall thickness. Use outside profiles for these panel outlines. Include outlines in the batch only if you want a reference on the wall sheet.

## Layers and machining

Each OUTSIDE layer contains one set of finished boundaries with circular relief at inside corners. Profile OUTSIDE once with the selected cutter and zero extra allowance. Only the lettering uses Profile ON. Regenerate the vectors when cutter diameter changes. A cutter that cannot fit the relief requires a new layout. Keep labels, grooves, pockets and part profiles separate when exporting. Flat lids need a half-depth rebate. Vectors alone cannot cut the sloped dovetail sockets. Choose Create toolpaths for those. Automatic paths do not include bottom grooves or separate thin panels. Always inspect the Aspire preview and a physical test joint before machining the production batch.

## Engraving the test offsets

Choose the actual end mill from the tool database. A 0.125 inch compression end mill is a good size for the lettering if rated for the intended cuts. V2 uses the same tool entry for the text and joints. Verify the manufacturer's plunge and routing limits, feeds and speeds. The default depth is 0.020 inch or 0.5 mm. Check the finish on scrap since shallow lettering may engage only the upcut portion of a compression bit.

V2 orients single-line numbers along the longer direction of each grip. It checks space for the cutter and skips the entire run if the text cannot fit. Use a smaller cutter, taller test row or wider grip if necessary. For manual machining select Vectors only, then profile ON the offset lettering at the desired shallow depth without tabs. Keep both pieces secured until the lettering and socket paths are complete.
