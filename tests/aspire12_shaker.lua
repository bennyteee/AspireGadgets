-- Run with Lua 5.1 from the combined source directory.
local path="Door & Drawer Face Builder V2.lua"
assert(loadfile(path))
local file=assert(io.open(path))
local src=file:read("*a")
file:close()
local funcs=src:match("(local function positive.-)local function shakerSettings")
local settings,build=assert(loadstring(funcs.."\nreturn cornerSettings,enhancedShaker"))()
local top,paths
function MaterialBlock() return {CalcAbsoluteZ=function(_,v) return top+v end} end
function Point3D(x,y,z) return {x,y,z} end
function Contour() return {AppendPoint=table.insert,LineTo=table.insert} end
function ContourGroup() return {AddTail=table.insert} end
function ExternalToolpathOptions() return {} end
function ExternalToolpath(_,_,_,opts,group)
  assert(opts.StartDepth==0 and opts.CreatePreview)
  paths=group
  return {Error=function() return false end}
end
local manager={AddExternalToolpath=function() return true end}
local function near(x,y) assert(math.abs(x-y)<0.000051,x.." vs "..y) end
for _,scale in ipairs({1,25.4}) do
  for _,surface in ipairs({0,0.75}) do
    top=surface*scale
    local s={offset=.1*scale,depth=.197*scale,stile=0,rail=0,chamferDepth=.1*math.sqrt(3)*scale}
    local fields={cornerMode="Standard",cornerTrim="invalid"}
    assert(settings(s,fields,60,scale,scale) and not s.trim)
    fields.cornerMode="Enhanced"
    for _,bad in ipairs({-1,.0005,.1}) do
      fields.cornerTrim=bad*scale
      assert(not settings(s,fields,60,scale,scale))
    end
    for _,trim in ipairs({0,.003}) do
      fields.cornerTrim=trim*scale
      assert(not settings(s,fields,60,.21*scale,scale))
      assert(settings(s,fields,60,scale,scale))
      local f={shaker=true,x=2.6918*scale,y=-4.5893*scale,w=22.875*scale,h=1.75*scale}
      local tool={ToolDia=1,InMM=false,Stepdown=.25}
      local function run()
        build(manager,{SafeZGap=.1*scale},{f,{bead=true},f},s,tool,{InMM=scale~=1})
      end
      run()
      assert(#paths==2)
      local p=paths[1]
      local function check(i,x,y,depth)
        near(p[i][1]/scale-2.6918,x)
        near(p[i][2]/scale+4.5893,y)
        near((top-p[i][3])/scale,depth)
      end
      check(2,0,.1,.1732)
      check(3,.0017,.0738,.1762)
      check(4,.0034,.0629,.1792)
      check(5,.0069,.0476,.1851)
      check(6,.0137,.0259,.197)
      check(7,.0137,.0137,.197)
      check(8,trim-.1,trim-.1,trim*math.sqrt(3))
      local tips=0
      for _,pt in ipairs(p) do
        local x,y,d=pt[1]/scale-2.6918,pt[2]/scale+4.5893,(top-pt[3])/scale
        assert(d>=-1e-9 and d<=.19700001)
        local edge=math.min(x,y,22.875-x,1.75-y)
        assert(edge-d/math.sqrt(3)>=-.10000001)
        if d==0 then
          tips=tips+1
          near(math.min(x,22.875-x),trim-.1)
          near(math.min(y,1.75-y),trim-.1)
        end
      end
      assert(tips==4)
      tool.Stepdown=.1
      run()
      assert(#paths==4)
      for _,pt in ipairs(paths[1]) do assert((top-pt[3])/scale<=.10000001) end
    end
  end
end
print("Shaker geometry checks passed")
local code=src:match("(local function positive.-)local function selectObjects")
local plan,draw=assert(loadstring(code.."\nreturn testPlan,draw"))()
function Point2D(x,y) return {x,y} end
function CreateCadContour(c) return c end
local layers={GetLayerWithName=function(_,name)
  assert(name:find("^DFB V2 TEST") and not name:find("Profiles"))
  return {AddObject=function() end}
end}
for _,u in ipairs({1,25.4}) do
  function MaterialBlock() return {Thickness=.75*u} end
  local tools={clear={ToolDia=1.25,InMM=false},finish={ToolDia=.125,Stepover=.02,InMM=false},
    vee={ToolDia=1,VBit_Angle=60,InMM=false}}
  local fields={rail=2.25*u,stile=2.25*u,depth=.197*u,offset=.1*u,cornerMode="Enhanced",
    cornerTrim=0,trimWidth=.625*u,pairGap=.1875*u,pitch=2*u,vDepth=.05*u}
  local job={InMM=u~=1,MinX=-2*u,MinY=-3*u,LayerManager=layers}
  for _,case in ipairs({{"shaker",4,4,1,1,0},{"bead",6,4,1,0,4},
      {"both",10,4,2,1,4},{"both",6,8,2,1,4}}) do
    job.Width,job.Height=case[2]*u,case[3]*u
    local faces,s,back,jig=plan(job,case[1],fields,tools)
    assert(s.test and #faces==case[4] and #back==0 and not jig)
    assert(fields.rail==2.25*u and fields.stile==2.25*u)
    local p,c,e,g=draw(job,faces,s,{})
    assert(#p==#faces and #c==4*#faces and #e==case[5] and #g==case[6])
    for _,face in ipairs(faces) do
      assert(#face.holes==0 and face.x>=job.MinX and face.y>=job.MinY)
      assert(face.x+face.w<=job.MinX+job.Width+1e-7)
      assert(face.y+face.h<=job.MinY+job.Height+1e-7)
    end
    if #g>0 then
      near((g[2][1][1]-g[1][1][1])/u,.1875)
      near((g[3][1][1]-g[1][1][1])/u,2)
      for _,line in ipairs(g) do
        near(line[1][1],line[2][1])
        assert(line[2][2]>line[1][2])
      end
    end
    job.Height=job.Height-.1*u
    assert(not pcall(plan,job,case[1],fields,tools))
  end
end
print("Sample layout and groove checks passed")
local area,rebuild,trace,batch=assert(loadstring(code.."\nreturn layoutArea,movedShaker,traceShaker,plan"))()
for _,u in ipairs({1,25.4}) do
  function MaterialBlock() return {Thickness=.75*u} end
  local job={MinX=-12*u,MinY=-6*u,Width=24*u,Height=12*u,InMM=u~=1}
  local a=area(job,5*u,2*u)
  near(a.MinX,-7*u)
  near(a.MinY,-4*u)
  assert(not pcall(area,job,-1,0))
  assert(not pcall(area,job,0,job.Height))
  local rows=assert(batch(a,table.concat({8*u,5*u,1,"none",0,0,"center",0,0,"shaker"},","),.25*u))
  near(rows[1].x,-6.75*u)
  near(rows[1].y,-3.75*u)
  local tools={clear={ToolDia=1.25,InMM=false},finish={ToolDia=.125,Stepover=.02,InMM=false},
    vee={ToolDia=1,VBit_Angle=60,Stepdown=.25,InMM=false}}
  local fields={depth=.197*u,offset=.1*u,cornerMode="Enhanced",cornerTrim=0}
  local samples=plan(a,"shaker",fields,tools)
  near(samples[1].x,-7*u)
  near(samples[1].y,-4*u)
  local layer={}
  job.LayerManager={GetLayerWithId=function(_,id) assert(id==42) return layer end}
  local function rect(x,y,w,h)
    local pts={{X=x,Y=y},{X=x+w,Y=y},{X=x+w,Y=y+h},{X=x,Y=y+h}}
    local c={IsOpen=false,GetHeadPosition=function() return 1 end}
    function c:GetNext(i)
      return {StartPoint2D=pts[i],EndPoint2D=pts[i%4+1],IsLineType=true},i<4 and i+1 or nil
    end
    return {RawLayerId=42,GetContour=function() return c end}
  end
  local selected={}
  job.Selection={GetHeadPosition=function() return selected[1] and 1 end,
    GetNext=function(_,i) return selected[i],selected[i+1] and i+1 or nil end}
  assert(not pcall(rebuild,job,fields,tools))
  for _,pocket in ipairs({true,false}) do
    local d=pocket and 0 or .1*u
    layer.Name=pocket and "DFB V2 - Shaker Pocket" or "DFB V2 TEST - Shaker Chamfer"
    selected={rect(-6*u-d,-3*u-d,3*u+2*d,2*u+2*d),rect(2*u-d,u-d,4*u+2*d,2*u+2*d)}
    local faces,s=rebuild(job,fields,tools)
    assert(s.rebuild and s.test~=pocket and #faces==2)
    for i,f in ipairs(faces) do
      local minX,minY=math.huge,math.huge
      trace(f,s,function(x,y) minX,minY=math.min(x,minX),math.min(y,minY) end)
      near(minX,(i==1 and -6.1 or 1.9)*u)
      near(minY,(i==1 and -3.1 or .9)*u)
    end
  end
  layer.Name="DFB V2 - Beadboard Pocket"
  assert(not pcall(rebuild,job,fields,tools))
  layer.Name="DFB V2 - Shaker Pocket"
  selected={rect(job.MinX,0,3*u,2*u)}
  assert(not pcall(rebuild,job,fields,tools))
  selected={rect(0,0,3*u,2*u)}
  selected[1]:GetContour().IsOpen=true
  assert(not pcall(rebuild,job,fields,tools))
end
print("Remnant placement and moved chamfer checks passed")
local native,configure=assert(loadstring(src:match("(local function positive.-)local function paths")..
  "\nreturn nativeShaker,shakerSettings"))()
function VCarveParameterData() return {} end
function GeometrySelector() return {} end
ProfileParameterData={CLIMB_DIRECTION=1}
PocketParameterData=setmetatable({PROFILE_LAST=2},{__call=function() return {} end})
for _,u in ipairs({1,25.4}) do
  function MaterialBlock() return {Thickness=.75*u} end
  local job={Width=30*u,Height=15*u,MinX=-15*u,MinY=-7.5*u,InMM=u~=1,LayerManager=layers}
  local opts={cornerMode="Native",cornerTrim="ignored",depth=.197*u,offset=.1*u,
    trimWidth=.625*u,pairGap=.1875*u,pitch=2*u,vDepth=.05*u,rail=2.25*u,stile=2.25*u}
  local tools={clear={ToolDia=1.25,InMM=false},finish={ToolDia=.125,Stepover=.02,InMM=false},
    vee={ToolDia=1,VBit_Angle=60,InMM=false}}
  local faces,s=plan(area(job,5*u,3*u),"both",opts,tools)
  assert(s.native and s.trim==nil)
  local p,c,e,g=draw(job,faces,s,{})
  assert(#p==2 and #c==8 and #e==2 and #g==4)
  for _,i in ipairs({1,2}) do
    near(e[1][1][i],p[1][1][i]-.1*u)
    near(e[2][1][i],p[1][1][i]+.1*u)
    near(e[1][3][i],p[1][3][i]+.1*u)
    near(e[2][3][i],p[1][3][i]-.1*u)
  end
  local selected={p[1]}
  local sel={Clear=function() selected={} end,Add=function(_,o) table.insert(selected,o) end,
    GroupSelectionFinished=function() end}
  local calls=0
  local m={CreateVCarvingToolpath=function(_,name,tool,clear,data,pocket,pos,selector,preview,warn)
    assert(name:find("^TEST 03") and tool==tools.vee and not clear)
    assert(data.StartDepth==0 and data.DoFlatBottom and data.FlatDepth==.197*u)
    assert(data.ProjectToolpath==false and data.UseAreaClearTool==false)
    assert(not pocket.UseAreaClearTool and selector and preview and warn)
    assert(#selected==2 and selected[1]==e[1] and selected[2]==e[2])
    calls=calls+1
    return true
  end}
  native(m,sel,{},e,s,tools.vee)
  assert(calls==1 and not pcall(native,m,sel,{},{e[1]},s,tools.vee))
  local batchFaces=assert(batch(area(job,2*u,u),table.concat({9*u,8*u,2,"none",0,0,"center",0,0,"shaker"},","),.25*u))
  local setup=assert(configure(job,batchFaces,opts,tools))
  assert(setup.native and not setup.test)
  local standardLayers={GetLayerWithName=function(_,name)
    assert(not name:find("TEST"))
    return {AddObject=function() end}
  end}
  job.LayerManager=standardLayers
  local _,_,loops=draw(job,batchFaces,setup,{})
  assert(#loops==4)
  near(loops[3][1][1]-loops[1][1][1],9.25*u)
  opts.cornerMode="Standard"
  local standard=assert(configure(job,batchFaces,opts,tools))
  assert(not standard.native and standard.trim==nil)
  local _,_,standardLoops=draw(job,batchFaces,standard,{})
  assert(#standardLoops==2)
end
print("Native paired vectors, mixed samples and SDK argument checks passed")

local profiles={}
function Registry(key)
  profiles[key]=profiles[key] or {GetString=function(self,k,fallback) return self[k] or fallback end}
  return profiles[key]
end
local saved=assert(loadstring('local section="Door & Drawer Face Builder V2"\n'..
  src:match("(local function savedProfile.-)function main").."return savedProfile"))()
local old=Registry("Door & Drawer Face Builder V2")
local newer=Registry("Door & Drawer Face Builder V2 - Aspire 12")
local function check(unit,expected,toolSection)
  local settings,tools=saved(unit)
  assert(settings==expected and tools==toolSection)
end
check("inch",old,"DoorDrawerFaceBuilderV2")
old.inchRows="original"
newer.inchRows="updated"
check("inch",newer,"DoorDrawerFaceBuilderV2A12")
check("mm",old,"DoorDrawerFaceBuilderV2")
newer.mmcornerModeV3="Native"
check("mm",newer,"DoorDrawerFaceBuilderV2A12")
assert(old.inchRows=="original")
print("Settings and tool namespace checks passed")
