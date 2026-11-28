-- Same generated seed and same funding gestures; no population or RNG injection.
-- Also loaded inside native Luanti's worker VM by the dedicated QA script.
local mod=(core and core.get_modpath("luanttd_core")) or "mods/luanttd_core"
local flush=not core and function() io.stdout:flush() end or function() end
local function m(n)return dofile(mod.."/"..n..".lua")end
local Sim,Codec=m("sim"),m("packed_campaign")
local core_=core or {settings={get=function()return nil end},get_dir_list=function(path)
  local rows={};local p=assert(io.popen("ls -1 "..path))
  for line in p:lines() do rows[#rows+1]=line end
  p:close();return rows
end}
local generate=m("campaign_generation")(core_,mod,Sim,m("world_setup"))
local mount=m("campaign_authority_runtime")
local setup={width=128,depth=128,year=1985,seed=1751,relief=1,sea=0,coast=16,rivers=2,
  towns=4,custom_towns=4,larger_towns=3,industries=0,trees=2,variety=0,smooth=1,layout="original",growth_rate=4}
local initial=generate.run(setup)
local id
for _,tid in ipairs(initial.stock_town_growth.order) do
  if initial.stock_town_growth.towns[tid].larger_town then id=tid;break end
end
local packed=Codec.encode(initial)
local cap={road={start_year=1985,breakdowns=1,service_interval=150},ferry={},air={},oil_tanker=true}
local result={}
for _,modified in ipairs({false,true}) do
  local s=assert(Codec.decode(packed))
  local label=modified and "jam" or "stock"
  if modified then s.jam_town_growth={retry=true,renovation=true,service=true} end
  local r=mount(Sim,mod,s,cap)
  s.stock_economy_subsidies.duration=0
  local c=assert(Sim.open_company(s,"Comparison"))
  c.cash=80000000
  local town=s.stock_town_growth.towns[id]
  print(label,"initial",id,town.num_houses,town.population);flush()
  for day=1,365 do
    if day%73==1 then
      assert(Sim.fund_town_buildings(s,"Comparison",id,Sim.town_buildings_fund_cost))
    end
    if day==85 or day==230 then
      s=assert(Codec.decode(Codec.encode(s)));r=mount(Sim,mod,s,cap);town=s.stock_town_growth.towns[id]
      assert(not not s.jam_town_growth==modified)
    end
    r.day()
    if day%73==0 then
      local stats=town.jam_growth_stats or {}
      print(label,day,town.num_houses,town.population,town.growth_rate,stats.attempts,stats.first,stats.recovered,stats.failed);flush()
    end
  end
  if modified then
    local counts=town.jam_growth_stats
    assert(counts.recovered>0 and counts.attempts==counts.first+counts.recovered+counts.failed)
  end
  result[label]={population=town.population,houses=town.num_houses}
end
assert(result.jam.houses>=result.stock.houses and result.jam.population>result.stock.population)
print("PASS paired funded generated year: bounded retries recovered otherwise missed builds; packed reopens preserved both rulesets")
