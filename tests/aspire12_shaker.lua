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
