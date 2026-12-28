# Door & Drawer Face Builder V2

Install DoorDrawerFaceBuilderV2.vgadget in Aspire 9.5 or 12. Open Door & Drawer Face Builder V2. The old entry ending in " - Aspire 12" is a separate installation. After checking the combined version, move that old folder out of the Gadgets directory with Aspire closed to avoid duplicate menu entries.

For each unit system, the gadget reuses saved Aspire 12 settings when present, otherwise the original V2 settings. It leaves the other profile intact. Verify the batch, tool numbers and cutting parameters before generating paths.

## Enhanced Native (default)

This is an Aspire V-Carve path. Move both rectangles on the Shaker V-Carve layer together with all matching pocket, corner, profile and hardware vectors. Recalculate All and preview. For a test, use the TEST layer. Changing the offset requires regenerating the rectangles. The start depth is zero and the recess depth limits the cut. A 0.100 inch offset creates a 0.200 inch band. Aspire calculates the corner transitions.

The first launch defaults to Native. Subsequent runs remember the selected mode by unit. Existing imported paths remain external. Regenerate them in a fresh job for native recalculation.

## Remnant placement and Enhanced Custom

Enhanced Custom is an external XYZ toolpath. Aspire cannot recalculate it after a move. For a new layout enter additional X and Y offsets under Frame & tools, measured from the left and bottom of the sheet in job units. Production retains its gap and can reflow to fit the remaining width. Tests start directly at the offset. Offsets reset on reopening and do not affect jigs. Check previous cuts and clamps yourself.

To repair a moved layout, move all related vectors together. Recalculate the native paths individually. Select the moved Shaker Pocket rectangles only, then open Frame & tools and choose Enhanced Custom and Rebuild moved Custom only. Alternatively select only Shaker Chamfer rectangles. Use the original offset, depth, compensation and V-bit. Axis-aligned rectangles from one gadget layer are required. The selection determines XY and layout offsets are ignored. Select every pocket needed in the replacement path, including any unmoved ones that shared the old path.

Preview the rebuilt path alongside the recalculated pocket and corner cleanup. Exclude the original Enhanced path from the post. It is never deleted automatically. Rebuild after each move. Standard remains available for native recalculation.

## Test settings

In a separate scrap job, set the actual thickness and origin. Open Frame & tools, choose a sample, select the three production tools and click Create test only. The sample starts at the specified offset from the sheet lower left regardless of XY origin. Allow extra room for workholding. Check the preview and post only the new TEST paths in numerical order.

With default trim and pitch, Shaker uses 4 x 4 inches, Beadboard 6 x 4 and Both 10 x 4 (or 6 x 8 stacked when width is limited). Larger trim or pitch can increase the blank. The sample uses a 3/8 inch border instead of the production rails and stiles. Production rows, pulls, hinges, jigs and cutout are skipped. Reopen the gadget to return to normal output. Save any unsaved production rows separately before testing.

Both styles clear the recess and clean all four corners. Shaker uses the selected chamfer mode. Beadboard keeps the square wall for moulding, draws trim guides and cuts paired vertical grooves from the recessed floor. The test follows production cutter clearance checks.

## Shaker corners

Frame & tools defaults to Enhanced Native. Standard retains Aspire profile sharpening and ignores compensation. Enhanced Custom uses a 3D external toolpath. Rebuild after changing stock, origin, vectors, bit or dimensions. Check the preview and posted coordinates before cutting scrap. Each face and depth pass has its own contour. The V-bit pass depth limits each pass. Use a sharp, centered V-bit.

For Enhanced Custom only, start at zero compensation. Positive values shorten the lift in both X and Y without moving the straight cuts. At the shortened endpoint the tool lifts vertically to the face and returns. Use multiples of 0.001 inch or 0.0254 mm, below the chamfer offset. A larger value leaves more material.

With a 60 degree cutter, 0.100 inch offset and 0.197 inch recess, expect 0.1732 inch straight depth and 0.197 inch maximum corner depth. Deeper recesses are capped where the two approach curves meet. On 0.750 inch bottom-zero stock check Z0.5768, Z0.5530 and Z0.7500 respectively for straight, deepest and surface moves.

## Doors and drawers

1. **Front only, no hinge holes** keeps pairs and pulls and skips all hinge drilling. This is the default when V2 cannot find two sides. For hinge cups select **Faces + back hinge vectors**. Start on the front of an empty double-sided sheet. Set the flip direction and actual stock thickness in Aspire. Use decimal job units. Enter finished sizes, including any deductions you've made for reveals. The gadget never resizes a door.
2. Select a row in the list; the panel on the right edits it. **Face** holds the style and pull holes. **Hinges** holds the hinge side, mount, cup fixing, thickness, screw pilot, reveal, overhang, offset, count and centers. Left and right refer to the installed front view. **Pair** uses the width of one leaf, quantity in pairs and the pull coordinates of the left leaf. The right leaf mirrors the pull. **None** keeps the normal single face. Add row like last duplicates all settings. Copy duplicates a row and Remove deletes it.
3. Select the mount and fixing. For blocking enter the actual lateral face-frame overhang. The signed offset adds to it, including both leaves in pair mode. Use individual rows for different offsets or positions. Extended mode recommends the nearest catalog recess within 1/16 inch. Check the recommendation against the actual cabinet. Direct frame uses a half-cranked hinge and 175H5030.21 with Blum PLATEMATE.
4. Set count and end distances to cup centers, or enter **all** centers from the top in ascending order separated by spaces, for example `3.5 17 33` in inches. Clear the custom field to resume equal spacing. The initial three hinges are a placeholder. Check finished weight, width, shelf locations and hinge load independently.
5. Pick the three cutters on the **Frame & tools** tab for Shaker and Beadboard rows. Preview those front toolpaths. Create cutout and pull paths yourself. On the opposite side inspect DFB V2 cups, pilots or dowels before assigning your own paths. Aspire handles the flip. Do not mirror again. Check the active side before running. Hardware counts and plate suggestions appear after generation. The last batch is remembered separately for inch and metric jobs.

Fields with a problem are marked red, and the bottom left of the window names the first one.

## Laundry room example

Use two rows set to **Pair** for the uppers. Nominal single leaf size is 13.734375 × 37.3125 inches with uniform 0.09375 reveals. Confirm actual openings and finish allowance first. For the left opening set Left overhang to 0.75 and Right overhang to 0.375. Reverse those values for the right opening. Select extended to get 173H9100.12 outside and 173H9130.06 at the partition, or use flush blocking with 173H7100. The two lower doors each occupy their own opening. Check their width with Blum before choosing hinges since the planned leaves exceed 600 mm. Use **None** for the two upper drawer fronts in the base cabinet.

## Jig sheet

Use a separate empty sheet. Reuse the door rows and change the Create choice on the Output card to Compact jig or Full-height jig. No shaker tools are needed. Identical templates are combined. Exclude any direct adapter rows. Guide diameter is the finished opening in the jig, typically bushing OD with your chosen fit. It is independent of the hinge screw pilot size. The center marks are engraving references. Cut the guides and outlines separately.

Register the drawn left edge at the **finished front plane**, including face-frame thickness. Clamp a straight stop there if needed. If a frame projects over a recessed side, use a spacer or transfer the front datum with a square so the template sits flat. Keep the top up and turn the template over for the other side. Full height equals door height plus two equal reveals. Align the top to the top of the opening. Allow for actual fit and out-of-square frames. For the compact jig align its engraved center with each hinge center measured from the opening top, including the top reveal. Plate holes are 32 mm apart, centered at door thickness + 38.5 mm from the front (57.55 mm for true 3/4 inch stock). This is a flat template without an integral fence.

## Verify before machining

Check a scrap assembly with the exact hardware, material and finish. The cup is 35 mm with a 5 mm edge gap, 22.5 mm center distance and nominal 13 mm depth. Fixings are 45 mm apart, 9.5 mm toward the hinge edge from the cup centerline. Press-in and INSERTA use 8 mm holes. Screw pilot diameter is a user setting. Confirm pilot size, depths, bushing fit, stock remaining, fastener lengths on both sides of a shared partition and clearances before cutting. No hinge or jig depths are programmed. The target-minus-reference figure compares your reveal to the catalog illustration, not a screw-turn instruction.

The editable Blum.dat is a Lua data table loaded at startup. Keep its keys and units in mm. Consult [Blum US Concealed Hinges, pages 10, 49, 51–53 and 88](https://d2.blum.com/services/BEC003/concealedhinges_ep_dok_bus_%24sen-us_%24aof_%24v18.pdf) and [71B3790 specifications](https://www.blum.org.uk/pdf/HIO71B3790-spec.pdf). This version covers 110° inset doors only.

## Hardware summary

The shopping list totals hinges and plates by part number across all hinged rows. Blocking quantities count mounting locations. Continuous strips can serve multiple locations. Screws and other consumables are excluded. Jig runs show hardware for the complete door batch even when identical jigs are combined.

In the fit table, 1L means row 1 left hinge side as seen from the front. Target is the requested hinge-side reveal. Reference is the estimated starting gap for this mounting arrangement. Measure the installed gap first. Widen a tight gap by moving the door away from its hinge-side stile. Narrow a wide gap by moving toward that stile. Recheck the meeting gap on pairs. The comparison is in millimeters of door movement, never screw turns.

## Print or save the assembly report

Use Print in the hardware summary to open the print dialog. Save HTML writes one self-contained report. Open it in a modern browser with JavaScript enabled and use Print or Ctrl+P to select a printer or Save as PDF. The report includes one assembly page per hinged row and hand. Identical copies share the same drawing. Jig runs describe the door batch, independent of how many reusable templates were drawn.

L and R identify hinge sides from the front. The back diagram keeps the top up and reverses left and right. Cup centers are measured down from the finished door top. Plate and screw heights are measured down from the opening top, including the assumed top reveal. Confirm the actual gap before drilling. Plate setback is measured from the finished cabinet front. Direct frame adapters require PLATEMATE. Diagrams are visual references, not full-size drilling templates.

Match the hinge number to the letters in its table row. Measure A down from the finished door top. Measure B (plate center), C (upper hole) and D (lower hole) down from the opening top. E is the horizontal setback measured from the finished front. The inside view shows the mounting surface. Tan rectangles represent blocking locations, not block cut sizes. The enlarged detail uses hinge 1 as the example for all hinges.

## Beadboard with trim inside the MDF pocket

1. Select the Beadboard style in the side panel and all three cutters on the **Frame & tools** tab. Rails, Stiles and Recess depth are shared with Shaker. Set Trim width in the Beadboard card to the actual footprint across the pocket floor. Trim projection above the frame equals trim thickness minus recess depth.
2. Run panel clearing and corner cleanup first. Only Shaker gets the chamfer. Beadboard retains vertical walls for the moulding. Run 04 Beadboard grooves from the cleared floor using the same job zero. Never run it on an uncleared blank.
3. Preview the total cut. A 0.197 in recess and 0.050 in groove reach 0.247 in below the face, leaving 0.503 in in 0.750 in MDF. A pointed 90° cutter makes a 0.100 in wide groove, leaving 0.0875 in between cuts on 0.1875 in centers. Pitch sets the pair repeat. Groove ends hide under trim with clearance for the cutter body. Check actual tool and holder clearance.
4. The pocket boundary is the outside trim line. Trim guides ONLY marks the inside edge and needs no toolpath. Machine pulls and profiles separately. Finish all machining before installing trim.
5. Cut two 45° mitered pieces each way, long point to long point, using pocket width and height. Dry-fit and ease the outside tips for the finishing cutter radius. Glue to the floor and pin through solid areas away from grooves and hardware. Check pin length against trim thickness at the pin location plus remaining MDF, leaving clearance to the back. Test on scrap.

Example in inches — an 18 × 24 face with 2.25 borders and 0.625 trim has a 13.5 × 19.5 pocket and a 12.25 × 18.25 opening. A 2 inch pitch gives six centered pairs. A short drawer may need smaller rails or a slab row.
