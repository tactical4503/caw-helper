# The town (0.4.0)

![plan](plan.png)

Before: `AUDIT.md` and the `before_*.jpg` pictures. After: the `after_*.jpg` pictures, same cameras.

## Districts
| District | What it is | What you hear |
|---|---|---|
| Alder Street, Birch Lane | small older houses, porches, fences, the corner shops | a mower two gardens over, dogs |
| Orchard Street and Court | bigger houses, hedges, one road in | wind chimes |
| The Commons | three blocks of flats round a green, pool, play area | a wireless through a wall, children a long way off |
| Jubilee | bowling, diner, shops, neon | neon and a juke box behind a door |
| Channel Row | garage, bank, newspaper, television, substation | the hum of the substation |
| The outskirts | mill, scrapyard, woods, empty houses | wind, crows |

At night the residential streets go over to crickets.

## People
86 neighbours, each with an address, a job or none, a friend, a household and a plan for the day with days off (`locals.gd`, `days.gd`). They walk every journey. The nearest have full bodies, the next ring glide along their route, and the rest are points on the map; the change is made out of sight or in the haze (`crowd.gd`).

At home they cook, eat, wash up, watch television, dress and sleep. A house has a front room, a kitchen and a bedroom (`houses.gd`).

Out of doors by the hour: 53 at 8.00, 51 at 11.00, 63 at 15.00, 51 at 18.00, 26 at 22.00, 2 at midnight.

## Things that happen (`happenings.gd`)
A removal van, a ringing telephone, a quarrel, a lost child, league night, a breakdown, a party, a birthday, a yard sale, a meeting. Each has a day and an hour and goes ahead without you. What was missed turns up in gossip, the paper and the street.

## Things to do (`errands.gd`)
Nine shops with somebody at the till or a tin if they are out, a bank, 18 things to look inside, one story detail at each of 30 addresses, a jukebox, a noticeboard, a laundromat that washes out a witness, and an arcade game with a score to beat.

## Changing it
Streets and plots are one table in `plan.gd`. After moving anything run `res://tools/bake_nav.tscn`, then `tests/routes` and `tests/daylong`.
