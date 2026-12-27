-- Run with Lua 5.1 from the Aspire 12 source directory.
local path="Door & Drawer Face Builder V2 - Aspire 12.lua"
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
