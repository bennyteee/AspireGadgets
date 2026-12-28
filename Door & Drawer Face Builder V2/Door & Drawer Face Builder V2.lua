-- VECTRIC LUA SCRIPT
-- Door & Drawer Face Builder V2
require "strict"

local function positive(s)
  local n = tonumber(s)
  return n and n > 0 and n < math.huge and n
end

local function split(s, sep)
  local parts = {}
  for part in (s .. sep):gmatch("(.-)" .. sep) do
    parts[#parts + 1] = part
  end
  return parts
end

local function plan(job, data, gap)
  if not positive(gap) then return nil, "Enter a positive layout gap." end
  gap = tonumber(gap)
  local result = {}
  local x, y, shelf = gap, gap, 0
  for i, row in ipairs(split(data, ";")) do
    local f = split(row, ",")
    local w, h, qty = positive(f[1]), positive(f[2]), positive(f[3])
    local prefix = "Row " .. i .. ": "
    if not w or not h or not qty or qty ~= math.floor(qty) then
      return nil, prefix .. "Enter positive dimensions and a whole quantity."
    end
    local holes = {}
    if f[4] ~= "none" then
      local r = positive(f[5])
      if not r then return nil, prefix .. "Enter a positive hole diameter." end
      r = r / 2
      local cx, cy = w / 2, h / 2
      if f[7] == "custom" then cx, cy = positive(f[8]), positive(f[9]) end
      if not cx or not cy then return nil, prefix .. "Enter the pull center from the left and bottom edges." end
      local dx, dy = 0, 0
      if f[4] == "horizontal" or f[4] == "vertical" then
        local spacing = positive(f[6])
        if not spacing or spacing <= 2*r then return nil, prefix .. "Hole spacing must exceed the diameter." end
        if f[4] == "horizontal" then dx = spacing / 2 else dy = spacing / 2 end
      elseif f[4] ~= "single" then return nil, prefix .. "Select a pull type." end
      if cx-dx-r <= 0 or cx+dx+r >= w or cy-dy-r <= 0 or cy+dy+r >= h then
        return nil, prefix .. "A pull hole touches or crosses the face edge."
      end
      holes[1] = {cx-dx, cy-dy, r}
      if dx+dy > 0 then holes[2] = {cx+dx, cy+dy, r} end
    end
    if w + 2*gap > job.Width then return nil, prefix .. "Face is wider than the available sheet." end
    for copy = 1, qty*(f[11]=="pair" and 2 or 1) do
      if x+w+gap > job.Width then x, y, shelf = gap, y+shelf+gap, 0 end
      if y+h+gap > job.Height then return nil, prefix .. "Batch exceeds this sheet in table order." end
      local mirror=f[11]=="pair" and copy%2==0
      local pulls={}
      for _,p in ipairs(holes) do pulls[#pulls+1]={mirror and w-p[1] or p[1],p[2],p[3]} end
      result[#result+1] = {right=mirror or f[11]=="right",x=job.MinX+x, y=job.MinY+y, w=w, h=h, holes=pulls, bead=f[10]=="bead", shaker=f[10]=="shaker", row=i}
      x, shelf = x+w+gap, math.max(shelf,h)
    end
  end
  return result
end


local roles = {"clear", "finish", "vee"}
local section = "Door & Drawer Face Builder V2"

local function diameter(tool,job)
  if tool.InMM == job.InMM then return tool.ToolDia end
  if job.InMM then return tool.ToolDia * 25.4 end
  return tool.ToolDia / 25.4
end

-- A sharp V has radius depth*tan(angle/2). At extra radius u, keep
-- the cone tangent to the wall and to the offset-wide corner blend:
-- (offset-v)^2 = (offset+u)^2 - (offset-u)^2. Stop when v=u.
local function cornerSettings(s,fields,angle,toolDiameter,scale)
  if fields.cornerMode=="Standard" then return true end
  if fields.cornerMode=="Native" then
    -- A sharp rectangular ring can reach 4-2*sqrt(2) times the
    -- straight radius, subject to the recess floor.
    local radius=math.min(s.depth*math.tan(math.rad(angle/2)),s.offset*(4-2*math.sqrt(2)))
    if 2*radius>toolDiameter+1e-9 then
      return nil,"Native corners exceed the V-bit diameter. Choose a larger bit or Standard."
    end
    s.native=true
    return true
  end
  if fields.cornerMode~="Enhanced" then return nil,"Choose a Shaker corner mode." end
  local trim=tonumber(fields.cornerTrim)
  local tick=0.001*scale
  if not trim or trim<0 or trim>=s.offset or
      math.abs(trim/tick-math.floor(trim/tick+0.5))>1e-6 then
    return nil,"Use nonnegative corner compensation in steps of "..tick..
      " below the chamfer offset, or choose Standard."
  end
  s.trim=trim
  s.slope=math.tan(math.rad(angle/2))
  s.extra=math.max(0,math.min(s.depth*s.slope-s.offset,
    s.offset*(3-2*math.sqrt(2))))
  if 2*(s.offset+s.extra)>toolDiameter+1e-9 then
    return nil,"Enhanced corners exceed the V-bit diameter. Choose a larger bit or Standard."
  end
  return true
end

-- Coordinates relative to the pocket walls, positive inward. Walk down
-- the left wall first, matching the existing inside climb profile.
local function traceShaker(f,s,emit)
  local l,b=f.x+s.stile,f.y+s.rail
  local r,t=f.x+f.w-s.stile,f.y+f.h-s.rail
  local a,k=s.offset,s.slope
  local curve={}
  for _,fraction in ipairs({0,0.125,0.25,0.5,1}) do
    local u=s.extra*fraction
    curve[#curve+1]={u,math.max(u,a-2*math.sqrt(a*u)),(a+u)/k}
    if s.extra==0 then break end
  end
  local function corner(x,y,sx,sy,vertical)
    local function move(u,v,d)
      if not vertical then u,v=v,u end
      emit(x+sx*u,y+sy*v,d)
    end
    for _,p in ipairs(curve) do move(p[1],p[2],p[3]) end
    local u=s.extra
    local depth=(a+u)/k
    if curve[#curve][2]>u+1e-10 then move(u,u,depth) end
    -- Stop short on the same diagonal, then lift clear of the face.
    local endAt=s.trim-a
    move(endAt,endAt,s.trim/k)
    if s.trim>0 then
      move(endAt,endAt,0)
      move(endAt,endAt,s.trim/k)
    end
    move(u,u,depth)
    for i=#curve,1,-1 do
      local p=curve[i]
      if i<#curve or p[2]>u+1e-10 then move(p[2],p[1],p[3]) end
    end
  end
  emit(l,(b+t)/2,s.chamferDepth)
  corner(l,b,1,1,true)
  corner(r,b,-1,1,false)
  corner(r,t,-1,-1,true)
  corner(l,t,1,-1,false)
  emit(l,(b+t)/2,s.chamferDepth)
end

local function enhancedShaker(manager,position,faces,s,tool,job)
  local block=MaterialBlock()
  local group=ContourGroup(true)
  local step=assert(positive(tool.Stepdown),"Check V-bit pass depth.")*diameter(tool,job)/tool.ToolDia
  local deepest=(s.offset+s.extra)/s.slope
  local passes=math.ceil(deepest/step-1e-10)
  assert(passes>=1 and passes<=1000,"Check V-bit pass depth.")
  assert(position.SafeZGap>0,"Set a positive safe Z gap.")
  for _,f in ipairs(faces) do
    if f.shaker then
      for pass=1,passes do
        local c=Contour(0)
        local first=true
        local lastX,lastY,lastZ
        local limit=pass==passes and deepest or pass*step
        traceShaker(f,s,function(x,y,d)
          local depth=math.min(d,limit)
          assert(depth>=0 and depth<=s.depth+1e-9,"Invalid Shaker depth.")
          local z=block:CalcAbsoluteZ(-depth)
          if first then
            c:AppendPoint(Point3D(x,y,z))
            first=false
          elseif x~=lastX or y~=lastY or z~=lastZ then
            c:LineTo(Point3D(x,y,z))
          end
          lastX,lastY,lastZ=x,y,z
        end)
        group:AddTail(c)
      end
    end
  end
  local opts=ExternalToolpathOptions()
  opts.StartDepth=0
  opts.CreatePreview=true
  local path=ExternalToolpath((s.test and "TEST " or "").."03 Shaker inside chamfer - Enhanced Custom"..(s.rebuild and " (rebuilt)" or ""),tool,position,opts,group)
  assert(path and not path:Error() and manager:AddExternalToolpath(path),
    "Enhanced chamfer failed. Check tool and job settings or choose Standard.")
end


local function shakerSettings(job,faces,fields,tools)
  local s = {}
  for _,face in ipairs(faces) do
    if face.bead or face.shaker then
      local prefix="Row "..face.row..": "
      for _,key in ipairs({"rail","stile","depth"}) do
        s[key] = positive(fields[key])
        if not s[key] then return nil,"Enter a positive panel "..key.."." end
      end
      for _,role in ipairs(roles) do
        if not tools[role] then return nil,"Select the "..role.." tool from the database." end
      end
      local clear = diameter(tools.clear,job)
      if clear <= diameter(tools.finish,job) then return nil,"Choose a clearance tool larger than the finishing end mill." end
      s.bigRadius=clear/2
      s.fineRadius=diameter(tools.finish,job)/2
      s.step=math.min(s.fineRadius,tools.finish.Stepover*diameter(tools.finish,job)/tools.finish.ToolDia)
      local angle=tonumber(tools.vee.VBit_Angle)
      if not (angle and angle>0 and angle<180 and s.step>0) then return nil,"Check the V-bit angle and finishing tool stepover." end
      if s.depth >= MaterialBlock().Thickness then return nil,"Recess depth must be less than the material thickness." end
      local span=math.min(face.w-2*s.stile,face.h-2*s.rail)
      if span<=clear then return nil,prefix.."Panel too small for the clearance cutter." end
      if face.bead then
        for _,key in ipairs({"trimWidth","pitch","pairGap","vDepth"}) do
          s[key]=positive(fields[key])
          if not s[key] then return nil,"Enter a positive "..key.."." end
        end
        local radius=s.vDepth*math.tan(math.rad(angle/2))
        if s.depth+s.vDepth>=MaterialBlock().Thickness or 2*radius>diameter(tools.vee,job) then
          return nil,"Reduce recess plus groove depth or check V-bit diameter."
        end
        if 2*radius>=math.min(s.pairGap,s.pitch-s.pairGap,s.trimWidth) then
          return nil,"Grooves overlap or exceed trim coverage. Check pitch, pair spacing, depth and trim width."
        end
        -- Keep the cutter body clear of the uncut rails, even with a wide V-bit.
        local wall=math.max(s.fineRadius,diameter(tools.vee,job)/2)
        if s.trimWidth<=wall+radius then
          return nil,prefix.."Use wider trim or a smaller cutter to clear the pocket walls."
        end
        s.stop=math.max(s.trimWidth/2,(wall+s.trimWidth-radius)/2)
        local w=face.w-2*(s.stile+s.trimWidth)
        local h=face.h-2*(s.rail+s.trimWidth)
        if w<=s.pairGap+2*radius or h<=0 then return nil,prefix.."No room for beadboard inside trim." end
        -- Center the pattern, keeping at least half a pitch to each pair center.
        face.count=math.max(1,math.floor(w/s.pitch+1e-9))
        if face.count>2000 then return nil,prefix.."Check pitch and job units." end
        for _,hole in ipairs(face.holes) do
          local dx=math.min(hole[1],face.w-hole[1])-s.stile
          local dy=math.min(hole[2],face.h-hole[2])-s.rail
          if math.min(dx,dy)>=-hole[3] and math.min(dx,dy)<=s.trimWidth+hole[3] then
            return nil,prefix.."Pull hole crosses moulding. Move the pull or change the setback."
          end
        end
      else
        s.offset=positive(fields.offset)
        if not s.offset then return nil,"Enter a positive Shaker chamfer offset." end
        s.chamferDepth=s.offset/math.tan(math.rad(angle/2))
        if s.chamferDepth>s.depth+1e-9 or 2*s.offset>diameter(tools.vee,job) then
          return nil,"The chamfer exceeds the recess depth or V-bit diameter. Reduce the chamfer offset."
        end
        if s.offset >= math.min(s.rail,s.stile) then return nil,"Chamfer reaches the outer edge. Reduce its offset." end
        local ok,why=cornerSettings(s,fields,angle,diameter(tools.vee,job),job.InMM and 25.4 or 1)
        if not ok then return nil,prefix..why end
        if span<=2*s.offset then return nil,prefix.."Panel too small for chamfer." end
      end
    end
  end
  return s
end

-- Test blanks share the production planners. Only the frame width and
-- layout are synthetic. Keep the current batch and its hardware untouched.
local function testPlan(job,mode,fields,tools)
  local shaker=mode=="shaker" or mode=="both"
  local bead=mode=="bead" or mode=="both"
  assert(shaker or bead,"Choose a test style.")
  local u=job.InMM and 25.4 or 1
  local margin=0.375*u
  local copy={}
  for k,v in pairs(fields) do copy[k]=v end
  copy.rail,copy.stile=margin,margin
  local h,w=4*u,6*u
  if bead then
    local trim=assert(positive(fields.trimWidth),"Enter a positive trim width.")
    local pitch=assert(positive(fields.pitch),"Enter a positive bead pitch.")
    w=math.max(w,2*(margin+trim+pitch))
    h=math.max(h,2*(margin+trim)+2*u)
  end
  local sw=4*u
  local width=(shaker and sw or 0)+(bead and w or 0)
  local height=bead and h or 4*u
  local stack=mode=="both" and width>job.Width+1e-8
  if stack then width,height=w,h+4*u end
  if width>job.Width+1e-8 or height>job.Height+1e-8 then
    local units=job.InMM and " mm" or " in"
    local size=string.format("%.5g x %.5g",width,height)
    if stack then size=size.." or "..string.format("%.5g x %.5g",w+sw,h) end
    error("Test needs "..size..units..". Use a larger blank or test one style.",0)
  end
  local faces={}
  local function sample(x,y,bw,bh,isShaker)
    faces[#faces+1]={row=#faces+1,x=job.MinX+x,y=job.MinY+y,w=bw,h=bh,
      shaker=isShaker,bead=not isShaker,holes={}}
  end
  if shaker then sample(0,0,sw,4*u,true) end
  if bead then sample(shaker and not stack and sw or 0,stack and 4*u or 0,w,h,false) end
  local s,msg=shakerSettings(job,faces,copy,tools)
  if not s then error(msg,0) end
  s.test=true
  return faces,s,{},nil,""
end



-- Offset the layout area, never the Aspire work coordinate system.
local function layoutArea(job,dx,dy)
  local x,y=tonumber(dx),tonumber(dy)
  assert(x and y and x>=0 and y>=0 and x<job.Width and y<job.Height,
    "Enter nonnegative layout offsets smaller than the sheet.")
  return {MinX=job.MinX+x,MinY=job.MinY+y,Width=job.Width-x,Height=job.Height-y,InMM=job.InMM}
end

local function rectangleBounds(c)
  local message="Select closed, axis-aligned four-line Shaker rectangles."
  assert(c and not c.IsOpen,message)
  local pos=c:GetHeadPosition()
  local left,bottom,right,top=math.huge,math.huge,-math.huge,-math.huge
  local n,previous=0,nil
  while pos do
    local span
    span,pos=c:GetNext(pos)
    assert(span.IsLineType,message)
    local a,b=span.StartPoint2D,span.EndPoint2D
    local vertical=math.abs(a.X-b.X)<1e-7
    local horizontal=math.abs(a.Y-b.Y)<1e-7
    assert(vertical~=horizontal and vertical~=previous,message)
    previous=vertical
    n=n+1
    left,bottom=math.min(left,a.X),math.min(bottom,a.Y)
    right,top=math.max(right,a.X),math.max(top,a.Y)
  end
  assert(n==4,message)
  return left,bottom,right,top
end

-- Rebuild only the external moves. Never delete an existing path that
-- may cover other parts. Require a single source layer to avoid duplicates.
local function movedShaker(job,fields,tools)
  local tool=assert(tools.vee,"Select the V-bit.")
  local angle=tonumber(tool.VBit_Angle)
  assert(angle and angle>0 and angle<180,"Check the V-bit angle.")
  local s={rail=0,stile=0,rebuild=true,offset=positive(fields.offset),depth=positive(fields.depth)}
  assert(fields.cornerMode=="Enhanced","Choose Enhanced Custom to rebuild a moved chamfer.")
  assert(s.offset and s.depth and s.depth<MaterialBlock().Thickness,"Check chamfer offset and recess depth.")
  s.chamferDepth=s.offset/math.tan(math.rad(angle/2))
  assert(s.chamferDepth<=s.depth+1e-9,"Chamfer exceeds the recess depth.")
  local ok,msg=cornerSettings(s,fields,angle,diameter(tool,job),job.InMM and 25.4 or 1)
  assert(ok,msg)
  local faces,source={},nil
  local selection=job.Selection
  local pos=selection:GetHeadPosition()
  local hint="Select only the moved rectangles on one Shaker Pocket or Shaker Chamfer layer."
  assert(pos,hint)
  while pos do
    local obj
    obj,pos=selection:GetNext(pos)
    local layer=job.LayerManager:GetLayerWithId(obj.RawLayerId)
    local name=layer and layer.Name
    assert(name and (not source or source==name),hint)
    source=name
    s.test=name:find("^DFB V2 TEST %- ")~=nil
    local prefix=s.test and "DFB V2 TEST - " or "DFB V2 - "
    local pocket=name==prefix.."Shaker Pocket"
    assert(pocket or name==prefix.."Shaker Chamfer",hint)
    local l,b,r,t=rectangleBounds(obj:GetContour())
    local a=s.offset
    if not pocket then l,b,r,t=l+a,b+a,r-a,t-a end
    assert(math.min(r-l,t-b)>2*a,"Selected rectangle is too small for this chamfer.")
    assert(l-a>=job.MinX-1e-8 and b-a>=job.MinY-1e-8 and
      r+a<=job.MinX+job.Width+1e-8 and t+a<=job.MinY+job.Height+1e-8,
      "The moved chamfer crosses a sheet edge.")
    faces[#faces+1]={x=l,y=b,w=r-l,h=t-b,shaker=true}
  end
  return faces,s,{},nil,""
end



local function rectangle(x,y,w,h)
  local c=Contour(0)
  c:AppendPoint(Point2D(x,y))
  c:LineTo(Point2D(x+w,y))
  c:LineTo(Point2D(x+w,y+h))
  c:LineTo(Point2D(x,y+h))
  c:LineTo(Point2D(x,y))
  return c
end

-- Local coordinates run inward from the two walls. The large cutter's
-- swept corner is a quarter circle centered at (R,R). Once the small
-- tool center is within R-r of that point, its entire disk is in clear air.
local function cornerCleanup(x,y,sx,sy,s)
  local R,r=s.bigRadius,s.fineRadius
  local reach=(R-r)*(1-1/math.sqrt(2))
  local passes=math.max(1,math.ceil(reach/s.step))
  local c=Contour(0)
  local function point(u,v) return Point2D(x+sx*u,y+sy*v) end
  c:AppendPoint(point(R,r))
  for i=0,passes do
    local t=r+reach*i/passes
    if i%2==0 then
      if i>0 then c:LineTo(point(R,t)) end
      c:LineTo(point(t,t))
      c:LineTo(point(t,R))
    else
      c:LineTo(point(t,R))
      c:LineTo(point(t,t))
      c:LineTo(point(R,t))
    end
  end
  return c
end

local function draw(job,faces,s,added)
  local pockets,corners,edges,grooves={},{},{},{}
  local function add(name,contour)
    local layer=job.LayerManager:GetLayerWithName((s.test and "DFB V2 TEST - " or "DFB V2 - ")..name)
    local object=CreateCadContour(contour)
    layer:AddObject(object,false)
    added[#added+1]={layer,object}
    return object
  end
  for _,f in ipairs(faces) do
    if not s.test then add("Profiles",rectangle(f.x,f.y,f.w,f.h)) end
    for _,hole in ipairs(f.holes) do
      local x,y,r=f.x+hole[1],f.y+hole[2],hole[3]
      local c=Contour(0)
      c:AppendPoint(Point2D(x+r,y))
      c:ArcTo(Point2D(x-r,y),1)
      c:ArcTo(Point2D(x+r,y),1)
      add("Pull Holes",c)
    end
    if f.bead or f.shaker then
      local x,y=f.x+s.stile,f.y+s.rail
      local w,h=f.w-2*s.stile,f.h-2*s.rail
      pockets[#pockets+1]=add(f.bead and "Beadboard Pocket" or "Shaker Pocket",rectangle(x,y,w,h))
      for _,sx in ipairs({1,-1}) do
        for _,sy in ipairs({1,-1}) do
          local cx=sx==1 and x or x+w
          local cy=sy==1 and y or y+h
          corners[#corners+1]=add("Corner cleanup",cornerCleanup(cx,cy,sx,sy,s))
        end
      end
      if f.bead then
        local t=s.trimWidth
        add("Trim guides ONLY",rectangle(x+t,y+t,w-2*t,h-2*t))
        for i=1,f.count do
          local center=x+w/2+(i-(f.count+1)/2)*s.pitch
          for _,sign in ipairs({-1,1}) do
            local gx=center+sign*s.pairGap/2
            local line=Contour(0)
            line:AppendPoint(Point2D(gx,y+s.stop))
            line:LineTo(Point2D(gx,y+h-s.stop))
            grooves[#grooves+1]=add("Beadboard grooves",line)
          end
        end
      else
        local d=s.offset
        local layer=s.native and "Shaker V-Carve" or "Shaker Chamfer"
        edges[#edges+1]=add(layer,rectangle(x-d,y-d,w+2*d,h+2*d))
        if s.native then
          edges[#edges+1]=add(layer,rectangle(x+d,y+d,w-2*d,h-2*d))
        end
      end
    end
  end
  return pockets,corners,edges,grooves
end

local function selectObjects(selection,objects)
  selection:Clear()
  for _,obj in ipairs(objects) do selection:Add(obj,true,true) end
  selection:GroupSelectionFinished()
end

-- Keep the selection associated with Aspire's native V-Carve operation.
-- Do not include the pocket outline, which runs between these two loops.
local function nativeShaker(manager,selection,position,edges,s,tool)
  assert(#edges>0 and #edges%2==0,"Missing Shaker V-Carve boundary.")
  selectObjects(selection,edges)
  local data=VCarveParameterData()
  data.StartDepth=0
  data.DoFlatBottom=true
  data.FlatDepth=s.depth
  data.ProjectToolpath=false
  data.UseAreaClearTool=false
  local pocket=PocketParameterData()
  pocket.UseAreaClearTool=false
  pocket.CutDirection=ProfileParameterData.CLIMB_DIRECTION
  pocket.DoRasterClearance=false
  pocket.ProfilePassType=PocketParameterData.PROFILE_LAST
  local name=(s.test and "TEST " or "").."03 Shaker inside chamfer - Enhanced Native"
  assert(manager:CreateVCarvingToolpath(name,tool,nil,data,pocket,position,
    GeometrySelector(),true,true),"Native Shaker V-Carve failed. Check the V-bit and boundary pair.")
end

local function paths(manager)
  local byId={}
  local pos=manager:GetHeadPosition()
  while pos do
    local path
    path,pos=manager:GetNext(pos)
    byId[luaUUID(path.Id):AsString()]=path
  end
  return byId
end

-- All input dimensions use job units. Resolve Blum geometry in millimetres.
local function doubleSided(job)
  -- Aspire releases expose this as a property or method. Prefer actual sides.
  local listed,count=pcall(function() return job:GetSideList().Count end)
  if listed and (count==1 or count==2) then return count==2 end
  local ok,value=pcall(function()
    if type(job.IsDoubleSided)=="function" then return job:IsDoubleSided() end
    return job.IsDoubleSided
  end)
  if ok and type(value)=="boolean" then return value end
  return false
end

local function hardware(job,data,mode,options,lib)
  local u=job.InMM and 1 or 1/25.4
  local rows,notes={},{}
  local counts,order,groups,keys={},{},{},{}
  local leaves,total=0,0
  local function tally(category,code,desc,n)
    local key=category.."|"..code
    if not counts[key] then
      order[#order+1]=key
      counts[key]={qty=0,description=desc}
    end
    counts[key].qty=counts[key].qty+n
  end
  local function length(mm)
    if job.InMM then return string.format("%.5g mm",mm) end
    return string.format("%.5g in",mm*u)
  end
  if mode=="front" then return rows,"" end
  for i,line in ipairs(split(data,";")) do
    local f=split(line,",")
    local function check(ok,msg)
      if not ok then error("Row "..i.." - "..msg,0) end
      return ok
    end
    local function number(k)
      return check(tonumber(f[k]),"Check hardware field "..k.." (decimal numbers only).")/u
    end
    local hand=f[11]
    if hand and hand~="none" then
      local w,h=number(1),number(2)
      local q=tonumber(f[3]) or 0
      check(w>0 and h>0 and q>=1 and q<=1000 and math.abs(q-math.floor(q+0.5))<0.00001,"Check size and quantity.")
      local mount,fix=f[12],f[13]
      local r,t=number(20),number(21)
      check(t>=16 and t<=26 and t>lib.depth,"Supported door thickness is 16 to 26 mm.")
      for _,limit in ipairs(lib.minimum) do
        if t<=limit[1] then check(r>=limit[2],"Reveal below Blum minimum of "..limit[2].." mm.") break end
      end
      local dia=fix=="screw" and number(22) or lib.dowel
      check(dia>0 and (fix~="screw" or dia<=4),"Check screw pilot diameter.")
      local ys={}
      if f[19] and f[19]:match("%S") then
        for token in f[19]:gmatch("%S+") do
          ys[#ys+1]=check(tonumber(token),"Use spaces between custom centers.")/u
        end
      else
        local n=tonumber(f[16])
        check(n and n>=2 and n<=12 and n%1==0,"Use 2 to 12 hinges.")
        local a,b=number(17),number(18)
        for k=0,n-1 do ys[#ys+1]=a+(h-a-b)*k/(n-1) end
      end
      check(#ys>=2 and #ys<=12,"Use 2 to 12 hinge centers.")
      for k,y in ipairs(ys) do
        check(y>27 and y<h-27 and (k==1 or y-ys[k-1]>=55),
          "Centers must increase from the top, clear ends by over 27 mm and be at least 55 mm apart.")
      end
      local x=lib.bore+lib.cup/2
      check(w>x+lib.cup/2,"Hinge cup exceeds door width.")
      local direct=mount=="direct"
      local part=(direct and lib.half or lib.full)[fix]
      check(part,"Unknown hinge.")
      local config={ys=ys,x=x*u,dia=dia*u,hand=hand,fix=fix,h=h*u,r=r*u,sb=(lib.setback+t)*u}
      rows[i]=config
      for side=1,(hand=="pair" and 2 or 1) do
        local recess=number(side==2 and 23 or 14)+number(15)
        local plate,nominal,extra=lib.flush,7-lib.bore,""
        if direct then
          check(mode=="faces","Direct adapter requires Blum PLATEMATE. Exclude this row for jig runs.")
          plate,nominal=lib.adapter,7.5-lib.bore
          extra="Use PLATEMATE"
        elseif mount=="extended" then
          local best
          for _,p in ipairs(lib.extended) do
            if not best or math.abs(p[1]-recess)<math.abs(best[1]-recess) then best=p end
          end
          check(best and math.abs(best[1]-recess)<=1.59,"No extended plate near this recess. Use blocking.")
          plate=best[2]
          -- Published 5 mm bore reference reveals on catalog p. 53.
          local baseline=best[4]
          nominal=baseline+best[1]-recess
        elseif mount=="block" then
          check(recess>=0,"Blocking cannot be negative.")
          if recess>0 then extra=length(recess).." blocking" end
        else
          check(mount=="flush","Unknown mounting method.")
        end
        check(math.abs(r-nominal)<=2.00001,"Reveal exceeds side adjustment. Check recess and plate.")
        local label=(hand=="right" or side==2) and "R" or "L"
        local n=math.floor(q+0.5)*#ys
        leaves=leaves+math.floor(q+0.5)
        total=total+n
        local fixing=({screw="Screw-on",press="Press-in",inserta="INSERTA"})[fix]
        tally("Hinge",part,fixing.." / "..(direct and "half-cranked" or "full-cranked"),n)
        tally("Plate",plate,direct and "Face frame adapter" or (mount=="extended" and "Extended" or "0 mm"),n)
        if mount=="block" and recess>0 then
          tally("Blocking",length(recess),"Mount locations at this thickness",n)
        end
        local delta=r-nominal
        local change=math.abs(delta)<0.005 and "At reference" or
          string.format("%s %.2f mm",delta>0 and "Widen by" or "Narrow by",math.abs(delta))
        local key=table.concat({part,plate,extra,length(r),string.format("%.2f mm",nominal),change},"|")
        if not groups[key] then keys[#keys+1]=key groups[key]={} end
        local group=groups[key]
        group[#group+1]=i..label
        local description=extra
        if description=="" then
          description=mount=="extended" and ("Recess "..length(recess)) or "Flush side"
        end
        notes[#notes+1]=table.concat({"Door",i,label,q,w,h,table.concat(ys,","),r,
          lib.setback+t,description,mount,part,plate,job.InMM and "mm" or "in",
          lib.cup,x,lib.spacing,lib.eccentricity,lib.plateSpacing,t,dia},"|")
      end
      if w>600 then notes[#notes+1]="Check|Row "..i.." exceeds 600 mm in width. Confirm door weight and hinge suitability with Blum." end
    end
  end
  if total>0 and mode=="faces" then
    if not doubleSided(job) then error("Select Front only or open a double-sided Aspire job for hinge holes.",0) end
  end
  if total==0 then return rows,"" end
  local report={string.format("Batch|%d doors|%d hinges|%d plates",leaves,total,total)}
  for _,category in ipairs({"Hinge","Plate","Blocking"}) do
    for _,key in ipairs(order) do
      if key:match("^[^|]+")==category then
        local item=counts[key]
        report[#report+1]=key.."|"..item.qty.."|"..item.description
      end
    end
  end
  for _,key in ipairs(keys) do
    report[#report+1]="Fit|"..table.concat(groups[key],", ").."|"..key
  end
  for _,line in ipairs(notes) do report[#report+1]=line end
  return rows,table.concat(report,"\n")

end

local function circle(x,y,r)
  local c=Contour(0)
  c:AppendPoint(Point2D(x+r,y))
  c:ArcTo(Point2D(x-r,y),1)
  c:ArcTo(Point2D(x+r,y),1)
  return c
end

local function backPlan(job,faces,rows,lib,fields)
  local u=job.InMM and 1 or 1/25.4
  local result={}
  for _,f in ipairs(faces) do
    local a=rows[f.row]
    if a then
      local function bore(layer,x,y,d)
        if f.right then x=f.w-x end
        for _,p in ipairs(f.holes) do
          if (x-p[1])^2+(y-p[2])^2<=(p[3]+d/2)^2 then
            error("Row "..f.row.." - pull intersects a hinge hole.",0)
          end
        end
        result[#result+1]={layer,circle(f.x+x,f.y+y,d/2)}
      end
      if f.bead then
        assert(tonumber(fields.stile)>a.x+lib.cup*u/2,"Increase stile width to clear hinge cups.")
      elseif f.shaker then
        assert(tonumber(fields.stile) and tonumber(fields.offset) and
          tonumber(fields.stile)-tonumber(fields.offset)>a.x+lib.cup*u/2,
          "Increase stile width to clear hinge cups and bevel.")
      end
      for _,v in ipairs(a.ys) do
        local y=f.h-v*u
        bore("Back - Cups",a.x,y,lib.cup*u)
        for _,s in ipairs({-1,1}) do
          bore(a.fix=="screw" and "Back - Pilots" or "Back - Dowels",
            a.x-lib.eccentricity*u,y+s*lib.spacing*u/2,a.dia)
        end
      end
    end
  end
  return result
end

local function jigPlan(job,data,rows,lib,o,gap)
  local u=job.InMM and 1 or 1/25.4
  local w,len,d=positive(o[2]),positive(o[3]),positive(o[4])
  gap=positive(gap)
  assert(w and len and d and gap and d<lib.plateSpacing*u,"Check jig size, guide diameter and sheet gap.")
  local x,y,band=gap,gap,0
  local plan,seen={},{}
  local function add(layer,c) plan[#plan+1]={"Jig - "..layer,c} end
  for i in ipairs(split(data,";")) do
    local a=rows[i]
    if a then
      local full=o[1]=="full"
      local h=full and a.h+2*a.r or len
      local key=full and (h.."|"..a.sb.."|"..a.r.."|"..table.concat(a.ys,"/")) or tostring(a.sb)
      if not seen[key] then
        seen[key]=true
        assert(a.sb>d/2 and a.sb+d/2<w,"Increase jig width for the plate setback.")
        if x+w+gap>job.Width then x,y,band=gap,y+band+gap,0 end
        assert(x+w+gap<=job.Width and y+h+gap<=job.Height,"Jigs exceed sheet size.")
        local l,b=job.MinX+x,job.MinY+y
        add("Outlines",rectangle(l,b,w,h))
        for _,v in ipairs(full and a.ys or {0}) do
          local cy=full and h-a.r-v*u or h/2
          local dy=lib.plateSpacing*u/2
          assert(cy>dy+d/2 and h-cy>dy+d/2,"Guide hole crosses a jig edge.")
          for _,s in ipairs({-1,1}) do add("Guides",circle(l+a.sb,b+cy+s*dy,d/2)) end
          local c=Contour(0)
          c:AppendPoint(Point2D(l,b+cy))
          c:LineTo(Point2D(l+w,b+cy))
          add("Center marks",c)
        end
        x,band=x+w+gap,math.max(h,band)
      end
    end
  end
  assert(#plan>0,"Choose a hinge side for at least one row.")
  return plan
end


local function build(job,faces,s,tools,back,jigs)
  local manager=ToolpathManager()
  local previous=paths(manager)
  local added,original={},{}
  local selection=job.Selection
  local pos=selection:GetHeadPosition()
  while pos do
    local obj
    obj,pos=selection:GetNext(pos)
    original[#original+1]=obj
  end
  local ok,err=pcall(function()
    local function emit(items)
      local objects={}
      for _,item in ipairs(items) do
        local layer=job.LayerManager:GetLayerWithName("DFB V2 - "..item[1])
        local obj=CreateCadContour(item[2])
        layer:AddObject(obj,false)
        added[#added+1]={layer,obj}
        objects[#objects+1]=obj
      end
      return objects
    end
    if s.rebuild then
      enhancedShaker(manager,ToolpathPosData(),faces,s,tools.vee,job)
      return
    end
    if jigs then emit(jigs) return end
    local prefix=s.test and "TEST " or ""
    local pockets,corners,edges,grooves=draw(job,faces,s,added)
    local position=ToolpathPosData()
    local function profile(name,tool,vectors,side,depth,sharpen,startDepth)
      selectObjects(selection,vectors)
      local data=ProfileParameterData()
      data.StartDepth=startDepth or 0
      data.CutDepth=depth
      data.ProfileSide=side
      data.CornerSharpen=sharpen
      data.CutDirection=ProfileParameterData.CLIMB_DIRECTION
      data.Allowance=0
      data.UseTabs=false
      local ramp=RampingData()
      ramp.DoRamping=false
      local leads=LeadInOutData()
      leads.DoLeadIn=false
      leads.DoLeadOut=false
      assert(manager:CreateProfilingToolpath(prefix..name,tool,data,ramp,leads,position,
        GeometrySelector(),true,true),name.." failed.")
    end
    if #pockets>0 then

      local pocket=PocketParameterData()
      pocket.StartDepth=0
      pocket.CutDepth=s.depth
      pocket.UseAreaClearTool=false
      pocket.Allowance=0
      pocket.DoRasterClearance=true
      pocket.ProfilePassType=PocketParameterData.PROFILE_LAST
      pocket.CutDirection=ProfileParameterData.CLIMB_DIRECTION
      selectObjects(selection,pockets)
      assert(manager:CreatePocketingToolpath(prefix..(#grooves>0 and "01 MDF panel clear" or "01 Shaker panel clear"),tools.clear,nil,
        pocket,position,GeometrySelector(),true,true),"Panel clearing failed.")
      profile(#grooves>0 and "02 MDF corner cleanup" or "02 Shaker corner cleanup",tools.finish,corners,ProfileParameterData.PROFILE_ON,s.depth,false)
    end
    if #edges>0 then
      if s.native then
        nativeShaker(manager,selection,position,edges,s,tools.vee)
      elseif s.trim~=nil then
        enhancedShaker(manager,position,faces,s,tools.vee,job)
      else
        profile("03 Shaker inside chamfer",tools.vee,edges,ProfileParameterData.PROFILE_INSIDE,s.chamferDepth,true)
      end
    end
    if #grooves>0 then
      profile("04 Beadboard grooves",tools.vee,grooves,ProfileParameterData.PROFILE_ON,s.vDepth,false,s.depth)
    end
    if #back>0 then
      selectObjects(selection,emit(back))
      assert(job:MoveSelectionToOppositeSide()~=false,"Could not transfer hinge vectors.")
    end
  end)
  selectObjects(selection,original)
  if not ok then
    for id,path in pairs(paths(manager)) do
      if not previous[id] then manager:DeleteToolpath(path) end
    end
    for i=#added,1,-1 do added[i][1]:RemoveObject(added[i][2]) end
    DisplayMessageBox(tostring(err))
  end
  job:Refresh2DView()
  return ok
end

-- Keep the full report in Lua so exporting does not depend on the browser DOM.
local currentReport,summaryPath
local function saveSummary(path,source,report)
  if not path:lower():match("%.html?$") then return nil,"Choose a .html filename." end
  local template,why=io.open(source,"rb")
  if not template then return nil,why end
  local page=template:read("*a")
  template:close()
  local safe=report:gsub("&","&amp;"):gsub('"',"&quot;"):gsub("<","&lt;"):gsub(">","&gt;")
  local count
  page,count=page:gsub('id="report"',function() return 'id="report" value="'..safe..'"' end,1)
  if count~=1 then return nil,"Missing summary template field." end
  page=page:gsub('<body ','<body class="saved" ',1)
  local file,err=io.open(path,"wb")
  if not file then return nil,err end
  local ok,msg=file:write(page)
  local closed,reason=file:close()
  if not ok or not closed then return nil,msg or reason end
  return true
end

function OnLuaButton_SaveSummary(dialog)
  local ok,why=pcall(function()
    local picker=FileDialog()
    if not picker:FileSave("html","Blum assembly "..os.date("%Y-%m-%d %H%M%S")..".html","HTML report (*.html)|*.html|") then return end
    local path=picker.PathName
    if not path:match("%.[^\\/]+$") then path=path..".html" end
    if path:lower()==summaryPath:lower() then error("Save outside the gadget template.",0) end
    local saved,err=saveSummary(path,summaryPath,currentReport)
    if not saved then error(tostring(err),0) end
    DisplayMessageBox("Saved "..path.."\nOpen in a browser to print or save as PDF.")
  end)
  if not ok then DisplayMessageBox("Could not export the report.\n"..tostring(why)) end
  return true
end


-- Keep the database ID namespace paired with its saved preferences.
-- Resolve independently per job unit. Never merge two different batches.
local function savedProfile(unit)
  local newer=Registry(section.." - Aspire 12")
  for _,key in ipairs({"Rows","cornerModeV3","depth","singleJig","doubleJig"}) do
    if newer:GetString(unit..key,"")~="" then
      return newer,"DoorDrawerFaceBuilderV2A12"
    end
  end
  return Registry(section),"DoorDrawerFaceBuilderV2"
end

function main(script_path)
  local job=VectricJob()
  if not job.Exists then DisplayMessageBox("Open a material job first.") return false end
  local scale=job.InMM and 25.4 or 1
  local fields={cornerMode="Native",cornerTrim=0,rail=2.25*scale,stile=2.25*scale,depth=0.197*scale,offset=0.1*scale,
    trimWidth=0.625*scale,pitch=2*scale,pairGap=0.1875*scale,vDepth=0.05*scale}
  local data=job.InMM and "450,150,1,single,5,96,center,225,75,slab" or "18,6,1,single,0.1875,3,center,9,3,slab"
  local gap=job.InMM and "10" or "0.375"
  local loaded,lib=pcall(dofile,script_path.."\\Blum.dat")
  if not loaded then DisplayMessageBox(tostring(lib)) return false end
  local unit=job.InMM and "mm" or "inch"
  local registry,toolSection=savedProfile(unit)
  -- Use a fresh mode key so the legacy Enhanced default does not mask Native.
  local function settingsKey(key)
    return unit..(key=="cornerMode" and "cornerModeV3" or key)
  end
  for key,value in pairs(fields) do fields[key]=registry:GetString(settingsKey(key),tostring(value)) end
  local sides=doubleSided(job) and "double" or "single"
  local options=registry:GetString(unit..sides.."Jig",job.InMM and "faces,100,120,5" or "faces,4,5,0.1875")
  data=registry:GetString(unit.."Rows",data)
  -- Aspire 12 binds each picker to its own mutable ToolDBId.
  -- Keep these alive across retries and separate from legacy name strings.
  local toolNames,toolIds={},{}
  for _,role in ipairs(roles) do
    toolNames[role]=registry:GetString(role,"")
    local ok,id=pcall(function() return ToolDBId(toolSection,role) end)
    if ok then toolIds[role]=id end
  end
  local dx,dy="0","0"
  local sampleMode="off"
  while true do
    local d=HTML_Dialog(false,"file:"..script_path.."\\Faces.htm",1040,760,"Door & Drawer Face Builder V2")
    d:AddTextField("layoutX",dx)
    d:AddTextField("layoutY",dy)
    d:AddTextField("sampleMode",sampleMode)
    d:AddTextField("batch",data)
    d:AddTextField("settings",options)
    d:AddTextField("sides",sides)
    d:AddTextField("gap",gap)
    d:AddLabelField("units",job.InMM and "millimeters" or "inches")
    for key,value in pairs(fields) do d:AddTextField(key,tostring(value)) end
    for _,role in ipairs(roles) do
      d:AddLabelField(role.."Name","Choose tool")
      local id=toolIds[role]
      local bound=id and pcall(function() d:AddToolPicker(role,role.."Name",id) end)
      if not bound then
        toolIds[role]=nil
        d:AddToolPicker(role,role.."Name",toolNames[role])
      end
      d:AddToolPickerValidToolType(role,role=="vee" and Tool.VBIT or Tool.END_MILL)
    end
    if not d:ShowDialog() then return false end
    data,gap=d:GetTextField("batch"),d:GetTextField("gap")
    for key in pairs(fields) do fields[key]=d:GetTextField(key) end
    local tools={}
    for _,role in ipairs(roles) do
      tools[role]=d:GetTool(role)
      if tools[role] then toolNames[role]=tools[role].Name end
    end
    options=d:GetTextField("settings")
    dx,dy=d:GetTextField("layoutX"),d:GetTextField("layoutY")
    sampleMode=d:GetTextField("sampleMode")
    local function prepare()
      if sampleMode=="rebuild" then return movedShaker(job,fields,tools) end
      if sampleMode~="off" then return testPlan(layoutArea(job,dx,dy),sampleMode,fields,tools) end
      local o=split(options,",")
      local rows,notes=hardware(job,data,o[1],o,lib)
      if o[1]=="faces" then
        for i,a in pairs(rows) do
          if math.abs(a.sb-lib.setback*(job.InMM and 1 or 1/25.4)-MaterialBlock().Thickness)>(job.InMM and 0.5 or 0.5/25.4) then
            error("Row "..i.." - match door thickness to the Aspire material before laying out hinges.",0)
          end
        end
      end
      if o[1]=="compact" or o[1]=="full" then
        return {},{},nil,jigPlan(job,data,rows,lib,o,gap),notes
      end
      assert(o[1]=="front" or o[1]=="faces","Choose a valid output.")
      local faces,msg=plan(layoutArea(job,dx,dy),data,gap)
      if not faces then error(msg,0) end
      local s
      s,msg=shakerSettings(job,faces,fields,tools)
      if not s then error(msg,0) end
      return faces,s,backPlan(job,faces,rows,lib,fields),nil,notes
    end
    local ok,faces,s,back,jigs,notes=pcall(prepare)
    if ok then
      if not s.test and not s.rebuild then
        registry:SetString(unit..sides.."Jig",options)
        registry:SetString(unit.."Rows",data)
      end
      for _,role in ipairs(roles) do
        if tools[role] then
          registry:SetString(role,toolNames[role])
          local id=toolIds[role]
          if id then pcall(function() id:SaveDefaults(toolSection,role) end) end
        end
      end
      local done=build(job,faces,s,tools,back,jigs)
      if done and s.rebuild then
        DisplayMessageBox("Created a rebuilt chamfer. The previous toolpath is unchanged. Preview the new path and exclude the old one before posting.")
      end
      if done and not jigs and not s.rebuild then
        for key,value in pairs(fields) do registry:SetString(settingsKey(key),value) end
      end
      if done and notes~="" then
        local tip=jigs and "Register the jig left edge at the finished front. Verify guide diameter." or
          "Inspect the back vectors and test on scrap before cutting."
        local shown=pcall(function()
          local summary=HTML_Dialog(false,"file:"..script_path.."\\Summary.htm",870,660,"V2 - Hardware summary")
          summaryPath=script_path.."\\Summary.htm"
          currentReport=(notes:gsub("\n","~")).."~Tip|"..tip
          summary:AddTextField("report",currentReport)
          summary:ShowDialog()
        end)
        if not shown then
          DisplayMessageBox((notes:gsub("\nDoor|[^\n]*","")).."\nFit = row, hinge, plate, mounting, target, reference, change.\nMeasure the hinge-side gap first. Adjust in small steps.\n"..tip)
        end
      end
      return done
    end
    DisplayMessageBox(tostring(faces))
  end
end
