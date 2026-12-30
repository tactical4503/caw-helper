class_name Clockwork
## Where the milliseconds go. Off unless a test turns it on: Clockwork.on = true, then read Clockwork.t.
static var on := false; static var t := {}; static var c := {}; static var big := {}
static func add(k: String, from: int) -> void: t[k] = t.get(k, 0) + Time.get_ticks_usec() - from; c[k] = c.get(k, 0) + 1; big[k] = maxi(big.get(k, 0), Time.get_ticks_usec() - from)
