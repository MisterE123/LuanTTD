# LuanTTD town growth: intentional Game Jam differences

This experiment responds to [rubenwardy's town-growth analysis](https://blog.rubenwardy.com/2026/11/26/openttd-town-growth/).
It does not claim these rules are part of OpenTTD 16.0-RC1.

| Rule | RC1 baseline | Intentional LuanTTD change and why |
| --- | --- | --- |
| Service after five stops | Five recently served physical stations are enough for the best growth rate. | The first five still use the RC1 rates. More recently served physical stations keep shortening the interval, with diminishing returns. Large, well-served towns can try more often than once per 70 ticks, down to 18 ticks. This rewards expanding real service without increasing attempts without bound. A joined station is one station; this version does not measure neighborhood coverage or reward the number of platforms. |
| Failed growth | When the stock road walk finds nothing, that scheduled attempt ends. | Try the original walk first. On failure, permit up to two more legal stock searches, with at most 48 visits each. This gives dead ends and unproductive junctions another chance without bypassing terrain, ownership, or construction checks. A successful build is not retried. |
| Renovation | A renovation can deliberately leave an empty lot, or clear the old house and fail to place its replacement. | Plan and check a legal replacement before touching the occupied lot. If no replacement fits, retain the old house. A replacement still uses the ordinary construction stages and may temporarily lower the population while it builds. The renovation clock, age, and eligibility remain stock. |

Create a new ordinary generated world to play this candidate. Saved stock
worlds and detached RC1 test fixtures keep their existing rules.

Climate cargo gates, funding, initial town layout, zoning, building eligibility,
and protected land checks remain stock. The experimental change and the stock
control are tested separately. This is not a million-city capacity claim.

## Verification so far

On the same 128×128 Temperate seed (1751), starting from the same
35-house, 2,101-person city and using the same five funded-building
transactions over a year, the stock run ended at 57 houses and 2,073
residents. The modified run ended at 58 houses and 3,227 residents; it
recovered 14 of its 62 scheduled attempts on a retry. Both runs were
reopened twice from packed state in the Luanti worker test.

This is one funded scenario, not an estimate for a typical city or a
coverage experiment with real riders. The six-stop timing and climate
gates have separate controlled tests. A graphical Luanti 5.10 smoke test also
created and reopened a new candidate world, confirmed the rules were enabled,
and verified movement once the owner worker connected. This does not replace
a comparative large-city playtest on the jam target, Luanti 5.18.0.
