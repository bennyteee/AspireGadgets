-- VECTRIC LUA SCRIPT
-- Name: Cabinet Builder
-- Version: 3.3

require "strict"

g_version = "3.3"
g_title   = "Cabinet Builder"

-- ============================================================
-- HARDWARE DATABASE
-- ============================================================
local SLIDE_DATABASE = {
  ["undermount"] = {
    name = "Blum Undermount (Tandem)",
    width_offset = 1.9375,
    top_clearance = 0.28125,
    bottom_clearance = 0.5625,
    increments = {21, 18, 15, 12, 9}
  },
  ["sidemount"] = {
    name = "Side Mount",
    width_offset = 1.0,
    top_clearance = 0.5,
    bottom_clearance = 0.5,
    increments = {22, 20, 18, 16, 14, 12}
  }
}

function DrawRect(layer, x, y, w, h)
  if w <= 0 or h <= 0 then return end
  local c = Contour(0.0)
  c:AppendPoint(Point2D(x,     y    ))
  c:LineTo(     Point2D(x + w, y    ))
  c:LineTo(     Point2D(x + w, y + h))
  c:LineTo(     Point2D(x,     y + h))
  c:LineTo(     Point2D(x,     y    ))
  layer:AddObject(CreateCadContour(c), false)
end

function DrawFaceFrame(layer, x, cab_w, cab_h, stile_w, top_rail_h, bot_rail_h)
  DrawRect(layer, x, 0, stile_w, cab_h)
  DrawRect(layer, x + cab_w - stile_w, 0, stile_w, cab_h)
  DrawRect(layer, x + stile_w, 0, cab_w - (stile_w * 2), bot_rail_h)
  DrawRect(layer, x + stile_w, cab_h - top_rail_h, cab_w - (stile_w * 2), top_rail_h)
end

function DrawCircle(layer, cx, cy, r)
  local c = Contour(0.0)
  c:AppendPoint(Point2D(cx + r, cy))
  c:ArcTo(Point2D(cx - r, cy), 1.0)
  c:ArcTo(Point2D(cx + r, cy), 1.0)
  layer:AddObject(CreateCadContour(c), false)
end

-- Dado groove: runs full panel width, overcut extends left and right.
-- groove_h is the drawn groove height (ply); dado_depth stays the cutting depth.
function DrawDadoGroove(layer, panel_x, panel_w, y_bottom, groove_h, overcut)
  local ex = overcut or 0.0
  DrawRect(layer, panel_x - ex, y_bottom, panel_w + (ex * 2), groove_h)
end

-- Rabbet along one vertical edge of the side panel.
-- mirrored=false: rabbet on right edge (back of cabinet) - Side 1
-- mirrored=true:  rabbet on left  edge (back of cabinet) - Side 2
function DrawRabbetNotch(layer, panel_x, panel_w, panel_h, rabbet_width, overcut, mirrored)
  local ex = overcut or 0.0
  local rx
  if mirrored then
    rx = panel_x                         -- left edge for mirrored side
  else
    rx = panel_x + panel_w - rabbet_width  -- right edge for normal side
  end
  DrawRect(layer, rx, -ex, rabbet_width, panel_h + (ex * 2))
end

-- Toe kick notch on the front-bottom corner.
-- mirrored=false: notch at left  edge (front) - Side 1
-- mirrored=true:  notch at right edge (front) - Side 2
function DrawToeKick(layer, panel_x, panel_w, tk_d, tk_h, mirrored)
  local nx
  if mirrored then
    nx = panel_x + panel_w - tk_d       -- right edge for mirrored side
  else
    nx = panel_x                         -- left edge for normal side
  end
  DrawRect(layer, nx, 0, tk_d, tk_h)
end

-- Shelf pin hole columns.
-- Inset from front and back edges — same either way since both
-- columns are present on each side; no directional change needed.
function DrawShelfPinHoles(layer, panel_x, panel_w, floor_y, ceil_y, num_holes, pin_inset)
  local col_front = panel_x + pin_inset
  local col_rear  = panel_x + panel_w - pin_inset
  local spacing   = (ceil_y - floor_y) / (num_holes + 1)
  for i = 1, num_holes do
    local hy = floor_y + i * spacing
    DrawCircle(layer, col_front, hy, 0.125)
    DrawCircle(layer, col_rear,  hy, 0.125)
  end
end

-- Drawer slide mounting holes.
-- mirrored=false: front hole near left edge  - Side 1
-- mirrored=true:  front hole near right edge - Side 2
function DrawDrawerHoles(layer, panel_x, panel_w, hole_y, mirrored)
  local r = 0.0625
  local front_x, mid_x, back_x
  if mirrored then
    -- flip: what was left-setback is now right-setback
    front_x = panel_x + panel_w - 1.456
    mid_x   = panel_x + (panel_w / 2)
    back_x  = panel_x + 2.0
  else
    front_x = panel_x + 1.456
    mid_x   = panel_x + (panel_w / 2)
    back_x  = panel_x + panel_w - 2.0
  end
  DrawCircle(layer, front_x, hole_y, r)
  DrawCircle(layer, mid_x,   hole_y, r)
  DrawCircle(layer, back_x,  hole_y, r)
end

-- KV channels: two vertical dado channels, inset from front and rear edges.
-- Inset is symmetric so no mirroring needed.
function DrawKVChannels(layer, panel_x, panel_w, floor_y, ceil_y, kv_inset)
  local channel_w = 0.625
  local channel_h = ceil_y - floor_y
  local front_x   = panel_x + kv_inset - (channel_w / 2)
  local rear_x    = panel_x + panel_w - kv_inset - (channel_w / 2)
  DrawRect(layer, front_x, floor_y, channel_w, channel_h)
  DrawRect(layer, rear_x,  floor_y, channel_w, channel_h)
end

function SnapToHardware(depth, increments)
  for _, v in ipairs(increments) do
    if depth >= v then return v end
  end
  return increments[#increments] or 9
end

function ParseRows(row_str)
  local rows = {}
  for token in row_str:gmatch("[^,]+") do
    token = token:match("^%s*(.-)%s*$")
    local rtype, rh = token:match("^(%a+):?(.*)")
    local h = tonumber(rh)
    table.insert(rows, { rtype = rtype, height = h })
  end
  return rows
end

function ExpandPreset(preset_str, num_rows)
  if preset_str == "shelves" then
    local t = {}
    for i = 1, num_rows do t[i] = "shelf" end
    return table.concat(t, ",")
  elseif preset_str == "equal" then
    local t = {}
    for i = 1, num_rows do t[i] = "drawer" end
    return table.concat(t, ",")
  elseif preset_str == "1large2equal" then
    return "drawer,drawer,drawer"
  elseif preset_str == "1large3equal" then
    return "drawer,drawer,drawer,drawer"
  elseif preset_str == "2equal1large" then
    return "drawer,drawer,drawer"
  else
    return preset_str
  end
end

function AssignHeights(rows, usable_h, preset_str, num_rows)
  local ratios = nil
  if preset_str == "1large2equal" then
    ratios = {1.0, 1.0, 1.5}
  elseif preset_str == "1large3equal" then
    ratios = {1.0, 1.0, 1.0, 1.5}
  elseif preset_str == "2equal1large" then
    ratios = {1.5, 1.0, 1.0}
  end

  if ratios then
    local total_ratio = 0
    for _, r in ipairs(ratios) do total_ratio = total_ratio + r end
    local unit = usable_h / total_ratio
    for i, row in ipairs(rows) do
      row.height = unit * (ratios[i] or 1.0)
    end
    return
  end

  local used     = 0
  local unfilled = 0
  for _, row in ipairs(rows) do
    if row.height then
      used = used + row.height
    else
      unfilled = unfilled + 1
    end
  end
  local fill_h = (unfilled > 0) and ((usable_h - used) / unfilled) or 0
  for _, row in ipairs(rows) do
    if not row.height then row.height = fill_h end
  end
end

-- ============================================================
-- MAIN BUILD FUNCTION
-- ============================================================
function BuildCabinet(job, params)

  local l_cab = job.LayerManager:GetLayerWithName("CB - Cutout")
  local l_dad = job.LayerManager:GetLayerWithName("CB - Dados")
  local l_hol = job.LayerManager:GetLayerWithName("CB - Holes")
  local l_drw = job.LayerManager:GetLayerWithName("CB - Drawers")

  local gap = 0.5

  local ply         = params.ply
  local cab_w       = params.cab_w
  local cab_h       = params.cab_h
  local cab_d       = params.cab_d
  local joint_type  = params.joint_type
  local back_type   = params.back_type
  local back_thick  = params.back_thick
  local use_tk      = params.use_tk
  local tk_h        = params.tk_h
  local tk_d        = params.tk_d
  local top_type    = params.top_type
  local stretcher_w = params.stretcher_w
  local frame_type  = params.frame_type
  local slide_type  = params.slide_type
  local shelf_type  = params.shelf_type
  local preset      = params.preset
  local num_rows    = params.num_rows
  local row_str     = params.row_str
  local overcut     = params.overcut

  local slide_data = SLIDE_DATABASE[slide_type] or SLIDE_DATABASE["undermount"]

  local dado_depth   = ply / 2
  local drw_side_ply = 0.5
  local hw_inset     = 1.5

  local eff_tk_h = use_tk and tk_h or 0.0
  local eff_tk_d = use_tk and tk_d or 0.0

  if cab_h < (eff_tk_h + (ply * 2)) then
    DisplayMessageBox("Error: Cabinet height is too short for material and toe kick.")
    return false
  end

  local opening_w = cab_w - (2 * ply)
  if frame_type == "faceframe" then
    opening_w = opening_w - (params.ff_stile * 2)
  end

  local floor_y  = eff_tk_h + ply
  local ceil_y   = cab_h - ply
  local usable_h = ceil_y - floor_y

  local box_depth = SnapToHardware(cab_d - back_thick - 1.0, slide_data.increments)
  local box_w     = opening_w - slide_data.width_offset

  local final_row_str = (preset == "custom") and row_str or ExpandPreset(preset, num_rows)
  local rows = ParseRows(final_row_str)
  AssignHeights(rows, usable_h, preset, num_rows)

  local cx = 0.0

  if frame_type == "faceframe" then
    DrawFaceFrame(l_cab, cx, cab_w, cab_h, params.ff_stile, params.ff_rail, params.ff_rail)
    cx = cx + cab_w + gap
  end

  local side_w = cab_d
  local side_h = cab_h

  -- -------------------------------------------------------
  -- DrawSidePanel: mirrored=false for Side 1, true for Side 2
  -- On the cut sheet both panels lay flat face-up.
  -- Side 1: front of cabinet = LEFT edge  (x = panel_x)
  -- Side 2: front of cabinet = RIGHT edge (x = panel_x + side_w)
  --         so all front/back offsets are reversed.
  -- -------------------------------------------------------
  local function DrawSidePanel(sx, mirrored)

    -- Panel outline
    DrawRect(l_cab, sx, 0, side_w, side_h)

    -- Toe kick notch
    if use_tk then
      DrawToeKick(l_cab, sx, side_w, eff_tk_d, eff_tk_h, mirrored)
    end

    if joint_type == "dado" then
      -- Bottom dado runs full width — overcut direction flips with mirror
      -- but since DrawDadoGroove extends equally left and right, no change needed
      DrawDadoGroove(l_dad, sx, side_w, eff_tk_h, ply, overcut)

      if top_type == "full" then
        DrawDadoGroove(l_dad, sx, side_w, side_h - ply, ply, overcut)
      elseif top_type == "stretchers" then
        -- Front stretcher pocket: near front edge
        -- Back stretcher pocket: near back edge
        -- These flip with mirror. Nominal starts (not mirrored), then each
        -- pocket extends by overcut at both ends so the stretcher seats fully.
        local front_sx, back_sx
        if mirrored then
          -- front = right side, back = left side
          front_sx = sx + side_w - stretcher_w
          back_sx  = sx + back_thick
        else
          -- front = left side, back = right side
          front_sx = sx
          back_sx  = sx + side_w - back_thick - stretcher_w
        end
        DrawRect(l_dad, front_sx - overcut, side_h - ply, stretcher_w + (2 * overcut), ply)
        DrawRect(l_dad, back_sx  - overcut, side_h - ply, stretcher_w + (2 * overcut), ply)
      end
    end

    -- Back rabbet (flips edge with mirror)
    if back_type == "rabbet" then
      DrawRabbetNotch(l_dad, sx, side_w, side_h, back_thick, overcut, mirrored)
    end

    -- Interior shelf / drawer joinery.
    -- Rows are listed top to bottom; walk down from the top so row 1
    -- touches the top of the cabinet and any free space stays at the bottom.
    local cursor_y = ceil_y
    for _, row in ipairs(rows) do
      local rh = row.height
      cursor_y = cursor_y - rh
      if row.rtype == "shelf" then
        if shelf_type == "dado" then
          DrawDadoGroove(l_dad, sx, side_w,
                         cursor_y + (rh / 2) - (ply / 2), ply, overcut)
        elseif shelf_type == "pins" then
          -- Pin holes are symmetric — no mirror needed
          DrawShelfPinHoles(l_hol, sx, side_w, cursor_y, cursor_y + rh, 6, hw_inset)
        elseif shelf_type == "kv" then
          -- KV channels are symmetric — no mirror needed
          DrawKVChannels(l_dad, sx, side_w, cursor_y, cursor_y + rh, hw_inset)
        end
      elseif row.rtype == "drawer" then
        local slide_hole_y
        if slide_type == "undermount" then
          slide_hole_y = cursor_y + slide_data.bottom_clearance + 0.375
        else
          slide_hole_y = cursor_y + (rh / 2)
        end
        -- Drawer holes: front/back positions flip with mirror
        DrawDrawerHoles(l_hol, sx, side_w, slide_hole_y, mirrored)
      end
    end
  end

  -- Side 1: normal
  DrawSidePanel(cx, false)
  cx = cx + side_w + gap

  -- Side 2: mirrored
  DrawSidePanel(cx, true)
  cx = cx + side_w + gap

  -- Bottom panel. Panels reach into the dados with a tongue of two groove depths.
  local tongue = (joint_type == "dado") and (2 * dado_depth) or 0
  local bot_w = cab_w - (2 * ply) + tongue
  local bot_d = cab_d - back_thick
  DrawRect(l_cab, cx, 0, bot_w, bot_d)
  cx = cx + bot_w + gap

  -- Back panel
  local back_w
  if back_type == "rabbet" then
    back_w = cab_w - (2 * ply) + (2 * back_thick)
  else
    back_w = cab_w - (2 * ply)
  end
  local back_h = cab_h - eff_tk_h
  DrawRect(l_cab, cx, 0, back_w, back_h)
  cx = cx + back_w + gap

  -- Top panel or stretchers (same tongue as the bottom panel)
  local top_w = cab_w - (2 * ply) + tongue
  if top_type == "full" then
    local top_d = cab_d - back_thick
    DrawRect(l_cab, cx, 0, top_w, top_d)
    cx = cx + top_w + gap
  elseif top_type == "stretchers" then
    DrawRect(l_cab, cx, 0, top_w, stretcher_w)
    cx = cx + top_w + gap
    DrawRect(l_cab, cx, 0, top_w, stretcher_w)
    cx = cx + top_w + gap
  end

  -- Shelf and drawer box panels.
  -- Shelves span the opening between the sides regardless of face frame or
  -- joint type; a face frame would otherwise leave them short of the pins.
  local shelf_d = cab_d - back_thick - 0.5
  local shelf_w = cab_w - (2 * ply)
  if shelf_type == "dado" then
    shelf_w = shelf_w + (2 * dado_depth)
  end

  for _, row in ipairs(rows) do
    local rh = row.height
    if row.rtype == "shelf" then
      DrawRect(l_cab, cx, 0, shelf_w, shelf_d)
      cx = cx + shelf_w + gap
    elseif row.rtype == "drawer" then
      local box_h = rh - slide_data.top_clearance - slide_data.bottom_clearance

      DrawRect(l_drw, cx, 0, box_depth, box_h)
      cx = cx + box_depth + gap
      DrawRect(l_drw, cx, 0, box_depth, box_h)
      cx = cx + box_depth + gap

      DrawRect(l_drw, cx, 0, box_w, box_h)
      cx = cx + box_w + gap

      local back_box_h = box_h
      if slide_type == "undermount" then back_box_h = box_h - drw_side_ply end
      DrawRect(l_drw, cx, 0, box_w, back_box_h)
      cx = cx + box_w + gap

      local bot_box_w = box_w - (2 * drw_side_ply) + (drw_side_ply / 2)
      local bot_box_d = box_depth - drw_side_ply
      DrawRect(l_drw, cx, 0, bot_box_w, bot_box_d)
      cx = cx + bot_box_w + gap
    end
  end

  job:Refresh2DView()

  -- Cut-depth notes for the final message, returned for main to append.
  local has_shelf_dado = false
  if shelf_type == "dado" then
    for _, row in ipairs(rows) do
      if row.rtype == "shelf" then has_shelf_dado = true break end
    end
  end
  local dado_note = nil
  if joint_type == "dado" or has_shelf_dado then
    dado_note = string.format('Cut dados %.3f" deep.', dado_depth)
  end
  local rabbet_note = nil
  if back_type == "rabbet" then
    rabbet_note = string.format('Cut the back rabbet %.3f" deep.', back_thick)
  end

  return true, box_depth, slide_data.name, dado_note, rabbet_note
end

-- ============================================================
-- ENTRY POINT
-- ============================================================
function main(script_path)
  local job = VectricJob()
  if not job.Exists then
    DisplayMessageBox("No job is currently open in Aspire.")
    return false
  end

  local html_path = "file:" .. script_path .. "\\CabinetBuilder_Dialog.htm"
  local dialog = HTML_Dialog(false, html_path, 1040, 760, g_title)

  dialog:AddLabelField("GadgetTitle",   g_title)
  dialog:AddLabelField("GadgetVersion", g_version)

  dialog:AddTextField("plyThick",   "0.75")
  dialog:AddTextField("cabWidth",   "18.0")
  dialog:AddTextField("cabHeight",  "34.5")
  dialog:AddTextField("cabDepth",   "24.0")
  dialog:AddTextField("backThick",  "0.25")

  dialog:AddTextField("jointType",  "dado")
  dialog:AddTextField("backType",   "butt")

  dialog:AddTextField("topType",    "stretchers")
  dialog:AddTextField("stretcherW", "4.0")

  dialog:AddTextField("useToeKick", "yes")
  dialog:AddTextField("toeKickH",   "3.5")
  dialog:AddTextField("toeKickD",   "3.0")

  dialog:AddTextField("overcutAmt", "0.125")

  dialog:AddTextField("frameType",  "frameless")
  dialog:AddTextField("ffStileW",   "1.5")
  dialog:AddTextField("ffRailH",    "1.5")

  dialog:AddTextField("slideType",  "undermount")
  dialog:AddTextField("shelfType",  "pins")

  dialog:AddTextField("preset",     "equal")
  dialog:AddTextField("numRows",    "3")
  dialog:AddTextField("rowString",  "drawer,drawer,drawer")

  if not dialog:ShowDialog() then return false end

  local p = {}
  p.ply        = tonumber(dialog:GetTextField("plyThick"))
  p.cab_w      = tonumber(dialog:GetTextField("cabWidth"))
  p.cab_h      = tonumber(dialog:GetTextField("cabHeight"))
  p.cab_d      = tonumber(dialog:GetTextField("cabDepth"))
  p.back_thick = tonumber(dialog:GetTextField("backThick"))

  p.joint_type  = dialog:GetTextField("jointType")
  p.back_type   = dialog:GetTextField("backType")

  p.top_type    = dialog:GetTextField("topType")
  p.stretcher_w = tonumber(dialog:GetTextField("stretcherW")) or 4.0

  p.use_tk = (dialog:GetTextField("useToeKick") == "yes")
  p.tk_h   = tonumber(dialog:GetTextField("toeKickH")) or 0
  p.tk_d   = tonumber(dialog:GetTextField("toeKickD")) or 0

  p.overcut  = tonumber(dialog:GetTextField("overcutAmt")) or 0.125
  p.ff_stile = tonumber(dialog:GetTextField("ffStileW")) or 1.5
  p.ff_rail  = tonumber(dialog:GetTextField("ffRailH"))  or 1.5

  p.frame_type = dialog:GetTextField("frameType")
  p.slide_type = dialog:GetTextField("slideType")
  p.shelf_type = dialog:GetTextField("shelfType")

  p.preset   = dialog:GetTextField("preset")
  p.num_rows = tonumber(dialog:GetTextField("numRows")) or 1
  p.row_str  = dialog:GetTextField("rowString")

  if not (p.ply and p.cab_w and p.cab_h and p.cab_d and p.back_thick) then
    DisplayMessageBox("Please fill in all cabinet dimension fields.")
    return false
  end

  local ok, hw_size, hw_name, dado_note, rabbet_note = BuildCabinet(job, p)

  if ok then
    local extra = ""
    if dado_note then extra = extra .. "\n" .. dado_note end
    if rabbet_note then extra = extra .. "\n" .. rabbet_note end
    DisplayMessageBox(string.format(
      "Cabinet Builder v%s complete!\n\n" ..
      "Cabinet: %.2f\" W x %.2f\" H x %.2f\" D\n" ..
      "Top: %s   Hardware: %s\n" ..
      "Slide size selected: %d\"\n\n" ..
      "Parts separated by Toolpath Layers:\n" ..
      "   - CB - Cutout\n" ..
      "   - CB - Dados\n" ..
      "   - CB - Holes\n" ..
      "   - CB - Drawers" .. extra,
      g_version, p.cab_w, p.cab_h, p.cab_d,
      p.top_type, hw_name, hw_size))
  end

  return true
end
