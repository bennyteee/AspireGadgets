-- VECTRIC LUA SCRIPT
-- Slab Drawer Faces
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
    for copy = 1, qty do
      if x+w+gap > job.Width then x, y, shelf = gap, y+shelf+gap, 0 end
      if y+h+gap > job.Height then return nil, prefix .. "Batch exceeds this sheet in table order." end
      result[#result+1] = {x=job.MinX+x, y=job.MinY+y, w=w, h=h, holes=holes, shaker=f[10]=="shaker", row=i}
      x, shelf = x+w+gap, math.max(shelf,h)
    end
  end
  return result
end


local roles = {"clear", "finish", "vee"}
local section = "Drawer Face Builder"

local function diameter(tool,job)
  if tool.InMM == job.InMM then return tool.ToolDia end
  if job.InMM then return tool.ToolDia * 25.4 end
  return tool.ToolDia / 25.4
end

local function shakerSettings(job,faces,fields,tools)
  local s = {}
  for _,face in ipairs(faces) do
    if face.shaker then
      for key,value in pairs(fields) do
        s[key] = positive(value)
        if not s[key] then return nil,"Enter a positive shaker "..key.."." end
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
      s.chamferDepth=s.offset/math.tan(math.rad(angle/2))
      if s.chamferDepth>s.depth+1e-9 or 2*s.offset>diameter(tools.vee,job) then
        return nil,"The chamfer exceeds the recess depth or V-bit diameter. Reduce the chamfer offset."
      end
      if s.depth >= MaterialBlock().Thickness then return nil,"Recess depth must be less than the material thickness." end
      if s.offset >= math.min(s.rail,s.stile) then return nil,"Chamfer reaches the outer edge. Reduce its offset." end
      local span = math.min(face.w-2*s.stile, face.h-2*s.rail)
      if span <= math.max(clear,2*s.offset) then
        return nil,"Row "..face.row..": panel is too small for the selected clearance cutter or chamfer."
      end
    end
  end
  return s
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
  local pockets,corners,edges={},{},{}
  local function add(name,contour)
    local layer=job.LayerManager:GetLayerWithName("Drawer Faces - "..name)
    local object=CreateCadContour(contour)
    layer:AddObject(object,false)
    added[#added+1]={layer,object}
    return object
  end
  for _,f in ipairs(faces) do
    add("Profiles",rectangle(f.x,f.y,f.w,f.h))
    for _,hole in ipairs(f.holes) do
      local x,y,r=f.x+hole[1],f.y+hole[2],hole[3]
      local c=Contour(0)
      c:AppendPoint(Point2D(x+r,y))
      c:ArcTo(Point2D(x-r,y),1)
      c:ArcTo(Point2D(x+r,y),1)
      add("Pull Holes",c)
    end
    if f.shaker then
      local x,y=f.x+s.stile,f.y+s.rail
      local w,h=f.w-2*s.stile,f.h-2*s.rail
      pockets[#pockets+1]=add("Shaker Pocket",rectangle(x,y,w,h))
      for _,sx in ipairs({1,-1}) do
        for _,sy in ipairs({1,-1}) do
          local cx=sx==1 and x or x+w
          local cy=sy==1 and y or y+h
          corners[#corners+1]=add("Corner cleanup",cornerCleanup(cx,cy,sx,sy,s))
        end
      end
      local d=s.offset
      edges[#edges+1]=add("Shaker Chamfer",rectangle(x-d,y-d,w+2*d,h+2*d))
    end
  end
  return pockets,corners,edges
end

local function selectObjects(selection,objects)
  selection:Clear()
  for _,obj in ipairs(objects) do selection:Add(obj,true,true) end
  selection:GroupSelectionFinished()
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

local function build(job,faces,s,tools)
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
    local pockets,corners,edges=draw(job,faces,s,added)
    if #pockets==0 then return end
    local pocket=PocketParameterData()
    pocket.StartDepth=0
    pocket.CutDepth=s.depth
    pocket.UseAreaClearTool=false
    pocket.Allowance=0
    pocket.DoRasterClearance=true
    pocket.ProfilePassType=PocketParameterData.PROFILE_LAST
    pocket.CutDirection=ProfileParameterData.CLIMB_DIRECTION
    local position=ToolpathPosData()
    selectObjects(selection,pockets)
    assert(manager:CreatePocketingToolpath("01 Shaker panel clear",tools.clear,nil,
      pocket,position,GeometrySelector(),true,true),"Panel clearing failed.")
    local function profile(name,tool,vectors,side,depth,sharpen)
      selectObjects(selection,vectors)
      local data=ProfileParameterData()
      data.StartDepth=0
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
      assert(manager:CreateProfilingToolpath(name,tool,data,ramp,leads,position,
        GeometrySelector(),true,true),name.." failed.")
    end
    profile("02 Shaker corner cleanup",tools.finish,corners,ProfileParameterData.PROFILE_ON,s.depth,false)
    profile("03 Shaker inside chamfer",tools.vee,edges,ProfileParameterData.PROFILE_INSIDE,s.chamferDepth,true)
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

function main(script_path)
  local job=VectricJob()
  if not job.Exists then DisplayMessageBox("Open a material job first.") return false end
  local scale=job.InMM and 25.4 or 1
  local fields={rail=2.25*scale,stile=2.25*scale,depth=0.197*scale,offset=0.1*scale}
  local data=job.InMM and "450,150,1,single,5,96,center,225,75,slab" or "18,6,1,single,0.1875,3,center,9,3,slab"
  local gap=job.InMM and "10" or "0.375"
  local registry=Registry(section)
  local toolNames={}
  for _,role in ipairs(roles) do toolNames[role]=registry:GetString(role,"") end
  while true do
    local d=HTML_Dialog(false,"file:"..script_path.."\\Faces.htm",960,730,"Drawer Face Builder")
    d:AddTextField("batch",data)
    d:AddTextField("gap",gap)
    d:AddLabelField("units",job.InMM and "millimeters" or "inches")
    for key,value in pairs(fields) do d:AddTextField(key,tostring(value)) end
    for _,role in ipairs(roles) do
      d:AddLabelField(role.."Name","Choose tool")
      d:AddToolPicker(role,role.."Name",toolNames[role])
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
    local faces,message=plan(job,data,gap)
    if faces then
      local s
      s,message=shakerSettings(job,faces,fields,tools)
      if s then
        for _,role in ipairs(roles) do
          if tools[role] then registry:SetString(role,toolNames[role]) end
        end
        return build(job,faces,s,tools)
      end
    end
    DisplayMessageBox(message)
  end
end
