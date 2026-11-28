-- Stock vehicle speed, used by road YAPF and the motion controller.
local path=(core and core.get_modpath and core.get_modpath("luanttd_core")) or "mods/luanttd_core"
local speed={coach=144,mail_van=96,
  truck=96,coal_tipper=96,goods_truck=96,craighead_goods_truck=176,oil_tanker=96}
local buses=dofile(path.."/openttd/road_bus_catalog.lua")
for _,k in ipairs(buses.order) do speed[k]=buses.quote(nil,nil,buses.stock_id(k)).source_speed end
for k,row in pairs(dofile(path.."/openttd/road_farm_fleet_data.lua")) do speed[k]=row.speed end
local freight=dofile(path.."/openttd/road_freight_catalog.lua")
for _,k in ipairs(freight.climate_order) do speed[k]=freight.row(k).speed end
return speed
