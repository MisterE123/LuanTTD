-- Exercise the new rules and their stock counterparts on the same inputs.
local root="mods/luanttd_core/"
local function m(n)return dofile(root..n..".lua")end
local Sim,T,G,H=m("sim"),m("openttd/terrain"),m("openttd/town_growth"),m("openttd/town_passengers")
local J=m("jam_town_growth")(G)
for n=0,5 do
  for setting=0,4 do
    for _,fund in ipairs({0,3}) do
      local town=G.new(1,32,32,{num_houses=300,fund_buildings_months=fund})
      assert(G.normal_rate(town,n,setting)==J.rate(town,n,setting))
    end
  end
end
local t=G.new(1,32,32,{num_houses=200})
assert(J.rate(t,6,2)<J.rate(t,5,2) and J.rate(t,12,2)<J.rate(t,6,2))
t.num_houses=10000
assert(J.rate(t,6,2)<G.normal_rate(t,6,2))
assert(J.rate(t,10000,4)==J.MIN_TICKS-1)
local attempts=0
assert(J.retry(t,function(town,cap)
  assert(town==t)
  attempts=attempts+1
  assert(cap==(attempts>1 and J.RETRY_STEPS or nil))
  return attempts==2
end) and attempts==2)
attempts=0
assert(not J.retry(t,function() attempts=attempts+1;return false end) and attempts==1+J.RETRIES)

-- An otherwise-identical aged lot drawn for clear-only renovation.
-- The new rule plans the replacement against a virtual vacant lot,
-- and must retain the building if the legal proposal cannot be made.
local B=m("openttd/town_growth_build")(G,m("openttd/town_growth_houses"))
local W=m("town_growth_runtime")(Sim,T,G,B,H)
local function renovate(experiment,reject)
  Sim.W,Sim.H=64,64
  local s=Sim.new(1751)
  for index in pairs(s.tiles) do s.tiles[index]={h=1,terrain="grass",variant=0} end
  s.corner_grid=T.new(64,64,function() return 1 end)
  s.stock_generated_profile={}
  s.jam_town_growth=experiment and {renovation=true} or nil
  local x,z=28,28
  local id=Sim.id(x,z)
  s.sites={{id=1,kind="town",tile=id,name="Renovation",population=H.specs[0][1]}}
  local town=G.new(1,x,z,{growing=true,num_houses=1,population=H.specs[0][1],time_until_rebuild=1})
  s.stock_town_growth={version=1,towns={[1]=town},order={1}}
  town.house_counts={[0]=1}
  local house={id=0,x=x,z=z,town=1,root=true,completed=true,age=90}
  s.tiles[id].house,s.tiles[id].source_house=true,house
  local old=B.house
  if reject then B.house=function() return nil end end
  W.rebuild(s,house,id,0,50,function() return 0xffffffff end,1985)
  B.house=old
  return s,town,id,house
end
local a,stock,stock_tile=renovate(false)
assert(not a.tiles[stock_tile].house and stock.num_houses==0)
local b,jam,tile,old=renovate(true)
assert(b.tiles[tile].house and b.tiles[tile].source_house~=old and jam.num_houses==1)
assert(not b.tiles[tile].source_house.completed,"Renewal must still have construction stages")
local c,held,bad,original=renovate(true,true)
assert(c.tiles[bad].source_house==original and held.num_houses==1 and held.population==H.specs[0][1])
print("PASS intentional growth rules: uncapped stop input, bounded retry, no empty lot on failed renovation")

-- A station view (not hand-passed active count) drives the monthly rule;
-- expired stops and waypoints must not be mistaken for service.
do
  local a=G.new(1,32,32,{num_houses=120,population=450})
  local b=G.new(1,32,32,{num_houses=120,population=450})
  local stations={}
  for i=1,6 do stations[i]={id=i,x=30+i%4,z=30+math.floor(i/4),time_since_load=0} end
  stations[7]={x=33,z=32,time_since_load=21}
  stations[8]={x=34,z=32,time_since_load=0,waypoint=true}
  assert(G.active_stations(a,stations)==6)
  assert(G.update(a,stations,2))
  stations.rate=J.rate
  assert(G.update(b,stations,2))
  assert(b.growth_rate<a.growth_rate)
  b.goal[4]=G.DESERT
  local grow,why=G.update(b,stations,2,nil,function() return {is_desert=true} end)
  assert(not grow and why=="unmet-desert-cargo-goal","More stops must not bypass stock climate gates")
end
print("PASS six simulated active physical stops affect the scheduler; unused facilities and climate gates remain stock")
