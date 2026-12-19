-- VECTRIC LUA SCRIPT
--require("mobdebug").start()
-- Modified Box Creator V2. Original geometry and toolpath routines adapted for batches.
function Face(contour, dovetails, tabs, name)
    local obj ={}
    obj.contour = contour
    obj.dovetail_list = dovetails
    obj.name = name
    obj.tabs = tabs
  obj.is_lid = false
  obj.feature_contours = {}
  obj.cut_with_main = true
  return obj
end

function Lid(outer_contour, inner_contour, dovetails, tabs, name)
  local obj = {}
  obj.contour = outer_contour
  obj.is_lid = true
  obj.inner_contour = inner_contour
  obj.tabs = tabs
  obj.name = name
  obj.dovetail_list = dovetails
  obj.feature_contours = {}
  obj.cut_with_main = true
  return obj
end

function TransformFace(face, xform)
    face.contour:Transform(xform)

    if (face.is_lid) then
        face.inner_contour:Transform(xform)
    end

    -- Transform dovetail markers
    local dovetails = face.dovetail_list
    for i=1,#dovetails do
        local marker = dovetails[i]
        marker:Transform(xform)
    end

  -- Transform the tabs
  local tabs = face.tabs
  for i=1,#tabs do
    face.tabs[i] =  xform * face.tabs[i]
  end

  -- Transform any feature contours associated with this face (e.g. drawer-bottom dados)
  if face.feature_contours then
    for i=1,#face.feature_contours do
      face.feature_contours[i]:Transform(xform)
    end
  end


end

function MakeBottomFaceContour(width, height, thickness, start_point, dovetail, use_dovetails,name)

    local dovetail_markers = {}
    local tablist = {}
    local outer_blc = start_point
    local outer_brc = start_point  + width*Vector2D(1,0)
    local outer_trc = outer_brc + height*Vector2D(0,1)
    local outer_tlc = start_point + height*Vector2D(0, 1)

    -- // Width and height of interior rectangle
    local inner_width = width - 2*thickness
    local inner_height = height - 2*thickness

    -- Calculate number of flaps needed. In this case
    -- then each "flap" represents a piece of the outer
    -- contour then goes inwards
    local num_flaps_w = math.floor((0.5*inner_width) / dovetail.min_width )
    local num_flaps_h = math.floor((0.5*inner_height) / dovetail.min_width)

    local tab_space_w = (inner_width - num_flaps_w*dovetail.min_width)/ (num_flaps_w + 1)
    local tab_space_h = (inner_height - num_flaps_h*dovetail.min_width)/ (num_flaps_h + 1)


    -- Create the contour
    local contour = Contour(0.0)
    contour:AppendPoint(start_point)

    -- Create blc -> brc
    -- Create the internal flaps.

    local unit_x = Vector2D(1,0)
    local unit_y = Vector2D(0,1)

    -- line to first
    LineToVector(contour, (thickness + tab_space_w - dovetail.fit/2)*unit_x)
    AddMiddleOfLastSpanToList(contour, tablist)
    AddFemaleDoveTailsAlongLine(thickness, dovetail, unit_x, unit_y, contour, num_flaps_w, tab_space_w, dovetail_markers)
    contour:LineTo(outer_brc)
    AddMiddleOfLastSpanToList(contour, tablist)


    -- Create brc -> trc
    LineToVector(contour, (thickness + tab_space_h - dovetail.fit/2)*unit_y)
    AddMiddleOfLastSpanToList(contour, tablist)
    AddFemaleDoveTailsAlongLine(thickness, dovetail, unit_y, -unit_x, contour, num_flaps_h, tab_space_h, dovetail_markers)
    contour:LineTo(outer_trc)
    AddMiddleOfLastSpanToList(contour, tablist)

    -- Create trc -> tlc
    LineToVector(contour, (thickness + tab_space_w - dovetail.fit/2)*(-unit_x))
    AddMiddleOfLastSpanToList(contour, tablist)
    AddFemaleDoveTailsAlongLine(thickness, dovetail, -unit_x, -unit_y, contour, num_flaps_w, tab_space_w, dovetail_markers)
    contour:LineTo(outer_tlc)
    AddMiddleOfLastSpanToList(contour, tablist)

    -- Create tlc -> blc
    LineToVector(contour, (thickness + tab_space_h - dovetail.fit/2)*(-unit_y))
    AddMiddleOfLastSpanToList(contour, tablist)
    AddFemaleDoveTailsAlongLine(thickness, dovetail, -unit_y, unit_x, contour, num_flaps_h, tab_space_h, dovetail_markers)
    contour:LineTo(outer_blc)
    AddMiddleOfLastSpanToList(contour, tablist)

    return Face(contour, dovetail_markers, tablist, name)
end

-- Create a rectangular dado/pocket vector on a drawer wall.
-- dado_height is measured from the physical bottom edge of the wall to the bottom edge of the dado.
function MakeDrawerBottomDado(face_width, thickness, dado_height, groove_width)
  local unit_x = Vector2D(1,0)
  local unit_y = Vector2D(0,1)
  local x1 = thickness
  local x2 = face_width - thickness
  local y1 = dado_height
  local y2 = dado_height + groove_width

  local contour = Contour(0.0)
  contour:AppendPoint(Point2D(x1, y1))
  contour:LineTo(Point2D(x2, y1))
  contour:LineTo(Point2D(x2, y2))
  contour:LineTo(Point2D(x1, y2))
  contour:LineTo(Point2D(x1, y1))
  return contour
end

-- Create the plain thin drawer bottom used by the grooved-bottom option.
-- It is intentionally excluded from the current job's automatic cutout toolpath because
-- it is normally machined from different-thickness stock in a second Vectric job.
function MakeGroovedDrawerBottom(width, depth, wall_thickness, groove_depth, fit_allowance, start_point, name)
  local panel_width = width - 2*wall_thickness + 2*groove_depth - fit_allowance
  local panel_depth = depth - 2*wall_thickness + groove_depth - fit_allowance

  local contour = Contour(0.0)
  local bl = start_point
  local br = start_point + panel_width*Vector2D(1,0)
  local tr = br + panel_depth*Vector2D(0,1)
  local tl = bl + panel_depth*Vector2D(0,1)
  contour:AppendPoint(bl)
  contour:LineTo(br)
  contour:LineTo(tr)
  contour:LineTo(tl)
  contour:LineTo(bl)

  local face = Face(contour, {}, {}, name)
  face.cut_with_main = false
  return face
end

-- Make the side faces
function MakeSideFace(width, height, thickness, start_point, dovetail, with_tails, flat_lid, joined_bottom, name)

    local dovetail_markers = {}
    local tablist = {}
  local bottom_margin = thickness
  if not joined_bottom then
    bottom_margin = 0
  end
    local inner_start_point = start_point + Vector2D(thickness, bottom_margin)
    local inner_width  = width - 2*thickness
    local inner_height = height - bottom_margin - (dovetail.open and 0 or thickness)
    -- DisplayMessageBox("inner_width " .. inner_width)

    local unit_x = Vector2D(1,0)
    local unit_y = Vector2D(0,1)

    local inner_blc = inner_start_point
    local inner_brc = inner_start_point + inner_width * unit_x
    local inner_trc = inner_brc + inner_height*unit_y
    local inner_tlc = inner_blc + inner_height*unit_y

    local num_flaps_w = math.floor((0.5*inner_width) / dovetail.min_width )
    local num_flaps_h = math.floor((0.5*inner_height) / dovetail.min_width)

    local tab_space_w = (inner_width - num_flaps_w*dovetail.min_width)/ (num_flaps_w + 1)
    local tab_space_h = (inner_height - num_flaps_h*dovetail.min_width)/ (num_flaps_h + 1)


    -- Create the contour
    local contour = Contour(0.0)
    contour:AppendPoint(inner_start_point)

    -- blc -> brc. Joined bottoms use the original tabs/dovetails; grooved bottoms use a straight lower edge.
  if joined_bottom then
      LineToVector(contour, (tab_space_w+dovetail.fit/2)*unit_x)
      AddMiddleOfLastSpanToList(contour, tablist)
      if (with_tails) then
          AddMaleDoveTailsAlongLine(thickness, dovetail, unit_x, -unit_y, contour,  num_flaps_w, tab_space_w)
      else
          AddFlapsAlongLine(thickness, dovetail.min_width, tab_space_w, unit_x, -unit_y, contour, num_flaps_w, dovetail.fit)
      end
      contour:LineTo(inner_brc)
      AddMiddleOfLastSpanToList(contour, tablist)
  else
    contour:LineTo(inner_brc)
    AddMiddleOfLastSpanToList(contour, tablist)
  end


    -- -- brc -> trc
    LineToVector(contour, (tab_space_h+dovetail.fit/2)*unit_y)
    AddMiddleOfLastSpanToList(contour, tablist)
    if with_tails then
        AddMaleDoveTailsAlongLine(thickness, dovetail, unit_y, unit_x, contour, num_flaps_h, tab_space_h )
    else
        AddFlapsAlongLine(thickness, dovetail.min_width, tab_space_h, unit_y, unit_x, contour, num_flaps_h, dovetail.fit)
    end
    contour:LineTo(inner_trc)
    AddMiddleOfLastSpanToList(contour, tablist)

    -- trc -> tlc (top line so has flaps for lid)
  if dovetail.open then
    LineToVector(contour, -inner_width*unit_x)
    AddMiddleOfLastSpanToList(contour, tablist)
  elseif flat_lid then
    LineToVector(contour, 0.5*thickness*unit_y)
    LineToVector(contour, -inner_width*unit_x)
    AddMiddleOfLastSpanToList(contour, tablist)
    contour:LineTo(inner_tlc)
  else
    LineToVector(contour, -(tab_space_w+dovetail.fit/2)*unit_x)
    AddMiddleOfLastSpanToList(contour, tablist)
    AddFlapsAlongLine(thickness, dovetail.min_width, tab_space_w, -unit_x, unit_y, contour, num_flaps_w, dovetail.fit)
    contour:LineTo(inner_tlc)
    AddMiddleOfLastSpanToList(contour, tablist)
  end

    -- tlc -> blc
    LineToVector(contour, -(tab_space_h+dovetail.fit/2)*unit_y)
    AddMiddleOfLastSpanToList(contour, tablist)
    if (with_tails) then
        AddMaleDoveTailsAlongLine(thickness, dovetail, -unit_y, -unit_x, contour, num_flaps_h, tab_space_h)
    else
        AddFlapsAlongLine(thickness, dovetail.min_width, tab_space_h, -unit_y, -unit_x, contour, num_flaps_h, dovetail.fit)
    end

    contour:LineTo(inner_blc)
    AddMiddleOfLastSpanToList(contour, tablist)

    return Face(contour, dovetail_markers, tablist, name)
end

-- Make an end face
function MakeEndFace(width, height, thickness, start_point, dovetail, with_tails, flat_lid, joined_bottom, name)


    local tablist = {}
    local dovetail_markers = {}
    local unit_x = Vector2D(1,0)
    local unit_y = Vector2D(0,1)
  local bottom_margin = thickness
  if not joined_bottom then
    bottom_margin = 0
  end
    local inner_start_point = start_point + bottom_margin*unit_y
    local inner_width = width - 2*thickness;
    local inner_height  = height - bottom_margin - (dovetail.open and 0 or thickness)


    local inner_blc = inner_start_point
    local inner_brc = inner_start_point + width * unit_x
    local inner_trc = inner_brc + inner_height*unit_y
    local inner_tlc = inner_blc + inner_height*unit_y

    local num_flaps_w = math.floor((0.5*inner_width)/ dovetail.min_width)
    local num_flaps_h = math.floor((0.5*inner_height) / dovetail.min_width)

    local tab_space_w = (inner_width - num_flaps_w*dovetail.min_width) / (num_flaps_w + 1)
    local tab_space_h = (inner_height - num_flaps_h*dovetail.min_width) / (num_flaps_h + 1)

    local contour = Contour(0.0)
    contour:AppendPoint(inner_start_point)

    -- blc --> brc. Joined bottoms use the original tabs/dovetails; grooved bottoms use a straight lower edge.
  if joined_bottom then
      LineToVector(contour, (tab_space_w + thickness + dovetail.fit/2)*unit_x)
      AddMiddleOfLastSpanToList(contour, tablist)
      if (with_tails) then
          AddMaleDoveTailsAlongLine(thickness, dovetail, unit_x, -unit_y, contour, num_flaps_w, tab_space_w)
      else
          AddFlapsAlongLine(thickness, dovetail.min_width, tab_space_w, unit_x, -unit_y, contour, num_flaps_w, dovetail.fit)
      end
      contour:LineTo(inner_brc)
      AddMiddleOfLastSpanToList(contour, tablist)
  else
    contour:LineTo(inner_brc)
    AddMiddleOfLastSpanToList(contour, tablist)
  end

    -- brc --> trc
    LineToVector(contour,  (tab_space_h-dovetail.fit/2)*unit_y)
    AddMiddleOfLastSpanToList(contour, tablist)
    AddFemaleDoveTailsAlongLine(thickness, dovetail, unit_y, -unit_x, contour, num_flaps_h, tab_space_h, dovetail_markers)
    contour:LineTo(inner_trc)
    AddMiddleOfLastSpanToList(contour, tablist)

    -- if the lid is flat then we go up by half thickness and then across
    if dovetail.open then
    LineToVector(contour, -width*unit_x)
    AddMiddleOfLastSpanToList(contour, tablist)
  elseif flat_lid then
        LineToVector(contour, (0.5*thickness) * (unit_y));
        LineToVector(contour, (width)*(-unit_x))
        AddMiddleOfLastSpanToList(contour, tablist)
        contour:LineTo(inner_tlc)
    else
        -- trc -> tlc (top line so has flaps for lid)
        LineToVector(contour, (tab_space_w + thickness + dovetail.fit/2) * (-unit_x))
        AddMiddleOfLastSpanToList(contour, tablist)
        AddFlapsAlongLine(thickness, dovetail.min_width, tab_space_w, -unit_x, unit_y, contour, num_flaps_w, dovetail.fit)
        -- AddMaleDoveTailsAlongLine(thickness, dovetail, -unit_x, unit_y, contour, num_flaps_w, tab_space_w)
        contour:LineTo(inner_tlc)
        AddMiddleOfLastSpanToList(contour, tablist)
    end

    -- tlc -> brc
    LineToVector(contour, ((tab_space_h-dovetail.fit/2)*-unit_y))
    AddMiddleOfLastSpanToList(contour, tablist)
    AddFemaleDoveTailsAlongLine(thickness, dovetail, -unit_y, unit_x, contour, num_flaps_h, tab_space_h, dovetail_markers)
    AddMiddleOfLastSpanToList(contour, tablist)


    return Face(contour, dovetail_markers, tablist, name)
end


function AddFemaleDoveTailsAlongLine(thickness, dovetail, along, out, contour, num_tails, space_dist, markers)
    for i=1,num_tails do
        local start_pos = contour.EndPoint2D
        AddFemaleDoveTail(thickness, dovetail.min_width+dovetail.fit, out, along, contour)
        if (markers) then
            markers[#markers + 1] = MakeLine(start_pos, contour.EndPoint2D)
        end
        LineToVector(contour, (space_dist-(i==num_tails and dovetail.fit/2 or dovetail.fit))*along)
    end
end

-- Add male dovetails along this line
function AddMaleDoveTailsAlongLine(thickness, dovetail, along, out, contour, num_tails, space_dist)
    for i=1,num_tails do
        AddMaleDoveTail(thickness, dovetail.max_width-dovetail.fit, out, along, dovetail.angle, contour)
        LineToVector(contour, (space_dist+(i==num_tails and dovetail.fit/2 or dovetail.fit))*along)
    end

end

function AddFlapsAlongLine(flap_height, flap_width, space_dist, along, out, contour, num_flaps, fit)
    for i=1,num_flaps do
        AddFemaleDoveTail(flap_height, flap_width-fit, out, along, contour)
        LineToVector(contour, (space_dist+(i==num_flaps and fit/2 or fit))*along)
    end
end

function AddMaleDoveTail(thickness, max_dovetail_width, out, along, angle, contour)
    local along_dist  = (thickness/ math.tan(angle))
    local diag_vector = (-along_dist)*along + thickness*out
    LineToVector(contour, diag_vector)
    LineToVector(contour, max_dovetail_width*along)
    local and_back = (-along_dist)*along  - thickness*out
    LineToVector(contour, and_back)
end

-- Extend the end point of the contour by the given vector
function LineToVector(contour, vector)
    local current_pos = contour.EndPoint2D
    contour:LineTo(current_pos + vector)
end


-- Add a flap
function AddFemaleDoveTail(thickness, tab_width, perp_vec, along_vec, contour)
    LineToVector(contour, thickness*perp_vec)
    LineToVector(contour, tab_width*along_vec)
    LineToVector(contour, thickness*(-perp_vec))
end

function MakeLid(width, height, thickness, tab_width, start_point, flat_lid, name, fit)

    local tablist = {}
    local unit_x = Vector2D(1,0)
    local unit_y = Vector2D(0,1)
    local inner_width = width - 2*thickness
    local inner_height = height - 2*thickness

    local inner_start_point = start_point + Vector2D(thickness, thickness)

    -- Get corners of box
    local outer_blc = start_point
    local outer_brc = start_point + width*unit_x
    local outer_trc = start_point + width*unit_x + height* unit_y
    local outer_tlc = start_point + height*unit_y

    -- Get the corners of the box offset by the thickness
    local inner_blc = inner_start_point
    local inner_brc = inner_start_point + inner_width*unit_x
    local inner_trc = inner_start_point + inner_height*unit_y + inner_width*unit_x
    local inner_tlc = inner_start_point + inner_height*unit_y

    local num_flaps_w = math.floor( (0.5*inner_width)/tab_width)
    local num_flaps_h = math.floor( (0.5*inner_height)/tab_width)

    local tab_space_w = (inner_width - num_flaps_w*tab_width) / (num_flaps_w + 1)
    local tab_space_h = (inner_height - num_flaps_h*tab_width) / (num_flaps_h + 1)

    local contour = Contour(0.0)
    if (not flat_lid) then
        contour:AppendPoint(start_point)

        --- blc -> brc
        LineToVector(contour, (thickness + tab_space_w-fit/2)*unit_x)
        AddMiddleOfLastSpanToList(contour, tablist)
        AddFemaleDoveTailsAlongLine(thickness, {min_width=tab_width,fit=fit}, unit_x, unit_y, contour, num_flaps_w, tab_space_w, nil)
        contour:LineTo(outer_brc)
        AddMiddleOfLastSpanToList(contour, tablist)

        -- brc --> trc
        LineToVector(contour, (thickness + tab_space_h-fit/2) * unit_y)
        AddMiddleOfLastSpanToList(contour, tablist)
        AddFemaleDoveTailsAlongLine(thickness, {min_width=tab_width,fit=fit}, unit_y, -unit_x, contour, num_flaps_h, tab_space_h, nil)
        contour:LineTo(outer_trc)
        AddMiddleOfLastSpanToList(contour, tablist)

        -- trc --> tlc
        LineToVector(contour, (thickness + tab_space_w-fit/2)*-unit_x)
        AddMiddleOfLastSpanToList(contour, tablist)
        AddFemaleDoveTailsAlongLine(thickness, {min_width=tab_width,fit=fit}, -unit_x, -unit_y, contour, num_flaps_w, tab_space_w, nil)
        contour:LineTo(outer_tlc)
        AddMiddleOfLastSpanToList(contour, tablist)


        -- tlc --> trc
        LineToVector(contour, (thickness + tab_space_h-fit/2)* -unit_y)
        AddMiddleOfLastSpanToList(contour, tablist)
        AddFemaleDoveTailsAlongLine(thickness, {min_width=tab_width,fit=fit}, -unit_y, unit_x, contour, num_flaps_h, tab_space_h, nil)
        contour:LineTo(outer_blc)
        AddMiddleOfLastSpanToList(contour, tablist)


    else -- No tabs so just create outer profile contour
        contour:AppendPoint(start_point)
        LineToVector(contour, width*unit_x)
        AddMiddleOfLastSpanToList(contour, tablist)
        LineToVector(contour, height*unit_y)
        AddMiddleOfLastSpanToList(contour, tablist)
        LineToVector(contour, -width*unit_x)
        AddMiddleOfLastSpanToList(contour, tablist)
        LineToVector(contour, -height*unit_y)
        AddMiddleOfLastSpanToList(contour, tablist)
    end

    local inner_contour = Contour(0.0)
    inner_contour:AppendPoint(inner_blc)
    inner_contour:LineTo(inner_brc)
    inner_contour:LineTo(inner_trc)
    inner_contour:LineTo(inner_tlc)
    inner_contour:LineTo(inner_blc)

    return Lid(contour, inner_contour, {}, tablist, name)
end

function MakeLine(a,b)
  local c=Contour(0)
  c:AppendPoint(a)
  c:LineTo(b)
  return c
end

function AddMiddleOfLastSpanToList(contour, pt_list)
    local last_span = contour:GetLastSpan()
    pt_list[#pt_list + 1] = last_span.StartPoint2D + 0.5*(last_span.EndPoint2D - last_span.StartPoint2D)
end


function AddTabsToContour(cad_contour, pt_list)
    if (pt_list) then
        for i=1,#pt_list do
            cad_contour:InsertToolpathTabAtPoint(pt_list[i])
        end
    else
        DisplayMessageBox("No tabs to Add")
    end
end


function MakeCadAndAddTabs(contour, tab_list)
    local cad_contour = CreateCadContour(contour)
    AddTabsToContour(cad_contour, tab_list)
    return cad_contour
end

function CalculateRails
    (
    side_rail,   -- contour which represents side of dovetial
    angle,       -- angle
    on_left,     -- if true then we create rails to left of side_rail
    offset,      -- Allowance
    tool,        -- tool used
    start_z,     -- depth start cutting
    cut_z        -- depth finish cutting
    )
  local is_dodgy = false
  if side_rail.StartPoint2D:IsCoincident(Point2D(53, 25), 1) then
    is_dodgy = true
  end
  local side_length = side_rail.Length
  local num_stripes = math.ceil(side_length/ tool.Stepover)
  local stripe_shift = (side_length) / num_stripes
  local horizontal_distance = (math.abs(start_z - cut_z) / math.tan(angle))
  local along_rail = (side_rail.EndPoint2D - side_rail.StartPoint2D):Normalize()
  local contours = {}

  -- The normal vector points along the direction we expect
  local normal_vec = (side_rail.EndPoint2D - side_rail.StartPoint2D):NormalTo()
  normal_vec:Normalize()
  normal_vec = (horizontal_distance)*normal_vec
  if (on_left) then
    normal_vec = -normal_vec
  end

  -- iterate over the stripes getting start and end points
  local contour_group = ContourGroup(true)
  for i = 1, num_stripes do
    local start_pt = Point3D(side_rail.StartPoint2D  + (i - 1)*stripe_shift*along_rail, start_z)
    local end_pt = Point3D(start_pt.x + normal_vec.x, start_pt.y + normal_vec.y, cut_z)
    local contour = MakeLine(start_pt, end_pt)
    contour_group:AddTail(contour)
  end

  return contour_group
end

--[[  -------------- CalculateToolpathContour --------------------------------------------------
|
|  From a list of rails calculate the toolpath contour
|
]]
function CalculateToolpathContour
  (
  rails,        -- a contour group corresponding to one set of rails
  rad_angle,    -- angle in radians
  z_depth,      -- z height of cut depth
  pos_data
  )

  local toolpath_contour = Contour(0.0)

  if rails.IsEmpty then
    return
  end

  -- Add start point at safe z height above start point of first rail
  local start_pt = Point3D(rails:GetHead().StartPoint2D, pos_data.SafeZ)
  local lift_z = rails:GetHead().StartPoint3D.z + pos_data.StartZGap
  toolpath_contour:AppendPoint(start_pt)


  local do_backwards = false
  local contour_pos = rails:GetHeadPosition()
  local rail
  while contour_pos ~= nil do
    rail, contour_pos = rails:GetNext(contour_pos)

    if do_backwards then
      toolpath_contour:LineTo(rail.EndPoint3D)
      toolpath_contour:LineTo(rail.StartPoint3D)
    else
      toolpath_contour:LineTo(rail.StartPoint3D)
      toolpath_contour:LineTo(rail.EndPoint3D)
    end
    do_backwards = not do_backwards
  end

-- lift to safe z
  local current_pos = toolpath_contour.EndPoint2D
  toolpath_contour:LineTo(Point3D(current_pos, pos_data.SafeZ))

  return toolpath_contour
end

--[[  -------------- CalculateSideRails --------------------------------------------------
|
|  Calculate the side rails of our contours
|
]]
function CalculateSideRails
  (
  vectors,    -- vectors for which we hope to construct side rails
  depth,      -- depth of the dovetial
  side_rails, -- side rails
  is_on_left,  -- list indexing whether a given side rail has its dove tail on its right
  tool_diam,
  rad_angle,
  thickness,
  allowance
 )

  for i=1, #vectors do
    local contour = vectors[i]
    local right_contour_normal = contour:GetFirstSpan():StartVector(true):NormalTo()
    local contour_vec = contour:GetFirstSpan():StartVector(true)
    local horizontal_offset = thickness/ math.tan(rad_angle)


    local start_start_point = vectors[i].StartPoint2D
                              - (horizontal_offset + allowance)*contour_vec +
                              0.5*tool_diam*contour_vec
                              + allowance*right_contour_normal

    local start_end_point = start_start_point  - (depth+ 2*allowance)*right_contour_normal
    local start_contour = Contour(0.0)
    start_contour:AppendPoint(start_start_point)
    start_contour:LineTo(start_end_point)
    side_rails[#side_rails + 1] = start_contour
    is_on_left[#is_on_left +1] = false -- the start side rail has its dove tail on its right

    local end_start_point = vectors[i].EndPoint2D
                            - 0.5*tool_diam*contour_vec
                            + (horizontal_offset + allowance)*contour_vec +
                            allowance*right_contour_normal
    local end_end_point = end_start_point - (depth + 2*allowance)*right_contour_normal
    local end_contour = Contour(0.0)
    end_contour:AppendPoint(end_start_point)
    end_contour:LineTo(end_end_point)
    side_rails[#side_rails + 1] = end_contour
    is_on_left[#is_on_left +1] = true -- the end side rail has its dove tail on its left
  end

 end

function CreateDoveTailToolpath(markers, dovetail, tool, allowance, diameter, step, title)

    -- Calculate side rails
    local side_rails = {}
    local is_on_left = {}
    CalculateSideRails(markers,
                       dovetail.depth,
                       side_rails,
                       is_on_left,
                       diameter,
                       dovetail.angle,
                       math.abs(dovetail.cut_z - dovetail.start_z),
                       allowance
                       )

    if (#side_rails == 0 ) then
      DisplayMessageBox("Unable to create dovetails")
      return false
    end

   -- Calculate rails
    local contour_group = ContourGroup(true)
    local pos_data = ToolpathPosData()
    for i=1, #side_rails do

      -- Returns a contour group for this side rail
      local rails = CalculateRails(side_rails[i],
                                     dovetail.angle,
                                     is_on_left[i],
                                     allowance,
                                     {Stepover=step},
                                     dovetail.start_z,
                                     dovetail.cut_z)

       -- Calculate a single contour from this set of rails
      local contour = CalculateToolpathContour(rails,
                                               dovetail.angle,
                                               dovetail.cut_z,
                                               pos_data)

      -- Add the contour to the contour group
      contour_group:AddTail(contour)
    end

    -- object used to pass data on toolpath settings
    local toolpath_options = ExternalToolpathOptions()
    toolpath_options.StartDepth = dovetail.start_z
    toolpath_options.CreatePreview = true

    if (contour_group.IsEmpty) then
      DisplayMessageBox("No dove tails created")
      return false
    end

    local toolpath = ExternalToolpath(
                                      title,
                                      tool,
                                      pos_data,
                                      toolpath_options,
                                      contour_group
                                      )

    if toolpath:Error() then
      return false
    end

    local toolpath_manager = ToolpathManager()
    return toolpath_manager:AddExternalToolpath(toolpath)~=false
end

-- Row format: outside width, depth, height, copies, joint, finger width,
-- joint clearance, bottom, lid, part mask. Dimensions are always job units.
local function split(s,sep)
  local values={}
  for field in (s..sep):gmatch("(.-)"..sep) do values[#values+1]=field end
  return values
end

local function expect(ok,msg)
  if not ok then error(msg,0) end
  return ok
end

local function value(s,name,low,high)
  local n=tonumber(s)
  expect(n and n>=low and n<=high,"Check "..name..". Expected "..low.." to "..high..".")
  return n
end

local function integer(s,name,lo,hi)
  local n=value(s,name,lo,hi)
  expect(n%1==0,name.." must be a whole number.")
  return n
end

-- Single-line numerals in a 2 by 4 grid. Each string is one continuous
-- stroke, using pairs of x,y digits. No installed fonts or V-bit required.
local strokes={
  ["0"]={"0020240400"},
  ["1"]={"031410","0020"},
  ["2"]={"042422020020"},
  ["3"]={"04242000","0222"},
  ["4"]={"040222","2420"},
  ["5"]={"240402222000"},
  ["6"]={"240400202202"},
  ["7"]={"042410"},
  ["8"]={"0020240400","0222"},
  ["9"]={"002024040222"},
  ["+"]={"0222","1113"},
  ["-"]={"0222"}
}
local function clearanceText(amount,metric)
  local decimals=metric and 2 or 3
  for p=decimals,8 do
    local result=string.format("%+."..p.."f",math.abs(amount)<1e-10 and 0 or amount)
    if math.abs(tonumber(result)-amount)<1e-10 then return result end
  end
  error("Use at most eight decimal places for the test offsets.",0)
end

local function lettering(face,dia)
  local text=face.label
  local t=face.wall
  local b=face.contour.BoundingBox2D
  -- Only use the solid grip, reserving extra space at the relieved joint.
  local x1=b.MinX+(face.male and 0 or t)
  local x2=b.MaxX-(face.male and t or 0)
  local width=x2-x1
  local height=b.YLength
  local len=0
  for i=1,#text do
    len=len+(text:sub(i,i)=="." and 0.2 or 2)
    if i>1 then len=len+1.65 end
  end
  local rotate=height>=width
  local long,short=math.max(width,height),math.min(width,height)
  local step=math.min((long-3*dia)/len,(short-3*dia)/4,1.7*dia)
  expect(step>=dia,"Offset "..text.." will not fit legibly. Increase the test height or grip width, or use a smaller end mill.")
  local midX,midY=(x1+x2)/2,(b.MinY+b.MaxY)/2
  local base=-len/2
  local function point(x,y)
    local u,v=(base+x)*step,(y-2)*step
    if rotate then return Point2D(midX-v,midY+u) end
    return Point2D(midX+u,midY+v)
  end
  local paths={}
  for i=1,#text do
    local ch=text:sub(i,i)
    if ch=="." then
      -- A short stroke leaves a round-ended decimal mark without a zero-length span.
      paths[#paths+1]=MakeLine(point(0,0),point(0.2,0))
      base=base+0.2
    else
      for _,line in ipairs(strokes[ch]) do
        local c=Contour(0)
        for k=1,#line,2 do
          local pt=point(tonumber(line:sub(k,k)),tonumber(line:sub(k+1,k+1)))
          if k==1 then c:AppendPoint(pt) else c:LineTo(pt) end
        end
        paths[#paths+1]=c
      end
      base=base+2
    end
    base=base+1.65
  end
  return paths
end


-- Nominal vertices run CCW. At a right turn, replace the corner by one
-- circular dogbone passing just beyond the theoretical sharp vertex.
-- The profile is the physical part boundary. Aspire offsets it ONCE outside.
local function relievedOutline(poly,r,part,offset)
  local pts={}
  local eps=r*1e-6
  local function distance(a,b)
    return math.sqrt((b.x-a.x)^2+(b.y-a.y)^2)
  end
  local function direction(a,b)
    local length=distance(a,b)
    expect(length>eps,"Degenerate edge on "..part)
    return (b.x-a.x)/length,(b.y-a.y)/length
  end
  local function turn(a,b,c)
    local x,y=direction(a,b)
    local u,v=direction(b,c)
    return x*v-y*u,x*u+y*v,x,y,u,v
  end
  local pos=poly:GetHeadPosition()
  while pos do
    local seg
    seg,pos=poly:GetNext(pos)
    local start=seg.StartPoint2D
    if #pts==0 or distance(pts[#pts],start)>eps then pts[#pts+1]=start end
  end
  expect(distance(poly.StartPoint2D,poly.EndPoint2D)<eps,"Open part on "..part)
  if #pts>1 and distance(pts[1],pts[#pts])<eps then table.remove(pts) end
  local vertices={}
  for i,p in ipairs(pts) do
    local cross,dot=turn(pts[(i-2)%#pts+1],p,pts[i%#pts+1])
    if math.abs(cross)>1e-7 or dot<0 then vertices[#vertices+1]=p end
  end
  local n=#vertices
  expect(n>=3,"No closed boundary on "..part)
  local corners={}
  local area=0
  for i,p in ipairs(vertices) do
    local prev,nextPt=vertices[(i-2)%n+1],vertices[i%n+1]
    area=area+p.x*nextPt.y-p.y*nextPt.x
    local cross,dot,x,y,u,v=turn(prev,p,nextPt)
    local c={enter=p,leave=p,trim=0}
    if cross < -1e-7 then
      -- Keep the arc radius above the tool radius, even after CAM compensation.
      local bisector=math.sqrt(2-2*dot)
      local trim=1.15*r*bisector
      c.enter=Point2D(p.x-trim*x,p.y-trim*y)
      c.leave=Point2D(p.x+trim*u,p.y+trim*v)
      c.tip=Point2D(p.x+offset*(x-u)/bisector,p.y+offset*(y-v)/bisector)
      c.trim=trim
    end
    corners[i]=c
  end
  expect(area>0,"Unexpected part direction on "..part)
  local result=Contour(0)
  result:AppendPoint(corners[1].leave)
  for i,c in ipairs(corners) do
    local k=i%n+1
    local nextCorner=corners[k]
    expect(distance(vertices[i],vertices[k])-c.trim-nextCorner.trim>0.1*r,
      "Corner relief overlaps on "..part..". Use a smaller bit or wider joints.")
    result:LineTo(nextCorner.enter)
    if nextCorner.tip then
      result:AppendSpan(ArcSpan(nextCorner.enter,nextCorner.leave,nextCorner.tip))
    end
  end
  return result
end


local function geometry(job,stock,tool,data,settings)
  local cfg=split(settings,",")
  local scale=job.InMM and 25.4 or 1
  local t=stock.Thickness
  expect(t>0,"Set the job's material thickness first.")
  local mode=cfg[1]
  local testing=mode=="test"
  local panels=mode=="panels"
  expect(testing or panels or mode=="batch","Choose an output mode.")
  if panels then
    t=value(cfg[13],"original wall thickness",0.001*scale,100*scale)
  end
  local factor=tool and tool.InMM~=job.InMM and (job.InMM and 25.4 or 1/25.4) or 1
  local dia=panels and 0 or expect(tool,"Select the end mill for this job.").ToolDia*factor
  expect(panels or dia>0,"Select an end mill with a positive diameter.")
  -- Offset is the distance past the corner along its bisector, in sheet units.
  -- Older configurations lack field 17. Keep their previous 4% of radius.
  local offset=0.02*dia
  local setting=(cfg[17] or "Auto"):lower():gsub("^%s+",""):gsub("%s+$","")
  if not panels and setting~="auto" and setting~="" then
    offset=value(setting,"dogbone offset in job units",0,dia/4)
  end
  local gap=value(cfg[2],"part gap",math.max(0.01*scale,2*dia),100*scale)
  local rows=split(data,";")
  expect(#rows<=99,"Use up to 99 different rows per sheet.")
  local units=job.InMM and "mm" or "in"
  local faces,summary={},{}
  local testRow,count,first,step,grip,engraveDepth
  if testing then
    engraveDepth=value(cfg[15] or tostring(0.02*scale),"engraving depth",0.0001*scale,t/4)
    testRow=integer(cfg[7],"source row",1,#rows)
    count=integer(cfg[8],"number of pairs",2,9)
    first=value(cfg[9],"starting clearance",-t/4,t/4)
    step=value(cfg[10],"clearance increment",0.00001*scale,t/4)
    grip=value(cfg[11],"grip width",math.max(t*2,4*dia),job.Width)
  end
  local function put(face,group,dt)
    expect(#faces<600,"Limit each sheet to 600 parts.")
    face.group=group
    face.dt=dt
    faces[#faces+1]=face
    return face
  end
  local function pitch(length,d,extra,name)
    local n=math.floor(0.5*length/d.min_width)
    expect(n>=1 and n<=200,name.." needs 1 to 200 joints. Adjust the joint width or part size.")
    local space=(length-n*d.min_width)/(n+1)
    expect(d.min_width-math.abs(d.fit)>dia and space-extra-math.abs(d.fit)>dia,
        name.." has too little cutter clearance. Increase joint width, reduce clearance or choose a smaller cutter.")
    return n,space
  end
  for i,line in ipairs(rows) do
    local f=split(line,",")
    local joined=f[8]=="joined"
    local dt=f[5]=="dove"
    local tag="Row "..i
    if (not testing or i==testRow) and (not panels or not joined) then
      local qty=integer(f[4],tag.." quantity",1,100)
      local w=value(f[1],tag.." width",2*t+0.001*scale,1000*scale)
      local z=value(f[2],tag.." depth",2*t+0.001*scale,1000*scale)
      local h=value(f[3],tag.." height",t+0.001*scale,1000*scale)
      local flat=f[9]~="tabs"
      local open=f[9]=="open"
      local span=h-(joined and t or 0)-(open and 0 or t)
      local j=value(f[6],tag.." joint width",0.01*scale,100*scale)
      local d={min_width=j,angle=math.rad(60),depth=t,open=open}
      d.max_width=j+2*t/math.tan(d.angle)
      local extra=dt and d.max_width-j or 0
      local mask=f[10] or "111111"
      local function enabled(k) return mask:sub(k,k)=="1" end
      local origin=Point2D(0,0)
      local bh,off,dep,slop
      if not joined and not testing then
        bh=value(cfg[3],"bottom thickness",0.001*scale,100*scale)
        off=value(cfg[4],"groove height",0,h)
        dep=value(cfg[5],"groove depth",0.001*scale,100*scale)
        slop=value(cfg[6],"bottom fit",0,dep)
        expect(slop<dep and off+bh+slop<h,tag.." groove or bottom fit exceeds the available space.")
        expect(dep<t,"Groove depth must be less than the wall thickness.")
      end
      if testing then
        for k=1,count do
          d.fit=(first+(k-1)*step)/2
          local label=clearanceText(2*d.fit,job.InMM)
          local group=string.format("Test %02d   %s %s",k,label,units)
          expect(math.abs(2*d.fit)<=math.min(t/4,j/4),group.." exceeds the test range. Reduce the start or step.")
          local n,space=pitch(span,d,extra,group)
          -- One actual wall edge on each piece. Square ends leave stock for workholding.
          local x,y=Vector2D(1,0),Vector2D(0,1)
          local base=joined and t or 0
          local top=span+base+(open and 0 or (flat and t/2 or t))
          local male,female=Contour(0),Contour(0)
          local mt,ft,markers={},{},{}
          male:AppendPoint(origin)
          male:LineTo(Point2D(grip,0))
          AddMiddleOfLastSpanToList(male,mt)
          male:LineTo(Point2D(grip,base+space+d.fit/2))
          if dt then AddMaleDoveTailsAlongLine(t,d,y,x,male,n,space)
          else AddFlapsAlongLine(t,j,space,y,x,male,n,d.fit) end
          if top>base+span then male:LineTo(Point2D(grip,top)) end
          male:LineTo(Point2D(0,top))
          AddMiddleOfLastSpanToList(male,mt)
          male:LineTo(origin)
          AddMiddleOfLastSpanToList(male,mt)
          female:AppendPoint(origin)
          female:LineTo(Point2D(grip+t,0))
          AddMiddleOfLastSpanToList(female,ft)
          female:LineTo(Point2D(grip+t,top))
          AddMiddleOfLastSpanToList(female,ft)
          female:LineTo(Point2D(0,top))
          AddMiddleOfLastSpanToList(female,ft)
          female:LineTo(Point2D(0,base+span-space+d.fit/2))
          AddFemaleDoveTailsAlongLine(t,d,-y,x,female,n,space,markers)
          if base>0 then female:LineTo(origin) end
          local m=put(Face(male,{},mt,"Tabs"),group,dt)
          local s=put(Face(female,markers,ft,"Sockets"),group,dt)
          m.test=k
          s.test=k
          m.male=true
          for _,piece in ipairs({m,s}) do
            piece.wall=t
            piece.label=label
            piece.engraveDepth=engraveDepth
          end
          summary[#summary+1]=group
        end
      else
        d.fit=value(f[7],tag.." total joint clearance",-math.min(t,j)/4,math.min(t,j)/4)/2
        if not panels then
          pitch(span,d,extra,tag.." vertical edge")
          if joined or not flat then
            pitch(w-2*t,d,joined and extra or 0,tag.." width")
            pitch(z-2*t,d,joined and extra or 0,tag.." depth")
          end
        end
        local prior=#faces
        for copy=1,qty do
          local group=string.format("Row %02d - Box %02d",i,copy)
          if panels then
            if enabled(5) then put(MakeGroovedDrawerBottom(w,z,t,dep,slop,origin,"Panel"),group,false) end
          else
            for side=1,4 do
              if enabled(side) then
                local width=side<=2 and w or z
                local make=side<=2 and MakeSideFace or MakeEndFace
                local part=put(make(width,h,t,origin,d,dt,flat,joined,({"Front","Back","Left","Right"})[side]),group,dt)
                if not joined and side~=2 then
                  part.feature_contours[1]=MakeDrawerBottomDado(width,t,off,bh+slop)
                end
              end
            end
            if enabled(5) then
              if joined then put(MakeBottomFaceContour(w,z,t,origin,d,dt,"Joined bottom"),group,dt)
              elseif cfg[12]=="all" then put(MakeGroovedDrawerBottom(w,z,t,dep,slop,origin,"Panel"),group,false) end
            end
            if not open and enabled(6) then
              local lid=put(MakeLid(w,z,t,j,origin,flat,"Lid",d.fit),group,false)
              lid.rebate=flat
            end
          end
        end
        if not panels then expect(#faces>prior,tag.." has no parts enabled for this output.") end
        if #faces>prior then summary[#summary+1]=tag.."   "..qty.." boxes   /   "..(#faces-prior).." parts" end
      end
    end
  end
  expect(#faces>0,"No parts selected. Panels need a grooved bottom with Bottom checked.")
  -- Stable height ordering reduces unused space while keeping matched test halves together.
  for n,f in ipairs(faces) do f.order=n end
  if not testing then table.sort(faces,function(a,b)
    local ah,bh=a.contour.BoundingBox2D.YLength,b.contour.BoundingBox2D.YLength
    if ah==bh then return a.order<b.order end
    return ah>bh
  end) end
  local x,y,band=gap,gap,0
  for i,f in ipairs(faces) do
    local box=f.contour.BoundingBox2D
    local width,height=box.XLength,box.YLength
    local required=f.male and (width+gap+faces[i+1].contour.BoundingBox2D.XLength) or width
    if x+required+gap>job.Width+1e-7 then x,y,band=gap,y+band+gap,0 end
    expect(x+required+gap<=job.Width+1e-7 and y+height+gap<=job.Height+1e-7,
      f.group.." does not fit on this sheet. Reduce the batch or test count, or enlarge the sheet.")
    f.x,f.y=job.MinX+x,job.MinY+y
    TransformFace(f,TranslationMatrix2D(Vector2D(f.x-box.MinX,f.y-box.MinY)))
    if f.cut_with_main then f.outline=relievedOutline(f.contour,dia/2,f.group.." "..f.name,offset) end
    if f.test then f.letters=lettering(f,dia) end
    x,band=x+width+gap,math.max(band,height)
  end
  if #summary>12 then
    local n=#summary-12
    for k=#summary,13,-1 do summary[k]=nil end
    summary[13]="Plus "..n.." additional rows."
  end
  if not panels then
    table.insert(summary,1,string.format("Dogbone offset   %.7g %s past corner",offset,units))
  end
  return faces,table.concat(summary,"\n"),dia,mode
end


local function toolpaths(manager)
  local all={}
  local pos=manager:GetHeadPosition()
  while pos do
    local path
    path,pos=manager:GetNext(pos)
    all[luaUUID(path.Id):AsString()]=path
  end
  return all
end

local function selectOnly(selection,items)
  selection:Clear()
  for _,obj in ipairs(items) do selection:Add(obj,true,true) end
  selection:GroupSelectionFinished()
end

local function output(job,stock,tool,faces,dia,mode,automatic)
  local scale=job.InMM and 25.4 or 1
  local manager=ToolpathManager()
  local before=toolpaths(manager)
  local selection=job.Selection
  local labels={}
  local previous,added,cut,pockets,markers={},{},{},{},{}
  local pos=selection:GetHeadPosition()
  while pos do
    local item
    item,pos=selection:GetNext(pos)
    previous[#previous+1]=item
  end
  local prefix="Box V2 - "..(mode=="test" and "Test" or mode=="panels" and "Panels" or "Batch")
  local function add(layerName,obj)
    local layer=job.LayerManager:GetLayerWithName(prefix.." - "..layerName)
    layer:AddObject(obj,false)
    added[#added+1]={layer,obj}
    return obj
  end
  local function draw()
    for _,f in ipairs(faces) do
      if not f.cut_with_main then
        add("Bottom panels",CreateCadContour(f.contour:Clone()))
      else
        local outline=MakeCadAndAddTabs(f.outline:Clone(),f.tabs)
        local role=(f.test and f.group or f.group:sub(1,6)).." - "..f.name
        cut[#cut+1]=add("OUTSIDE - "..role,outline)
        if f.dt then
          for _,m in ipairs(f.dovetail_list) do markers[#markers+1]=m end
        end
        if f.rebate then
          pockets[#pockets+1]=add("Lid rebate",CreateCadContour(f.inner_contour:Clone()))
          pockets[#pockets+1]=add("Lid rebate",CreateCadContour(f.contour:Clone()))
        end
        for _,groove in ipairs(f.feature_contours) do
          add("Drawer Bottom Dados",CreateCadContour(groove:Clone()))
        end
        if f.test then
          for _,line in ipairs(f.letters) do
            labels[#labels+1]=add("Offsets - engrave ON",CreateCadContour(line:Clone()))
          end
        end
      end
    end
    if not automatic or #cut==0 then return end
    if #labels>0 then
      selectOnly(selection,labels)
      local marks=ProfileParameterData()
      marks.StartDepth=0
      marks.CutDepth=faces[1].engraveDepth
      marks.ProfileSide=ProfileParameterData.PROFILE_ON
      marks.Allowance=0
      marks.UseTabs=false
      local ramp=RampingData()
      ramp.DoRamping=false
      local leads=LeadInOutData()
      leads.DoLeadIn=false
      leads.DoLeadOut=false
      expect(manager:CreateProfilingToolpath(prefix.." - 01 Engrave offsets",tool,marks,ramp,leads,ToolpathPosData(),GeometrySelector(),true,true),"Could not create offset engraving toolpath.")
    end
    if #pockets>0 then
      selectOnly(selection,pockets)
      local params=PocketParameterData()
      params.StartDepth=0
      params.CutDepth=stock.Thickness/2
      params.Allowance=0
      params.UseAreaClearTool=false
      expect(manager:CreatePocketingToolpath(prefix.." - Lid rebates",tool,nil,params,ToolpathPosData(),GeometrySelector(),true,true),"Lid pocket creation failed.")
    end
    if #markers>0 then
      local d={angle=math.rad(60),depth=stock.Thickness,start_z=stock:CalcAbsoluteZFromDepth(0),
        cut_z=stock:CalcAbsoluteZFromDepth(stock.Thickness)}
      local step=tool.Stepover*dia/tool.ToolDia
      expect(step>0 and step<=dia,"Check the end mill stepover.")
      expect(CreateDoveTailToolpath(markers,d,tool,0,dia,step,prefix.." - Dovetails"),"Dovetail toolpath creation failed.")
    end
    selectOnly(selection,cut)
    local pd=ProfileParameterData()
    pd.StartDepth=0
    pd.CutDepth=stock.Thickness
    pd.ProfileSide=ProfileParameterData.PROFILE_OUTSIDE
    pd.CornerSharpen=false
    pd.Allowance=0
    pd.UseTabs=true
    pd.TabThickness=math.min(stock.Thickness/4,0.25*scale)
    pd.TabLength=math.min(0.35*scale,dia*1.25)
    local ramp=RampingData()
    ramp.DoRamping=false
    expect(manager:CreateProfilingToolpath(prefix.." - Cut out",tool,pd,ramp,LeadInOutData(),ToolpathPosData(),GeometrySelector(),true,true),"Cutout creation failed.")
  end
  local ok,err=pcall(draw)
  selectOnly(selection,previous)
  if not ok then
    for id,path in pairs(toolpaths(manager)) do
      if not before[id] then manager:DeleteToolpath(path) end
    end
    for i=#added,1,-1 do added[i][1]:RemoveObject(added[i][2]) end
  end
  job:Refresh2DView()
  if not ok then error(tostring(err),0) end
end

function main(script_path)
  local job=VectricJob()
  if not job.Exists then DisplayMessageBox("Open an empty material sheet first.") return false end
  local stock=MaterialBlock()
  local registry=Registry("Modified Box Creator V2")
  local units=job.InMM and "mm" or "in"
  local data=registry:GetString(units.."Batch",job.InMM and
    "400,450,150,1,square,16,0,groove,open,111111" or "16,18,6,1,square,0.625,0,groove,open,111111")
  local settings=registry:GetString(units.."Config",job.InMM and
    "batch,15,6,12,5,0.2,1,5,0,0.05,50,walls,12,vectors" or
    "batch,0.625,0.25,0.5,0.2,0.008,1,5,0,0.002,2,walls,0.5,vectors")
  local toolname=registry:GetString("Cutter","")
  local has_id,tool_id=pcall(function() return ToolDBId("ModifiedBoxCreatorV2","Cutter") end)
  while true do
    local dialog=HTML_Dialog(false,"file:"..script_path.."\\Batch.htm",1000,750,"Modified Box Creator V2")
    dialog:AddTextField("batch",data)
    dialog:AddTextField("settings",settings)
    dialog:AddLabelField("units",units)
    dialog:AddLabelField("stock",string.format("%.5g",stock.Thickness))
    dialog:AddLabelField("toolName","Select a cutter")
    -- Aspire 12 requires a database ID. Older versions accept a tool name.
    local uses_id=has_id and pcall(function() dialog:AddToolPicker("cutter","toolName",tool_id) end)
    if not uses_id then dialog:AddToolPicker("cutter","toolName",toolname) end
    dialog:AddToolPickerValidToolType("cutter",Tool.END_MILL)
    if not dialog:ShowDialog() then return false end
    data=dialog:GetTextField("batch")
    settings=dialog:GetTextField("settings")
    local tool=dialog:GetTool("cutter")
    if tool then toolname=tool.Name end
    local ok,faces,report,dia,mode=pcall(geometry,job,stock,tool,data,settings)
    if ok then
      local config=split(settings,",")
      local auto=(mode=="test" and config[16]=="auto") or (mode=="batch" and config[14]=="auto")
      local success,message=pcall(output,job,stock,tool,faces,dia,mode,auto)
      if not success then DisplayMessageBox(tostring(message)) return false end
      registry:SetString(units.."Batch",data)
      local remembered=split(settings,",")
      if mode~="panels" then remembered[13]=string.format("%.9g",stock.Thickness) end
      registry:SetString(units.."Config",table.concat(remembered,","))
      if uses_id and tool then
        pcall(function() tool_id:SaveDefaults("ModifiedBoxCreatorV2","Cutter") end)
      end
      registry:SetString("Cutter",toolname)
      local note=mode=="test" and "Both halves show the total fit clearance in "..units..". Engrave before cutout. Dry-fit at 90 degrees and apply the best pair in Configure / Test." or
        mode=="panels" and "Bottom panel outlines only. Verify the panel stock and create outside profiles." or
        "Grooves and thin bottom panels are vectors only. Use the correct stock and groove depth. Machine grooves before cutout."
      if mode=="test" and not auto then
        note=note.."\nSelect Engrave + cut out for automatic offset engraving."
      end
      if mode~="panels" then
        note=note..(auto and "\nPreview every toolpath and check holding tabs before cutting." or "\nVectors only. Profile OUTSIDE the relieved outlines once. Engrave ON offset lettering. Dovetail sockets require the automatic toolpaths.")
      end
      DisplayMessageBox(#faces.." parts on this sheet\n"..report.."\n\n"..note)
      return true
    end
    DisplayMessageBox(tostring(faces))
  end
end
