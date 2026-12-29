class_name Contracts
extends RefCounted
## The paperwork. Each contract states an order, the ways it can end, and what the file says afterwards.
const D := {
	jubilee = {no = "01", name = "Jubilee Lanes", person = "alma", order = "Put an end to the Bell. Bring those people home.", rows = [["Address", "End of Alder Street"], ["Tenant", "Does not answer the bell. Is the bell."], ["Ordered by", "The Receiver, by telephone"]],
		ways = [["Fight", "Break the bell on her own lanes."], ["Perform", "Join the league. Bowl beside your own Replay."], ["Return", "Find what she is waiting for. Send it home."]],
		note = "The front is locked. The locker room window is loose, and there is a service door in the alley. What the street sees you do, it will repeat.",
		ends = {fight = "The Bell was broken.", perform = "The league was played out.", returned = "The nine-forty came back."}}}
