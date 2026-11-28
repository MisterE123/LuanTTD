-- SPDX-License-Identifier: GPL-2.0-only
-- Intentional LuanTTD rules, not translations. Stock helpers remain available
-- unchanged for the RC1 control arm and startup generation.
return function(Stock)
  local M={RETRY_STEPS=48,RETRIES=2,MIN_TICKS=18}
  local floor,max=math.floor,math.max
  function M.rate(t,active,setting)
    if active<=5 then return Stock.normal_rate(t,active,setting) end
    setting=setting or 2
    local base=t.fund_buildings_months~=0 and 60 or 100
    local speed=2^(setting~=0 and setting-1 or 1)
    if t.larger_town then speed=speed*2 end
    -- Five retains the stock baseline; every further physical stop adds
    -- diminishing service benefit. Tick resolution avoids 70-tick steps
    -- erasing the benefit for large towns. Keep at least 18 ticks per try.
    local numerator=base*10*Stock.TOWN_TICKS
    local denominator=(active+5)*speed*(floor(t.num_houses/50)+1)
    return max(M.MIN_TICKS,floor(numerator/denominator))-1
  end
  function M.retry(t,once)
    local stats=t.jam_growth_stats or {attempts=0,first=0,recovered=0,failed=0}
    t.jam_growth_stats=stats
    stats.attempts=stats.attempts+1
    if once(t) then stats.first=stats.first+1;return true end
    for _=1,M.RETRIES do
      if once(t,M.RETRY_STEPS) then stats.recovered=stats.recovered+1;return true end
    end
    stats.failed=stats.failed+1
    return false
  end
  function M.rebuild_target(t,h,shape)
    return {x=h.x+(shape.width==2 and math.max(0,math.min(t.x-h.x,1)) or 0),
      z=h.z+(shape.depth==2 and math.max(0,math.min(t.z-h.z,1)) or 0)}
  end
  return M
end
