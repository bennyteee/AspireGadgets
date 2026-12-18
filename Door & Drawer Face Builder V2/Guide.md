# Door & Drawer Face Builder V2

Install DoorDrawerFaceBuilderV2.vgadget through Gadgets → Install New Gadget, or copy this folder alongside the original and restart Aspire 9.5. Use one method. The original gadget stays independent.

## Doors and drawers

1. **Front only** keeps matched pairs and pulls and skips all hinge drilling. This is the default when V2 cannot find two sides. For hinge cups select **Faces + back hinge vectors**. Start on the front of an empty double-sided sheet. Set the flip direction and actual stock thickness in Aspire. Use decimal job units. Enter finished sizes, including any deductions you've made for reveals. The gadget never resizes a door.
2. Click **Set hinges** on a row. Left and right refer to the installed front view. Matched pair uses the width of one leaf, quantity in pairs and the pull coordinates of the left leaf. The right leaf mirrors the pull. Drawer / none keeps the normal single face. Add row like last duplicates all settings.
3. Select the mount and fixing. For blocking enter the actual lateral face-frame overhang. The signed offset adds to it, including both leaves in pair mode. Use individual rows for different offsets or positions. Extended mode recommends the nearest catalog recess within 1/16 inch. Check the recommendation against the actual cabinet. Direct frame uses a half-cranked hinge and 175H5030.21 with Blum PLATEMATE.
4. Set count and end distances to cup centers, or enter **all** centers from the top in ascending order separated by spaces, for example `3.5 17 33` in inches. Clear the custom field to resume equal spacing. The initial three hinges are a placeholder. Check finished weight, width, shelf locations and hinge load independently.
5. Pick the original three tools for shaker rows. Preview those front toolpaths. Create cutout and pull paths yourself. On the opposite side inspect DFB V2 cups, pilots or dowels before assigning your own paths. Aspire handles the flip. Do not mirror again. Check the active side before running. Hardware counts and plate suggestions appear after generation. The last batch is remembered separately for inch and metric jobs.

## Laundry room example

Use two matched-pair rows for the uppers. Nominal single leaf size is 13.734375 × 37.3125 inches with uniform 0.09375 reveals. Confirm actual openings and finish allowance first. For the left opening set L/R to 0.75 and 0.375. Reverse those values for the right opening. Select extended to get 173H9100.12 outside and 173H9130.06 at the partition, or use flush blocking with 173H7100. The two lower doors each occupy their own opening. Check their width with Blum before choosing hinges since the planned leaves exceed 600 mm. Use drawer / none for the two upper drawer fronts in the base cabinet.

## Jig sheet

Use a separate empty sheet. Reuse the door rows and change Output to compact or full height. No shaker tools are needed. Identical templates are combined. Exclude any direct adapter rows. Guide diameter is the finished opening in the jig, typically bushing OD with your chosen fit. It is independent of the hinge screw pilot size. The center marks are engraving references. Cut the guides and outlines separately.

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
