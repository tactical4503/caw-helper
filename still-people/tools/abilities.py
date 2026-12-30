"""Every class and ability, written once. Run it and data/ is rebuilt: python3 tools/abilities.py
An effect is (op, {args}). Ops live in scripts/powers/powers.gd. A branch is (name, what changes, {field or 'effect.arg': value}, [extra effects])."""
import json, os, shutil
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data')
A, C = [], []
def ab(i, cls, slot, title, text, rule, fx, up, mode='instant', cost=20, breath=0, wait=8, needs='', aim='self', reach=0, arc=30, time=0, clip='use', sound='hush', rank=1, seen='', icon=None, law=''):
    A.append(dict(id=i, title=title, icon=icon or 'ab_' + i, text=text, rule=rule, classes=cls.split() if cls else [], slot=slot, mode=mode, cost=cost, breath=breath, wait=wait, needs=needs.split(), aim=aim, reach=reach, arc=arc, time=time, clip=clip, sound=sound, effects=fx, branches=up, rank=rank, law=law, seen=seen))
def me(i, t, mods=None, flags='', tint='', end=None, **k): return ('self', dict(id=i, t=t, mods=mods or {}, flags=flags.split(), tint=tint, end=[dict(op=o, **a) for o, a in (end or [])], **k))
def each(*fx): return [dict(op=o, **a) for o, a in fx]

# ------------------------------------------------------------------ human
H = 'human'
ab('sand', H, 'regular', 'Pocket Sand', 'Throw a handful in their eyes. Everyone in front of you is blind for four seconds and swings at nothing.', 'You need to be close enough to be hit yourself.',
   [('blind', dict(t=4.0)), ('hurt', dict(dmg=2, post=16)), ('puff', dict(col='#c8b080', d=1.6))],
   [('Rock salt', 'It stings: some harm, and much more balance lost.', {'1.dmg': 14, '1.post': 40}, []), ('The whole bag', 'Reaches five metres and most of the room.', {'reach': 5.2, 'arc': 70}, [])], aim='front', reach=3.4, arc=40, cost=18, wait=7, clip='throw', sound='cloth', seen='throwing dirt in somebody\'s face')
ab('talk', H, 'regular', 'Talk Them Down', 'Hold to talk. Finish the sentence and whoever is looking for you decides it was nothing. Works on a frightened resident too.', 'Not on anyone already swinging, and not on anyone who has stopped being a person.',
   [('calm', dict(people=True)), ('say', dict(t=['It\'s only me. From the office.', 'You\'re tired. Go and sit down.', 'We\'ve met. You were kind about it.']))],
   [('Salesman', 'Works even mid-chase, if they are human.', {'0.chase': True}, []), ('Bedside manner', 'Everyone near them hears it too.', {'0.r': 6.0}, [])], mode='charged', time=1.1, aim='any', reach=9, arc=26, cost=22, wait=10, clip='talk', sound='vox_low_1')
ab('brick', H, 'regular', 'Half a Brick', 'Thrown hard and straight. It hurts, and wherever it lands people go to look.', 'It makes a lot of noise.',
   [('throw', dict(dmg=20, post=38, mesh='box', s=.35, noise=16))],
   [('In a sock', 'Comes back. Two throws before you have to wait.', {'wait': 2.5, 'cost': 12}, []), ('Through the window', 'Whoever it hits is left open: blows do half as much again for six seconds.', {'0.then': each(('vuln', dict(k=1.5, t=6.0)))}, [])], aim='point', reach=22, cost=16, wait=6, clip='throw', sound='swing_heavy', rank=2, seen='throwing half a brick')
ab('run', H, 'move', 'Know the Way', 'For four seconds you run like somebody who grew up here: faster, no breath spent, and anything waist high is climbed without breaking step.', 'You cannot fight while you are doing it.',
   [me('run', 4.0, dict(speed=1.32, breath=0.0), 'vault nohit')],
   [('Shortcuts', 'Lasts seven seconds.', {'0.t': 7.0}, []), ('Head start', 'Anyone close stumbles as you go.', {}, [('near', dict(r=2.6, fx=each(('push', dict(v=5.0)), ('hurt', dict(dmg=0, post=26)))))])], cost=20, wait=12, clip='', sound='cloth')
ab('lid', H, 'guard', 'Dustbin Lid', 'Hold it up for five seconds. Nothing from the front gets through, and each blow it stops rings the other person\'s arms.', 'It is loud, and your back is still your back.',
   [me('lid', 5.0, dict(speed=.8, noise=1.5), 'front', held='w_potlid', ring=16.0)],
   [('Boiler plate', 'What it stops also throws them back.', {'0.shove': 6.0}, []), ('Held low', 'You move at full speed behind it.', {'0.mods.speed': 1.0}, [])], cost=20, wait=14, clip='', sound='shell')
ab('home', H, 'ult', 'Home Ground', 'This is your street. For twelve seconds, inside seven metres, you mend, nothing makes you flinch, and every neighbour near enough throws whatever is on the windowsill.', 'With nobody living nearby it is only you.',
   [('zone', dict(r=7.0, t=12.0, col='#e0b060', mine=dict(heal=5.0, flags=['noflinch']), every=1.5, fx=each(('neighbours', dict(dmg=9, post=26)))))],
   [('Block captain', 'They throw twice as often.', {'0.every': .75}, []), ('Porch light', 'People you never met join in: it works with no neighbours about.', {'0.fx': each(('neighbours', dict(dmg=9, post=26, anyone=True)))}, [])], cost=70, wait=70, rank=6, clip='cheer', sound='place_alder', seen='being stuck up for by half the street')
# ------------------------------------------------------------------ slasher
S = 'slasher'
ab('throw', S, 'regular', 'Give It to Them', 'Throw what is in your hand. It goes in, and the cut goes on costing them.', 'You are holding something shorter until it is back, two seconds later.',
   [('throw', dict(dmg=30, post=18, mesh='held', noise=5, then=each(('bleed', dict(x=14.0)))))],
   [('Nailed down', 'They are held where it hits them for two seconds.', {'0.then': each(('bleed', dict(x=14.0)), ('hold', dict(t=2.0)))}, []), ('Quiet hands', 'It makes no noise, and does double to anyone who has not seen you.', {'0.noise': 0, '0.unseen': 2.0}, [])], aim='point', reach=20, cost=20, wait=6, clip='throw', sound='swing_heavy', seen='throwing something sharp')
ab('ankle', S, 'regular', 'Ankle Height', 'One low sweep. Whoever it touches walks at half speed for eight seconds.', 'Shorter than an ordinary swing.',
   [('hurt', dict(dmg=10, post=12, unseen=2.5)), ('slow', dict(k=.45, t=8.0))],
   [('Tendon', 'They fall as well.', {}, [('hurt', dict(dmg=0, post=70))]), ('All the way round', 'Takes in everyone round you.', {'aim': 'around', 'reach': 2.6}, [])], aim='front', reach=2.1, arc=80, cost=15, wait=6, clip='pin_jab', sound='swing', seen='down on the floor with something in their hand')
ab('tracks', S, 'regular', 'Fresh Tracks', 'While you carry this you see where everyone within sixteen metres has just walked, through walls.', 'It takes a place and does nothing else.',
   [('trail', dict(r=16.0))], [('Old tracks', 'Thirty metres.', {'0.r': 30.0}, []), ('Smell of it', 'Your first blow on anyone you have followed does a third more.', {'0.dmg': 1.35}, [])], mode='passive', cost=0, wait=0, rank=2, clip='', sound='')
ab('floor', S, 'regular', 'Under the Floor', 'Go down through the boards. For five seconds nobody can see you or hurt you. Come up under somebody and they go down.', 'You move at a crawl, and it needs a floor.',
   [me('floor', 5.0, dict(speed=.8, noise=.2), 'unseen silent nohurt nohit hide', end=[('near', dict(r=1.7, fx=each(('hurt', dict(dmg=24, post=60)), ('hold', dict(t=1.4))))), ('puff', dict(col='#6a5040', d=.4))])],
   [('Pull', 'Whoever you come up under is let go of three seconds later.', {'0.end': each(('near', dict(r=1.7, fx=each(('hurt', dict(dmg=24, post=60)), ('hold', dict(t=3.2))))))}, []), ('Crawl space', 'Nine seconds, and you are quicker down there.', {'0.t': 9.0, '0.mods.speed': 1.1}, [])], mode='form', needs='floor', cost=35, wait=18, rank=3, clip='', sound='board', seen='going into the floor')
ab('behind', S, 'move', 'Behind You', 'Look at someone who is not looking at you. You are behind them.', 'They must not have seen you.',
   [('blink', dict(to='behind'))], [('Breath on the neck', 'They freeze for a moment and a half.', {}, [('hold', dict(t=1.5))]), ('Any angle', 'Works on people who can see you, from half as far.', {'needs': [], 'reach': 8}, [])], aim='foe', needs='unnoticed', reach=16, arc=18, cost=25, wait=9, clip='', sound='hush')
ab('stride', S, 'guard', 'Keep Walking', 'For six seconds nothing stops you and little hurts you. Anyone close enough to see it slows down.', 'You cannot run. You would not anyway.',
   [me('stride', 6.0, dict(harm=.35, speed=.85), 'noflinch walk', near=dict(r=5.0, fx=each(('slow', dict(k=.6, t=.4)))))],
   [('Heavier', 'Every step knocks something loose: people within two metres lose their balance.', {'0.near': dict(r=2.4, fx=each(('slow', dict(k=.5, t=.4)), ('lean', dict(x=30.0))))}, []), ('Longer', 'Ten seconds.', {'0.t': 10.0}, [])], cost=25, wait=20, clip='', sound='step_bell_1')
ab('reel', S, 'ult', 'Final Reel', 'The lights go. For fourteen seconds your blows do much more, and everyone who is not already fighting you runs. Each one you put down gives you four seconds more.', 'It does not end early, and neither does the interest it draws.',
   [('dark', dict()), me('reel', 14.0, dict(dmg=1.6, expo=.6, speed=1.08), 'noflinch', tint='#401018', kill=4.0), ('near', dict(r=20.0, fx=each(('fear', dict(t=5.0, calm=True)))))],
   [('Director\'s cut', 'Twenty seconds.', {'1.t': 20.0}, []), ('No survivors', 'Even the ones fighting you lose heart when one goes down.', {'1.dread': True}, [])], cost=80, wait=80, rank=6, clip='hush', sound='bell_toll', seen='coming out of the dark')
# ------------------------------------------------------------------ doll
D = 'doll'
ab('hand', D, 'regular', 'The Left Hand', 'Your hand goes off by itself. It finds the nearest ankle and holds on for four seconds, then walks home. With nobody about it fetches the nearest small thing.', 'You are a hand short until it is back.',
   [('pal', dict(role='grab', mesh='side_hand', s=2.4, t=20.0, hold=4.0, speed=5.5))],
   [('Both of them', 'The right one goes too.', {'0.n': 2}, []), ('Pinch', 'It hurts, the whole time.', {'0.dmg': 5.0}, [])], mode='summon', cost=1, wait=5, clip='throw', sound='shell', seen='with a hand walking about without them')
ab('tea', D, 'regular', 'Tea Party', 'A small table, two cups. Anybody who has not noticed you sits down to it and stays for seven seconds.', 'Nobody being chased by you will stop for tea.',
   [('zone', dict(r=1.5, t=16.0, col='#d890a0', mesh='side_table', call=9.0, tea=7.0))],
   [('Better china', 'You can hear it from fourteen metres.', {'0.call': 14.0}, []), ('Something in it', 'They get up slow: half speed for ten seconds.', {'0.after': each(('slow', dict(k=.45, t=10.0)))}, [])], aim='point', reach=9, cost=1, wait=16, clip='tend', sound='pins', rank=2, seen='laying a table for two on the pavement')
ab('headturn', D, 'regular', 'Leave Your Head', 'Set your head down. For thirty seconds it watches: you see everyone within fourteen metres of it, through walls. Use it again to have it back.', 'The rest of you is harder to recognise and easier to push over.',
   [('pal', dict(role='head', mesh='head', t=30.0, r=14.0)), me('headless', 30.0, dict(susp=.6), 'nohead', tie='head')],
   [('Eyes in the back', 'Twenty-two metres.', {'0.r': 22.0}, []), ('Bite', 'Anyone who comes to look at it is held.', {'0.bite': 3.0}, [])], mode='toggle', cost=1, wait=4, clip='hush', sound='shell', rank=3, seen='with nothing on their shoulders')
ab('thread', D, 'regular', 'Thread', 'Go into another body that was made, not born: a mannequin, a sister, or the one you left behind. The old one stands empty where you were.', 'There has to be one within thirty metres that you are facing.',
   [('thread', dict(r=30.0))], [('Spare', 'With no other body about, you leave a copy first: the first use sets it down, the second takes you to it.', {'0.spare': True}, []), ('Slam the door', 'The body you leave falls on whoever is nearest.', {'0.drop': each(('hurt', dict(dmg=10, post=60)), ('push', dict(v=3.0)))}, [])], cost=2, wait=6, clip='', sound='cloth', rank=4, seen='standing very still, and then being somebody else')
ab('apart', D, 'move', 'Come Apart', 'Fall to pieces and keep going. For five seconds you are knee high, quick, and fit under furniture, beds and shut doors.', 'No hands to fight with.',
   [me('apart', 5.0, dict(speed=1.35, expo=.5), 'slip low nohit', size=.62, h=.5, r=.2)],
   [('Marbles', 'Whoever you go past slips.', {'0.near': dict(r=1.0, fx=each(('lean', dict(x=160.0))))}, []), ('Take your time', 'Ten seconds.', {'0.t': 10.0}, [])], mode='form', cost=1, wait=8, clip='', sound='shell', seen='on the floor in several places')
ab('pose', D, 'guard', 'Hold Still', 'Strike a pose for three seconds. Anyone searching sees a doll. Anyone who hits you hits a doll, and does not like what looks back.', 'If you move, it is over.',
   [me('pose', 3.0, {}, 'still doll', clip='wave', scare=2.6)],
   [('Porcelain smile', 'They run instead.', {'0.flee': True}, []), ('Shop window', 'Eight seconds.', {'0.t': 8.0}, [])], cost=1, wait=9, clip='', sound='tune_white')
ab('sisters', D, 'ult', 'Sisters', 'Three more of you. They only move when nobody is looking, and they do not stop at an arm\'s length.', 'Keep your eyes off them. They are shy.',
   [('pal', dict(role='sister', mesh='me', n=3, t=22.0, dmg=20.0, post=40.0, speed=6.5))],
   [('Six of you', 'Three more.', {'0.n': 6}, []), ('Hand-me-downs', 'You can go into them with Thread, and they stay half a minute longer.', {'0.t': 52.0, '0.body': True}, [])], mode='summon', cost=4, wait=75, rank=6, clip='wave', sound='tune_white', seen='standing in four places')
# ------------------------------------------------------------------ animatronic
M = 'animatronic'
ab('scream', M, 'regular', 'The Big Number', 'Hold to draw it in, let go to sing. The longer you held it, the further it goes and the longer they stand there with their hands over their ears.', 'The whole street hears the last note.',
   [('hold', dict(t=[.8, 2.8], clip='hushed')), ('hurt', dict(dmg=[2, 14], post=[10, 45])), ('noise', dict(r=[10, 26])), ('puff', dict(col='#e0c060', d=2.2))],
   [('Feedback', 'It cracks masks: much more harm to anyone wearing one.', {'1.mask': 3.0}, []), ('Singalong', 'All round you, not just in front.', {'aim': 'around', 'reach': 6}, [])], mode='charged', time=1.2, aim='front', reach=8.5, arc=45, cost=20, wait=8, clip='bell_toll', sound='bell_toll', seen='singing, if that is what it was')
ab('claw', M, 'regular', 'Prize Claw', 'The arm goes out nine metres and brings back whoever is on the end of it.', 'It lets go when they get here. They always do.',
   [('bolt', dict(col='#c0b080')), ('pull', dict(to=1.2)), ('hurt', dict(dmg=6, post=30)), ('hold', dict(t=.9))],
   [('Every time a winner', 'It also empties their pockets.', {}, [('rob', dict())]), ('Drop', 'They are let go of from a height.', {}, [('lift', dict(h=2.2, t=.7, dmg=16.0))])], aim='foe', reach=9.5, arc=20, cost=16, wait=6, clip='throw', sound='swing_heavy', seen='with an arm longer than a car')
ab('eyes', M, 'regular', 'Headlamps', 'Two beams. Anyone who faces them within eleven metres is blinded for as long as you look. It is also a very good torch.', 'It eats the battery, and everybody can see where you are.',
   [me('eyes', 999, dict(expo=1.5), 'lamp', beam=dict(reach=11.0, arc=20.0, fx=each(('blind', dict(t=.6)), ('slow', dict(k=.5, t=.4)))))],
   [('Main beam', 'Wider, and it reaches sixteen metres.', {'0.beam': dict(reach=16.0, arc=32.0, fx=each(('blind', dict(t=.6)), ('slow', dict(k=.5, t=.4))))}, []), ('Dipped', 'Half the battery, and it does not give you away.', {'cost': 2.5, '0.mods.expo': 1.0}, [])], mode='toggle', cost=5, wait=1, clip='', sound='neon_tick', rank=2, seen='with lights where their eyes go')
ab('lure', M, 'regular', 'Jingle', 'Leave a small wind-up goose playing the song. People come to turn it off. It does not like being turned off.', 'It plays for twelve seconds, whether anyone comes or not.',
   [('pal', dict(role='toy', mesh='p_goose', t=12.0, noise=15.0, pop=dict(r=2.4, fx=each(('hurt', dict(dmg=18, post=50)), ('push', dict(v=5.0))))))],
   [('Gaggle', 'Three of them, smaller bangs.', {'0.n': 3, '0.pop': dict(r=1.8, fx=each(('hurt', dict(dmg=10, post=34))))}, []), ('Lullaby', 'It does not go off. Whoever reaches it lies down for eight seconds.', {'0.pop': dict(r=2.4, fx=each(('sleep', dict(t=8.0))))}, [])], mode='summon', aim='point', reach=10, cost=18, wait=12, clip='tend', sound='tune_brass', rank=3)
ab('battery', M, 'regular', 'House Current', 'Put your fingers in the nearest television, radio or lamp. Most of a charge back, and the lights there go out.', 'You need to be within three metres of something plugged in.',
   [('gain', dict(x=60)), ('dark', dict()), ('puff', dict(col='#80c8ff', d=.8))],
   [('Surge', 'Anyone within five metres gets some too.', {}, [('near', dict(r=5.0, fx=each(('hurt', dict(dmg=12, post=30)), ('hold', dict(t=1.2)))))]), ('Meter reader', 'It mends you as well.', {}, [('heal', dict(hp=30))])], aim='set', reach=3.2, cost=0, wait=14, clip='tend', sound='breaker', rank=2, seen='with their fingers in the electrics')
ab('rails', M, 'move', 'Off the Rails', 'Run in a straight line for eight metres. Doors open for you. So do people.', 'You cannot steer it.',
   [('dash', dict(v=12.0, t=.7, doors=True, fx=each(('push', dict(v=7.0)), ('hurt', dict(dmg=10, post=55)))))],
   [('Express', 'Twice as far.', {'0.t': 1.3}, []), ('Buffers', 'Where you stop, the floor jumps.', {'0.end': each(('near', dict(r=3.5, fx=each(('hurt', dict(dmg=8, post=60))))))}, [])], cost=15, wait=9, clip='bell_roll', sound='roll', icon='kind_mechanical', seen='coming through like a train')
ab('shutter', M, 'guard', 'Shutters Down', 'Close up for four seconds. Nothing gets in. Whoever hits you hurts their hand.', 'You cannot move until it lifts.',
   [me('shutter', 4.0, {}, 'nohurt still nohit', tint='#606870', thorns=10.0)],
   [('Opening time', 'It goes up with a bang: everyone close is thrown back.', {'0.end': each(('near', dict(r=3.0, fx=each(('push', dict(v=7.0)), ('hurt', dict(dmg=6, post=40))))))}, []), ('Service mode', 'It mends you while it is down.', {'0.heal': 8.0}, [])], cost=20, wait=16, clip='block', sound='door_close')
ab('show', M, 'ult', 'Show Time', 'A spotlight, a tune, a routine. While you keep dancing, everyone within ten metres has to watch.', 'It stops when you do, and it drinks the battery.',
   [me('show', 14.0, {}, 'still nohit', clip='dance', light='#ffe0a0', near=dict(r=10.0, fx=each(('hold', dict(t=.5)), ('lean', dict(x=9.0)))))],
   [('Matinee', 'Fifteen metres.', {'0.near': dict(r=15.0, fx=each(('hold', dict(t=.5)), ('lean', dict(x=9.0))))}, []), ('Encore', 'You can walk about while you do it.', {'0.flags': ['nohit', 'walk']}, [])], mode='sustained', time=14.0, cost=6, wait=60, rank=6, clip='', sound='tune_brass', seen='putting on a show for people who could not leave')
# ------------------------------------------------------------------ plush
P = 'plush'
ab('arm', P, 'regular', 'Long Arm', 'It goes a good deal further than an arm should. Seven metres, and a soft fist on the end.', 'Slow to come back.',
   [('limb', dict(col='#b89060')), ('hurt', dict(dmg=13, post=34)), ('push', dict(v=6.0))],
   [('Round the neck', 'It brings them to you instead.', {'2.v': 0.0}, [('pull', dict(to=1.3))]), ('Windmill', 'Goes right round: everybody within five metres.', {'aim': 'around', 'reach': 5}, [])], aim='foe', reach=7.5, arc=22, cost=10, wait=4, clip='heavy', sound='swing_heavy', seen='with an arm like a washing line')
ab('hug', P, 'regular', 'Hug', 'Somebody within reach gets one. They cannot move for three and a half seconds, it squeezes the fight out of them, and it does you good.', 'You cannot let go early either.',
   [('hold', dict(t=3.5)), ('hurt', dict(dmg=6, post=24)), ('heal', dict(hp=18)), me('hug', 1.6, {}, 'still nohit', clip='hush')],
   [('Bear', 'Much harder.', {'1.dmg': 30, '1.post': 60}, []), ('Bedtime', 'They are asleep when you let go.', {}, [('sleep', dict(t=9.0))])], aim='front', reach=1.9, arc=50, cost=14, wait=10, clip='hush', sound='cloth', seen='hugging somebody who had not asked')
ab('button', P, 'regular', 'Loose Button', 'Pull one off and throw it. It goes from one person to the next, up to four of them.', 'It does less each time.',
   [('chain', dict(n=4, dmg=13.0, post=20.0, r=7.0))], [('Four-hole', 'Seven people.', {'0.n': 7}, []), ('Brass button', 'Every one of them stops to look where it went.', {'0.hold': 1.2}, [])], aim='foe', reach=14, arc=24, cost=10, wait=7, clip='throw', sound='coin', rank=2)
ab('flat', P, 'regular', 'Pressed Flat', 'Let the air out. Flat as a rug: harder to see, able to pass under a shut door or lie along a wall until you say so.', 'Slow, and a rug cannot hit anybody.',
   [me('flat', 999, dict(speed=.6, expo=.3, noise=.2), 'slip nohit low', squash=.16, h=.42, r=.24)],
   [('Doormat', 'Anyone who steps on you goes over.', {'0.near': dict(r=.9, fx=each(('lean', dict(x=220.0))))}, []), ('Bath mat', 'Nearly walking speed.', {'0.mods.speed': .9}, [])], mode='toggle', cost=2, wait=2, clip='', sound='cloth', rank=3, seen='lying in the road like a rug')
ab('stuffed', P, 'regular', 'Left on the Floor', 'Be the size of an ordinary toy. Nobody further than two metres off gives you a second look.', 'You cannot hit anyone and you cannot run far on those legs.',
   [me('toy', 999, dict(speed=.55, noise=.15, susp=.1), 'low nohit toy', size=.3, h=.5, r=.18)],
   [('Dropped by a child', 'Not even up close, as long as you are not moving.', {'0.still': True}, []), ('Jack-in-the-box', 'Coming back to size knocks down whoever is near.', {'0.end': each(('near', dict(r=2.6, fx=each(('hurt', dict(dmg=8, post=90)), ('push', dict(v=5.0))))))}, [])], mode='form', cost=2, wait=6, clip='', sound='cloth', rank=4, seen='being smaller than they were a minute ago')
ab('climb', P, 'move', 'Wall and Ceiling', 'Felt holds to anything. Walk up the wall you are facing, across the ceiling, and down again.', 'It takes stuffing while you are up, and you fall when it runs out.',
   [('climb', dict(drain=3.0))], [('Velcro', 'Costs a third as much.', {'0.drain': 1.0}, []), ('Drop in', 'Let go above somebody and they break your fall.', {'0.drop': dict(r=1.6, fx=each(('hurt', dict(dmg=22, post=90)), ('hold', dict(t=1.5))))}, [])], mode='form', cost=4, wait=1.5, clip='', sound='cloth', seen='on the ceiling')
ab('stuffing', P, 'guard', 'Soft Landing', 'For six seconds blows cost you stuffing instead of blood, and whoever lands one bounces off.', 'When the stuffing is gone it is only you.',
   [me('stuffing', 6.0, {}, 'soft', shove=5.0)], [('Spare fluff', 'Costs half as much stuffing.', {'0.rate': .5}, []), ('Pins left in', 'It also pricks them.', {'0.thorns': 9.0}, [])], cost=8, wait=14, clip='', sound='cloth')
ab('giant', P, 'ult', 'Big Day Out', 'Twelve seconds at nearly twice the size, or as big as the room will take. Every step shakes, every swing reaches further and lands harder.', 'You cannot hide. Everybody within two streets can hear you.',
   [me('giant', 12.0, dict(dmg=1.6, post=1.7, harm=.6, noise=2.2, expo=2.0, reach=1.5), 'noflinch', size=1.8, stomp=dict(r=2.4, fx=each(('hurt', dict(dmg=4, post=30)), ('push', dict(v=3.0)))))],
   [('Parade', 'Twenty seconds.', {'0.t': 20.0}, []), ('Overstuffed', 'You mend all the while.', {'0.heal': 5.0}, [])], mode='form', cost=60, wait=75, rank=6, clip='cheer', sound='bell_toll', seen='as tall as the porch')
# ------------------------------------------------------------------ alien
L = 'alien'
ab('well', L, 'regular', 'Well', 'For three seconds everything within four metres of a spot falls towards it, and then remembers which way down is.', 'It does not care whose furniture it is.',
   [('zone', dict(r=4.0, t=3.0, col='#60c8c0', suck=5.0, end=each(('hurt', dict(dmg=14, post=45)))))],
   [('Deeper', 'Six metres.', {'0.r': 6.0}, []), ('Slow clock', 'Whoever was in it moves at half speed for six seconds.', {'0.end': each(('hurt', dict(dmg=14, post=45)), ('slow', dict(k=.45, t=6.0)))}, [])], aim='point', reach=14, cost=30, wait=14, clip='throw', sound='tune_blue', seen='doing something to the air')
ab('lift', L, 'regular', 'Up You Come', 'One person goes up three metres, stays there, and comes down.', 'Under a ceiling it is not as far.',
   [('lift', dict(h=3.0, t=2.4, dmg=18.0))], [('And left a bit', 'While they are up they follow where you look.', {'0.steer': True}, []), ('Group booking', 'Everybody near them too.', {'0.r': 3.5}, [])], aim='foe', reach=14, arc=20, cost=20, wait=8, clip='hush', sound='fork_up', seen='lifting somebody without touching them')
ab('abduct', L, 'regular', 'Missing Time', 'Somebody is not here for six seconds. When they come back they do not know why they were cross.', 'Not the big ones.',
   [('vanish', dict(t=6.0, dmg=8.0))], [('Returned elsewhere', 'They come back twenty metres off.', {'0.far': 20.0}, []), ('Two seats', 'The next nearest goes with them.', {'0.n': 2}, [])], aim='foe', reach=10, arc=18, cost=35, wait=18, clip='hush', sound='place_channel', rank=3, seen='near somebody who was then not there')
ab('probe', L, 'regular', 'Take a Sample', 'Close work. It gives you a third of your signal, and for ten seconds everything you do to them counts half as much again.', 'You have to touch them.',
   [('gain', dict(x=34)), ('vuln', dict(k=1.5, t=10.0)), ('hold', dict(t=.7)), ('hurt', dict(dmg=5, post=12))],
   [('Full physical', 'You keep some of what you take: it mends you.', {}, [('heal', dict(hp=22))]), ('Results', 'You also learn where all of their friends are.', {}, [('reveal', dict(t=12.0))])], aim='front', reach=1.9, arc=45, cost=0, wait=11, clip='pin_jab', sound='fork_tap', rank=2)
ab('disc', L, 'regular', 'Little Disc', 'It goes round you for eighteen seconds and stings whoever is nearest.', 'It cannot see round corners.',
   [('pal', dict(role='orbit', mesh='p_saucer', t=18.0, dmg=6.0, post=14.0, every=1.4, r=8.0))],
   [('Flotilla', 'Three of them, a little slower each.', {'0.n': 3, '0.every': 2.2}, []), ('Escort', 'It also stops one shot or blow, and is used up.', {'0.block': True}, [])], mode='summon', cost=25, wait=20, rank=4, clip='throw', sound='tune_blue', seen='with something going round them')
ab('sideways', L, 'move', 'Sideways', 'For a moment, down is the way you are looking. Fall eleven metres that way, across gaps and over fences.', 'It stops at the first wall, as falling does.',
   [('dash', dict(v=16.0, t=.7, aimed=True, end=each(('puff', dict(col='#60c8c0', d=.2)))))],
   [('Terminal velocity', 'What you land against feels it.', {'0.end': each(('near', dict(r=2.6, fx=each(('hurt', dict(dmg=16, post=60)), ('push', dict(v=6.0))))))}, []), ('Second thought', 'Hardly any wait.', {'wait': 2.0}, [])], cost=16, wait=7, clip='leap', sound='dodge', seen='falling along the street')
ab('bubble', L, 'guard', 'Quiet Bubble', 'Five seconds in which nobody can come within two and a half metres, and nothing thrown gets in.', 'You can still be shouted at.',
   [me('bubble', 5.0, {}, 'noshot', tint='#204848', near=dict(r=2.6, fx=each(('repel', dict(v=5.0))))), ('ringed', dict(r=2.6, col='#60c8c0', t=5.0))],
   [('Bigger', 'Four metres.', {'0.near': dict(r=4.0, fx=each(('repel', dict(v=6.0)))), '1.r': 4.0}, []), ('Pop', 'It ends with a bang you do not feel.', {'0.end': each(('near', dict(r=4.0, fx=each(('hurt', dict(dmg=12, post=60))))))}, [])], cost=25, wait=18, clip='', sound='fork_hum')
ab('saucer', L, 'ult', 'Company', 'They have come to see how you are getting on. For ten seconds a light follows where you look, and what it touches goes up.', 'Outdoors only. It does not fit in a hall.',
   [('zone', dict(r=2.8, t=10.0, col='#a0f0e0', follow=True, mesh_up='p_saucer', beam=True, every=.5, fx=each(('lift', dict(h=4.0, t=1.6, dmg=22.0)))))],
   [('Search party', 'Sixteen seconds.', {'0.t': 16.0}, []), ('Wide load', 'Twice as wide.', {'0.r': 5.0}, [])], needs='outdoors', aim='point', reach=26, cost=80, wait=85, rank=6, clip='cheer', sound='place_channel', seen='pointing at a light in the sky')
# ------------------------------------------------------------------ mastermind
N = 'mastermind'
ab('muscle', N, 'regular', 'Hired Muscle', 'A large person who owes you. They hit whoever is after you for forty seconds.', 'Each one you keep takes up a fifth of your influence.',
   [('pal', dict(role='fight', mesh='Third Shift', t=40.0, dmg=11.0, post=20.0, every=1.2, speed=4.4, keep=20))],
   [('Union rates', 'They stay for a minute and a half.', {'0.t': 90.0}, []), ('Bruiser', 'Every blow sends people backwards.', {'0.push': 5.0}, [])], mode='summon', cost=20, wait=8, clip='wave', sound='phone_ring', seen='giving orders to somebody very large')
ab('lookout', N, 'regular', 'Lookout', 'Somebody stands where you point and keeps an eye out. You see everyone within eighteen metres of them.', 'They will not fight. It was not discussed.',
   [('pal', dict(role='look', mesh='Night Bus', t=60.0, r=18.0, keep=20))],
   [('Whistle', 'Anyone they see hears it and goes the other way.', {'0.shoo': True}, []), ('Field glasses', 'Thirty metres.', {'0.r': 30.0}, [])], mode='summon', aim='point', reach=16, cost=20, wait=6, clip='wave', sound='phone_ring')
ab('stagehand', N, 'regular', 'Stagehand', 'Walks to where you point, drops something heavy, and says it was the wind. People come. They keep them talking.', 'Twenty-five seconds, then their break.',
   [('pal', dict(role='decoy', mesh='Relief', t=25.0, noise=15.0, speed=4.0, keep=20))],
   [('Double', 'They are dressed as you.', {'0.mesh': 'me'}, []), ('Trapdoor', 'The first person to reach them goes through the floor for five seconds.', {'0.trap': 5.0}, [])], mode='summon', aim='point', reach=18, cost=20, wait=10, clip='wave', sound='phone_ring', rank=2)
ab('order', N, 'regular', 'Point', 'Point at somebody: everyone you have goes for them. Point at a place: everyone goes there.', 'You have to have someone.',
   [('order', dict(dmg=1.0))], [('Overtime', 'For ten seconds they hit half as hard again.', {'0.dmg': 1.5, '0.t': 10.0}, []), ('Pep talk', 'They stay fifteen seconds longer.', {'0.more': 15.0}, [])], aim='pal', reach=24, cost=4, wait=2, clip='shoot', sound='ui_ok', rank=2)
ab('letter', N, 'regular', 'Anonymous Letter', 'Two people who were getting on find out something about each other. They fight for eight seconds.', 'There have to be two.',
   [('brawl', dict(t=8.0, dmg=7.0, r=9.0))], [('Photographs enclosed', 'It gets worse: twice the harm.', {'0.dmg': 14.0}, []), ('Copied to all', 'Everyone within nine metres.', {'0.n': 6}, [])], aim='foe', reach=16, arc=22, cost=35, wait=22, clip='throw', sound='paper', rank=3)
ab('trade', N, 'move', 'Change Places', 'You and one of your people were always the other way round.', 'You need someone to change with.',
   [('trade', dict())], [('Any volunteer', 'Works on people who are not yours.', {'0.foes': True}, []), ('Curtain', 'Smoke at both ends: everyone near either loses sight of you.', {'0.smoke': True}, [])], aim='pal', reach=40, cost=8, wait=6, clip='', sound='cloth', seen='changing places with somebody')
ab('fallguy', N, 'guard', 'Fall Guy', 'For eight seconds, whatever would have happened to you happens to whoever is nearest. Your own people first.', 'With nobody about it is you after all.',
   [me('fallguy', 8.0, {}, 'fallguy')], [('Severance', 'Two seconds of nobody noticing you, each time.', {'0.unseen': 2.0}, []), ('Long list', 'Fourteen seconds.', {'0.t': 14.0}, [])], cost=22, wait=20, clip='wave', sound='paper')
ab('board', N, 'ult', 'Full Board', 'A meeting is called. Two hit, one watches, one talks, and for twenty-five seconds none of them take up any influence.', 'They all leave together.',
   [('pal', dict(role='fight', mesh='Third Shift', n=2, t=25.0, dmg=12.0, post=22.0, every=1.1, speed=4.6, keep=0)), ('pal', dict(role='look', mesh='Night Bus', t=25.0, r=20.0, keep=0)), ('pal', dict(role='decoy', mesh='Relief', t=25.0, noise=14.0, speed=4.0, keep=0, ahead=8.0))],
   [('Quorum', 'Four hit.', {'0.n': 4}, []), ('Minutes', 'Forty-five seconds.', {'0.t': 45.0, '1.t': 45.0, '2.t': 45.0}, [])], mode='summon', cost=60, wait=90, rank=6, clip='cheer', sound='phone_ring', seen='holding a meeting in the road')
# ------------------------------------------------------------------ cyborg
B = 'cyborg'
ab('radar', B, 'regular', 'Sweep', 'One turn of the dish. For eight seconds everybody within thirty metres shows through the walls.', 'It clicks. Quietly.',
   [('reveal', dict(t=8.0, r=30.0)), ('ringed', dict(r=12.0, col='#80e080', t=.6))], [('Target lock', 'Everyone it finds takes a quarter more from you.', {}, [('near', dict(r=30.0, fx=each(('vuln', dict(k=1.25, t=8.0)))))]), ('Always on', 'Twenty-five seconds.', {'0.t': 25.0}, [])], cost=12, wait=10, clip='use', sound='fork_tap')
ab('saw', B, 'regular', 'Bone Saw', 'Hold it against somebody. It does not stop until you do or it gets too hot.', 'Loud, and it heats up fast.',
   [me('saw', 99, dict(speed=.7, noise=2.0), 'nohit', clip='aim', saw=dict(reach=1.9, arc=50.0, every=.2, fx=each(('hurt', dict(dmg=7, post=9))), noise=9.0))],
   [('Cold cut', 'Half the heat.', {'cost': 9}, []), ('Ripper', 'What it cuts keeps bleeding.', {'0.saw': dict(reach=1.9, arc=50.0, every=.2, fx=each(('hurt', dict(dmg=7, post=9)), ('bleed', dict(x=12.0))), noise=9.0)}, [])], mode='sustained', time=6.0, cost=18, wait=1, clip='', sound='breaker', seen='with a saw where a hand should be')
ab('tripod', B, 'regular', 'Tripod', 'It unfolds, it looks about, it fires at whoever is after you for sixteen seconds.', 'It cannot move and it does not know when to stop.',
   [('pal', dict(role='turret', mesh='p_tripod', t=16.0, dmg=8.0, post=9.0, every=.9, r=12.0))],
   [('Second leg', 'You can have two.', {'0.max': 2}, []), ('Rivets', 'Every shot slows them.', {'0.fx': each(('slow', dict(k=.55, t=2.0)))}, [])], mode='summon', cost=26, wait=18, clip='tend', sound='place', rank=2, seen='assembling something in the road')
ab('fuse', B, 'regular', 'Blow a Fuse', 'Everything electrical within nine metres goes off. So does anything held together with it: the altered stop for two seconds and their masks crack.', 'You will be standing in the dark too.',
   [('dark', dict()), ('hold', dict(t=2.0)), ('hurt', dict(dmg=6, post=30, mask=3.0)), ('ringed', dict(r=9.0, col='#a0d0ff', t=.5))], [('Main breaker', 'Fourteen metres.', {'reach': 14}, []), ('Earthed', 'It cools you right down.', {}, [('gain', dict(x=60))])], aim='around', reach=9, cost=30, wait=20, clip='heavy', sound='breaker', rank=3)
ab('parts', B, 'regular', 'Spare Parts', 'Mend yourself with what is lying about: somebody who no longer needs theirs, or failing that four nails.', 'It has to come from somewhere.',
   [('parts', dict(hp=45))], [('Upgrade', 'For a minute after, your blows do a fifth more.', {'0.buff': 60.0}, []), ('Bulk order', 'Mends nearly everything.', {'0.hp': 90}, [])], cost=6, wait=8, clip='tend', sound='breaker', rank=2, seen='taking something out of somebody')
ab('hook', B, 'move', 'Tow Hook', 'Fire it at anything solid within sixteen metres, roofs included. It holds. You go.', 'It needs something to bite on.',
   [('grapple', dict(v=15.0))], [('Two-way', 'Aim it at a person and they come instead.', {'0.foe': True}, []), ('Slack', 'No wait at all if it lands you on a roof.', {'0.roof': True}, [])], aim='point', reach=16, cost=14, wait=5, clip='shoot', sound='fork_bolt', seen='going up the side of a house on a wire')
ab('plate', B, 'guard', 'Blast Plate', 'Seven seconds behind plate. A third of the harm gets in, and when it opens the heat you were carrying goes out in all directions.', 'You are slower under it.',
   [me('plate', 7.0, dict(harm=.33, speed=.85), 'noflinch', tint='#805030', vent=True)], [('Hinged', 'You are not slower under it.', {'0.mods.speed': 1.0}, []), ('Furnace door', 'It comes out much hotter.', {'0.vent': 2.0}, [])], cost=10, wait=18, clip='', sound='shell')
ab('redline', B, 'ult', 'Redline', 'Ten seconds with the governor off. Nothing heats you up, you are a third faster, and everyone else looks slow.', 'Then you overheat, all at once.',
   [me('redline', 10.0, dict(speed=1.3, dmg=1.25), 'cool noflinch', tint='#a02010', near=dict(r=14.0, fx=each(('slow', dict(k=.5, t=.4)))), end=[('gain', dict(x=-100))])],
   [('Overbored', 'Sixteen seconds.', {'0.t': 16.0}, []), ('Bypass', 'You do not overheat after.', {'0.end': []}, [])], cost=0, wait=80, rank=6, clip='cheer', sound='breaker', seen='moving faster than you ought to be able to')
# ------------------------------------------------------------------ dream entity
R = 'dream'
ab('paper', R, 'regular', 'Paper Room', 'There was always a wall there. Three metres of it, papered, for ten seconds.', 'It is paper. It just does not know that.',
   [('wall', dict(w=3.4, h=2.6, t=10.0))], [('Four of them', 'A whole small room, wherever you point.', {'0.room': True}, []), ('Load-bearing', 'Twenty-five seconds.', {'0.t': 25.0}, [])], aim='point', reach=12, cost=20, wait=9, clip='throw', sound='paper', seen='putting a wall up in no time')
ab('sandman', R, 'regular', 'Sandman', 'Somebody goes to sleep where they are for ten seconds. A blow wakes them, and lands twice as hard.', 'Not if they have already hit you today. Well: not if they are swinging.',
   [('sleep', dict(t=10.0))], [('Yawning', 'It is catching: everyone within three metres.', {'0.r': 3.2}, []), ('Deep', 'Twenty seconds, and they forget you.', {'0.t': 20.0, '0.forget': True}, [])], aim='foe', reach=11, arc=20, cost=30, wait=14, clip='throw', sound='tune_blue')
ab('rooms', R, 'regular', 'Wrong Room', 'They walk into the next room and it is somewhere else: twenty metres away, facing the wrong way.', 'They will walk back, eventually, and with questions.',
   [('misplace', dict(d=20.0))], [('Wrong house', 'Forty metres.', {'0.d': 40.0}, []), ('Whole party', 'Everybody within four metres of them.', {'0.r': 4.0}, [])], aim='foe', reach=13, arc=20, cost=32, wait=16, clip='hush', sound='door_open', rank=2)
ab('sheep', R, 'regular', 'Counting Sheep', 'Five of them come past, in a hurry. Nobody in the way stays standing.', 'They do not stop for you to get out of the way, but they do not mind you.',
   [('pal', dict(role='run', mesh='p_sheep', n=5, t=2.6, speed=8.0, dmg=6.0, post=50.0, push=4.0))], [('Whole flock', 'Ten.', {'0.n': 10}, []), ('One is black', 'People they knock over stay asleep.', {'0.fx': each(('sleep', dict(t=6.0)))}, [])], mode='summon', cost=26, wait=16, rank=3, clip='wave', sound='roll', seen='with sheep')
ab('cut', R, 'move', 'Jump Cut', 'You were walking there and now you have arrived. Seven metres, through anyone in the way.', 'Not through walls. Somebody would notice the join.',
   [('blink', dict(to='ahead', d=7.0))], [('Double exposure', 'Something that looks like you is still standing where you were.', {}, [('pal', dict(role='body', mesh='me', t=6.0, decoy=True, behind=7.0))]), ('Smash cut', 'Whoever you pass through loses their footing.', {'0.fx': each(('hurt', dict(dmg=8, post=50)))}, [])], cost=14, wait=5, clip='', sound='neon_tick', seen='skipping, like a bad tape')
ab('rewind', R, 'guard', 'Rewind', 'Four seconds ago you were over there, and you were fine. Go back to it.', 'It gives back harm, not what you spent.',
   [('rewind', dict(t=4.0))], [('Longer tape', 'Eight seconds.', {'0.t': 8.0}, []), ('Overwrite', 'Whoever hurt you in that time feels it instead.', {'0.back': True}, [])], cost=30, wait=20, clip='', sound='replay', seen='going backwards')
ab('awake', R, 'ult', 'Wide Awake', 'For nine seconds you are the only one who is. Everyone else moves as if it were the last hour of the night, and you can see all of them.', 'Afterwards you are very tired: no lucidity at all.',
   [me('awake', 9.0, dict(speed=1.05, dmg=1.2), '', near=dict(r=40.0, fx=each(('slow', dict(k=.18, t=.4)))), end=[('gain', dict(x=-100))]), ('reveal', dict(t=9.0, r=40.0))],
   [('Insomnia', 'Fifteen seconds.', {'0.t': 15.0, '1.t': 15.0}, []), ('Coffee', 'You are not tired after.', {'0.end': []}, [])], cost=70, wait=85, rank=6, clip='cheer', sound='tune_white')
# ------------------------------------------------------------------ apparition
G = 'apparition'
ab('sheet', G, 'regular', 'White Sheet', 'Be seen, all at once, on purpose. Everyone within six metres runs.', 'It is the opposite of hiding.',
   [('fear', dict(t=5.0)), ('noise', dict(r=12)), me('sheet', 1.2, dict(expo=3.0), '', tint='#c8c8d8')], [('Under the bed', 'They run for nine seconds, and drop what is in their pockets.', {'0.t': 9.0}, [('rob', dict())]), ('In every window', 'Twelve metres.', {'reach': 12}, [])], aim='around', reach=6.5, cost=25, wait=14, clip='bell_toll', sound='die_coat', seen='in a sheet, except it was not a sheet')
ab('cold', G, 'regular', 'Cold Spot', 'A place where it is January. Whoever stands in it slows down and cannot keep their guard up.', 'Ten seconds. It does not follow you.',
   [('zone', dict(r=3.4, t=10.0, col='#90b0e0', every=.25, fx=each(('slow', dict(k=.4, t=.5)), ('lean', dict(x=16.0)))))], [('Draught', 'Five metres.', {'0.r': 5.0}, []), ('Breath on the glass', 'You are close to invisible inside it.', {'0.mine': dict(flags=['unseen'])}, [])], aim='point', reach=12, cost=18, wait=12, clip='throw', sound='amb_wind')
ab('coat', G, 'regular', 'The Coat', 'Somebody within three metres is wearing you. Walk them about for eight seconds: to everyone else you are them.', 'When you step out they fall over, and they are cross about it.',
   [('ride', dict(t=8.0))], [('Tailored', 'Sixteen seconds.', {'0.t': 16.0}, []), ('Worn out', 'They do not get up for a while, and remember none of it.', {'0.sleep': 10.0}, [])], mode='form', aim='foe', reach=3.4, arc=50, cost=40, wait=22, rank=3, clip='', sound='cloth', seen='getting out of somebody like a coat')
ab('glass', G, 'regular', 'In the Glass', 'Step into the nearest mirror or television and out of another one, the one you are facing.', 'Both have to be real.',
   [('glass', dict(r=60.0))], [('Reflection', 'Whoever is near when you come out freezes.', {}, [('near', dict(r=5.0, fx=each(('hold', dict(t=2.0)))))]), ('Any shiny thing', 'You can start from anywhere. The other end still has to be glass.', {'aim': 'self', 'needs': []}, [])], aim='set', needs='', reach=4.0, cost=20, wait=8, rank=2, clip='', sound='tune_white', seen='climbing out of a television')
ab('puddle', G, 'move', 'Puddle', 'Six seconds as a stain on the floor: quick, silent, nearly unseen, and no door is quite shut.', 'Very bright light puts a stop to it.',
   [me('puddle', 6.0, dict(speed=1.5, expo=.1), 'slip silent nohit low hide stain dark', h=.4, r=.2)], [('Seep', 'Ten seconds.', {'0.t': 10.0}, []), ('Slick', 'Whoever you run under slips.', {'0.near': dict(r=1.0, fx=each(('lean', dict(x=200.0))))}, [])], mode='form', cost=16, wait=9, clip='', sound='hush', seen='draining away')
ab('outline', G, 'guard', 'Outline', 'For two and a half seconds you are only the edge of a person. Blows go through, and so does whoever threw them.', 'Short. Pick the moment.',
   [me('outline', 2.5, {}, 'nohurt', ghost=[.6, .7, 1.2], stumble=60.0)], [('Tracing paper', 'Five seconds.', {'0.t': 5.0}, []), ('Cold hands', 'Whoever swings through you is slow for six seconds.', {'0.chill': each(('slow', dict(k=.45, t=6.0)))}, [])], cost=18, wait=11, clip='', sound='paper', seen='letting a fist go through them')
ab('house', G, 'ult', 'House Arrest', 'For sixteen seconds this building is yours. The doors shut and stay shut, the lights go, and every two seconds something in it takes hold of somebody.', 'Indoors only.',
   [('haunt', dict(t=16.0, every=2.0, hold=2.2, dmg=9.0))], [('Structural', 'Every second.', {'0.every': 1.0}, []), ('Lodger', 'You mend for as long as it lasts.', {'0.heal': 4.0}, [])], needs='indoors', cost=70, wait=85, rank=6, clip='cheer', sound='die_alma', seen='and then the house')
# ------------------------------------------------------------------ mutant
U = 'mutant'
ab('tendril', U, 'regular', 'Tendril', 'It comes out of the wrist and goes through everyone in a line. Half of what it takes, you keep.', 'It does not tell friends from enemies. You have no friends in a line.',
   [('limb', dict(col='#a05060')), ('hurt', dict(dmg=12, post=16, drink=.5))], [('Barbed', 'They bleed after.', {}, [('bleed', dict(x=10.0))]), ('Roots', 'They are held where they stand for a second and a half.', {}, [('hold', dict(t=1.5))])], aim='front', reach=5.5, arc=16, cost=12, wait=4, clip='heavy', sound='swing_heavy', seen='with something coming out of their sleeve')
ab('grow', U, 'regular', 'Growth Spurt', 'Bigger arms until you say stop. Hits harder and reaches further.', 'It eats biomass the whole time.',
   [me('grow', 999, dict(dmg=1.35, post=1.4, reach=1.35, speed=.95), '', size=1.12)], [('Callus', 'A quarter less harm, too.', {'0.mods.harm': .75}, []), ('Efficient', 'Eats half as much.', {'cost': 1.6}, [])], mode='toggle', cost=3.2, wait=2, clip='charge', sound='stagger', rank=2, seen='getting bigger')
ab('spit', U, 'regular', 'Spit', 'It lands, it spreads, and for eight seconds it is a bad place to stand.', 'It smells.',
   [('zone', dict(r=2.4, t=8.0, col='#90a030', every=.5, fx=each(('hurt', dict(dmg=2.5, post=5, quiet=True)), ('slow', dict(k=.55, t=.7))), lob=True))], [('Projectile', 'Three metres and a half wide.', {'0.r': 3.6}, []), ('Digestive', 'What it takes from them, you get.', {'0.drink': .8}, [])], aim='point', reach=13, cost=16, wait=9, clip='throw', sound='act_water', seen='spitting, and the road smoking')
ab('eat', U, 'regular', 'Waste Not', 'Eat something: somebody finished with, or failing that a mint. Biomass, and it mends you.', 'People do not forget seeing it.',
   [('eat', dict(gain=45, hp=25))], [('Marrow', 'Twice the good of it.', {'0.gain': 80, '0.hp': 50}, []), ('You are what', 'For thirty seconds you hit like they did: a quarter harder.', {'0.buff': 30.0}, [])], cost=0, wait=6, clip='tend', sound='stagger', seen='eating what they were eating')
ab('arms', U, 'regular', 'More Arms', 'For fourteen seconds something at your back hits whoever is nearest, whether or not you are.', 'It has its own opinions about who is nearest.',
   [('pal', dict(role='limb', mesh='limb', n=2, t=14.0, dmg=8.0, post=16.0, every=1.0, r=2.6))], [('Four', 'Two more.', {'0.n': 4}, []), ('Catch', 'They stop one blow each.', {'0.block': True}, [])], mode='summon', cost=26, wait=18, rank=3, clip='charge', sound='stagger', seen='with too many arms')
ab('legs', U, 'move', 'Wrong Knees', 'Hold to bend them. Let go, and it is over the fence, or onto the porch roof.', 'You land heavily.',
   [('leap', dict(v=[5.0, 11.0], up=[6.0, 9.5], land=dict(r=2.6, fx=each(('hurt', dict(dmg=10, post=45))))))], [('Grip', 'Jump at a wall and you hold on to it.', {'0.wall': True}, []), ('Soft feet', 'You land without a sound, and it is always a full jump.', {'0.v': 11.0, '0.up': 9.5, '0.quiet': True, 'time': .05}, [])], mode='charged', time=.7, cost=12, wait=4, clip='kneel', sound='mantle', seen='jumping over a house')
ab('shed', U, 'guard', 'Shed', 'Step out backwards and leave the skin. They go on hitting that. You are gone for two seconds.', 'It is your skin. They will describe it.',
   [('pal', dict(role='body', mesh='me', t=8.0, decoy=True)), ('dash', dict(v=9.0, t=.45, back=True)), me('shed', 2.2, dict(expo=.1), 'unseen silent'), ('forget', dict(r=14.0))], [('Still warm', 'The skin bursts when touched.', {'0.pop': dict(r=2.4, fx=each(('hurt', dict(dmg=14, post=50)), ('slow', dict(k=.5, t=4.0))))}, []), ('New growth', 'You come out mended.', {}, [('heal', dict(hp=30))])], cost=18, wait=14, clip='', sound='cloth', seen='climbing out of themselves')
ab('hatch', U, 'ult', 'Hatch', 'Six of them, for eighteen seconds. They are fast, they are hungry, and what they eat goes to you.', 'They are not house-trained.',
   [('pal', dict(role='swarm', mesh='p_hatch', n=6, t=18.0, dmg=5.0, post=8.0, every=.7, speed=6.0, drink=.6))], [('Clutch', 'Ten.', {'0.n': 10}, []), ('Burst', 'Each one goes off when its time is up.', {'0.pop': dict(r=1.6, fx=each(('hurt', dict(dmg=10, post=30))))}, [])], mode='summon', cost=70, wait=80, rank=6, clip='hushed', sound='stagger', seen='with a great many small ones')
# ------------------------------------------------------------------ occultist
O = 'occultist'
ab('seance', O, 'regular', 'Seance', 'Somebody who has been put down gets up again and does as you ask for twenty-five seconds.', 'There must be one near. They only do it once.',
   [('raise', dict(t=25.0, dmg=10.0, post=18.0))], [('Good company', 'Up to three of them.', {'0.n': 3}, []), ('Last words', 'They tell you where everyone is first.', {}, [('reveal', dict(t=15.0, r=35.0))])], mode='summon', aim='dead', reach=8, cost=25, wait=16, clip='hush', sound='tune_white', seen='talking to somebody on the ground, who answered')
ab('price', O, 'regular', 'Name a Price', 'Three coins, on the ground, between you. They take it, and they leave, and they do not come back.', 'Three coins. And they have to be able to count.',
   [('bribe', dict(coins=3))], [('Haggle', 'One coin.', {'0.coins': 1}, []), ('On account', 'No coins. It is added to what you owe.', {'0.coins': 0, 'cost': 40}, [])], aim='foe', reach=9, arc=22, cost=10, wait=10, clip='throw', sound='coin', rank=2, seen='paying somebody to go away')
ab('poppet', O, 'regular', 'Poppet', 'A small one of them, with a pin in it. For fifteen seconds whatever you do to anybody happens to them as well.', 'One at a time.',
   [('link', dict(t=15.0, k=.7))], [('Two pins', 'What is done to you happens to them too.', {'0.back': .6}, []), ('Long stitch', 'Thirty seconds.', {'0.t': 30.0}, [])], aim='foe', reach=16, arc=20, cost=20, wait=12, clip='tend', sound='place')
ab('cards', O, 'move', 'Turned Card', 'Leave a card face down. Use it again, up to a minute later, and you are standing on it.', 'It only knows the one place.',
   [('anchor', dict(t=60.0))], [('Two of a kind', 'You can go back and forth until the minute is up.', {'0.keep': True}, []), ('The Tower', 'Something falls where you were standing.', {'0.fall': each(('hurt', dict(dmg=18, post=60)))}, [])], cost=8, wait=1.5, clip='use', sound='paper')
ab('circle', O, 'guard', 'Chalk Circle', 'Nine seconds inside a line nobody else can step over.', 'You can. That is the difficulty.',
   [('zone', dict(r=2.3, t=9.0, col='#e8e0d0', wall=True, mesh='', chalk=True))], [('Second ring', 'Twice as wide.', {'0.r': 4.2}, []), ('Salt', 'It also mends you while you stay in it.', {'0.mine': dict(heal=5.0, flags=[])}, [])], cost=20, wait=16, clip='garden', sound='place', seen='drawing round themselves in chalk')
ab('grimoire', O, 'ult', 'Read Aloud', 'Four lines, one a second, for as long as you keep reading. They kneel. They burn. The furniture has a go. Then it is very dark and they leave.', 'Stop reading and it stops. Being hit counts as stopping.',
   [('chant', dict(r=9.0))], [('Fine print', 'Being hit does not count.', {'0.firm': True}, []), ('Appendix', 'It starts again from the top.', {'time': 8.4, '0.twice': True}, [])], mode='sustained', time=4.4, cost=14, wait=85, rank=6, clip='', sound='tune_brass', seen='reading out loud from something with a strap on it')
# ------------------------------------------------------------------ the older laws, as abilities
def law(k, cls, slot, rank=1, mode='instant'): ab(k, cls, slot, '', '', '', [], [], mode=mode, law=k, icon='law_' + k, cost=0, rank=rank, clip='', sound='')
for k, s in dict(replay='regular', tilt='regular', standin='regular', swap='move', loose='regular', dark='regular', mirrored='guard', shadow='move', sleep='regular', door='move', moth='regular', watchstop='ult', call='regular', hush='guard').items(): law(k, '', s)
for k, c, s, r in [('wind', H, 'regular', 1), ('mark', S, 'regular', 1), ('snare', S, 'regular', 4), ('limp', D, 'guard', 1), ('wound', M, 'guard', 4), ('light', L, 'move', 1), ('applause', N, 'regular', 4), ('passenger', N, 'regular', 5), ('airwave', B, 'regular', 4), ('nap', R, 'regular', 4), ('look', R, 'regular', 1), ('thin', G, 'move', 4), ('borrow', G, 'regular', 1), ('fetch', U, 'regular', 1), ('kneel', O, 'regular', 1), ('vow', O, 'guard', 4)]: law(k, c, s, r)

def cl(i, title, text, plays, gauge, mods, traits, flaw, paths, clip='', tint='#9080c8'): C.append(dict(id=i, title=title, icon='class_' + i, text=text, plays=plays, gauge=gauge, mods=mods, traits=traits, flaw=flaw, paths=paths, clip=clip, tint=tint))
def tr(i, n, d): return dict(id=i, n=n, d=d)
def pa(i, n, d, evos='', **mods): return dict(id=i, n=n, d=d, evos=evos.split(), mods=mods)
cl('human', 'Human', 'Nobody lent you anything. You have hands, a street that knows you, and whatever is lying about.', 'You last. Trouble makes you braver, residents back you up, and most problems can be talked to.',
   dict(n='Nerve', max=100, start=35, d='Fills when you are seen, hurt, or land a blow. Settles when it is quiet.'), dict(heal=1.4, breath=.95),
   [tr('mints', 'Office mints', 'Medicine works nearly half as well again.'), tr('neighbourly', 'From round here', 'Residents start out trusting you: twice the good will from every favour.')], tr('plain', 'Only human', 'Every borrowed law costs you a fifth more breath.'),
   [pa('p_revenant', 'Revenant', 'Once a day, dying is only a sit-down.', 'revenant'), pa('p_neighbor', 'Good Neighbor', 'Second Wind also talks down anyone who is looking for you but has not found you.', 'neighbor'), pa('p_handy', 'Handy', 'Things you throw or hold up do half as much again, and nerve never settles below half.', 'handy')], '', '#d0a060')
cl('slasher', 'Slasher', 'You are the reason they lock it. You do not hurry and you do not have to.', 'Follow people who do not know it. The longer they do not, the more you can do when they find out.',
   dict(n='Dread', max=100, start=20, d='Fills while someone is near and has not seen you, and with every one you put down. Running wastes it.'), dict(dmg=1.15, expo=1.15, speed=.97),
   [tr('patient', 'Patient', 'Walk instead of running and your steps hardly sound.'), tr('finisher', 'Second look', 'Blows on anyone below a third of their health do half as much again.')], tr('wanted', 'Recognisable', 'People notice you sooner, and you cannot run as far.'),
   [pa('p_slow', 'Slow Walker', 'At a walk you make no sound at all.', 'slow'), pa('p_butcher', 'Butcher\'s Hour', 'Put down the one you marked and the mark moves on by itself, with your breath back.', 'butcher'), pa('p_trapper', 'Trapper', 'Three wires at once, and when one goes you see everyone in the building.', 'trapper bloodhound')], '', '#a03028')
cl('doll', 'Doll', 'Somebody made you, painted you, and left you on a shelf. You come apart, which turns out to be useful.', 'You are not strong. You are in several places, and most of them look like furniture.',
   dict(n='Joints', max=4, start=4, whole=True, d='Four of them. Using one leaves you short until it finds its way back. They mend when you stand still.'), dict(expo=.85, breath=1.12, harm=1.08),
   [tr('shelf', 'Belongs on a shelf', 'Crouch and stay still, and people searching look straight past you.'), tr('light', 'Hollow', 'Falls do not hurt, and crouching hardly slows you.')], tr('brittle', 'Brittle', 'Each missing joint slows you a little, and heavy blows can knock one off.'),
   [pa('p_marionette', 'Marionette', 'Lying limp, you can be dragged along slowly without anyone minding.', 'marionette'), pa('p_porcelain', 'Porcelain', 'Lying limp, the first person to come close gets a fright they feel. Joints mend twice as fast.', 'porcelain'), pa('p_heirloom', 'Heirloom', 'Six joints instead of four.', 'heirloom')], '', '#d890a0')
cl('animatronic', 'Animatronic', 'Eleven years on a stage at a pizza place, two in a lock-up. You still know all the words.', 'Tin takes a beating. Plan the night round where the sockets are.',
   dict(n='Charge', max=100, start=100, d='Does not come back by itself. Stand by a television, radio or lamp, or use House Current.'), dict(harm=.82, noise=1.3, speed=.96),
   [tr('tin', 'Tin', 'Blows land on tin: nearly a fifth less harm, and nails hardly scratch.'), tr('stage', 'Stage doors', 'Shut doors open when you run at them.')], tr('drain', 'Batteries not included', 'Moving runs you down. Flat, you walk like a wardrobe and nothing works.'),
   [pa('p_construct', 'Animated Construct', 'While wound, nothing can make you flinch.', 'construct'), pa('p_clockwork', 'Eight-Day Clock', 'Moving no longer runs you down, and letting go of the spring spends only half of it.', 'clockwork'), pa('p_headliner', 'Headliner', 'Everyone who has to stand and watch you gives you charge.', 'headliner')], '', '#e0c060')
cl('plush', 'Plush', 'Loved nearly to pieces, and then not collected. Soft all the way through.', 'Go up the wall. Take the blow and let it bounce. Be very small, then be very large.',
   dict(n='Stuffing', max=100, start=100, d='Soaks up a third of every blow. Comes back when you rest, faster on a bed, a sofa or a chair.'), dict(noise=.6, dmg=.9),
   [tr('soft', 'Soft', 'Your steps are quieter and no fall hurts.'), tr('fluff', 'Fluff', 'A third of every blow comes out of the stuffing instead of you.')], tr('flammable', 'Keep away from sharp edges', 'Blades and nails do a quarter more to you, and with no stuffing left you hit like a pillow.'),
   [pa('p_comfort', 'Comforter', 'Hug mends you twice as much and puts people to sleep.', 'comfort'), pa('p_grip', 'Climber', 'Walls and ceilings cost half as much, and you are half as fast again on them.', 'grip'), pa('p_overstuffed', 'Overstuffed', 'Half as much stuffing again.', 'overstuffed')], '', '#b89060')
cl('alien', 'Alien', 'Somebody\'s relief operator, from somewhere with less gravity and better pay.', 'Down is a suggestion. Keep to the night, or keep near a television.',
   dict(n='Signal', max=100, start=60, d='Comes in at night, outdoors, and near televisions and radios. Daylight is mostly static.'), dict(law_cost=.85, harm=1.15, grav=.8),
   [tr('low', 'Not from here', 'You weigh less: higher jumps, slower falls, and none of them hurt.'), tr('reception', 'Reception', 'Borrowed laws cost you less breath.')], tr('bruise', 'Bruises like fruit', 'You take more harm from everything, and daylight gives you nothing.'),
   [pa('p_entity', 'Signal Entity', 'While light, you can push off the air once. Signal comes in by day as well.', 'entity'), pa('p_visitor', 'Long Visitor', 'Anyone close by when you go light comes up with you, and is put down hard.', 'visitor'), pa('p_survey', 'Surveyor', 'Taking a sample costs no wait, and people you have sampled show through walls.', 'survey')], '', '#60c8c0')
cl('mastermind', 'Mastermind', 'You have never lifted anything heavier than a telephone. Other people do that.', 'Hire, place, point. You lose the moment somebody gets as far as you.',
   dict(n='Influence', max=100, start=60, d='Grows by itself, faster near residents. Everyone you keep takes up some of it.'), dict(dmg=.75, post=.8, susp=.9),
   [tr('payroll', 'On the payroll', 'Your people wait for you, follow you through doors, and leave when their time is up.'), tr('manners', 'Good manners', 'Residents near you top up your influence.')], tr('desk', 'Desk job', 'Your own blows do a quarter less, and break balance less.'),
   [pa('p_ringmaster', 'Ringmaster', 'The first person to step into your spotlight has to stay there, and a likeness of you stands in it.', 'ringmaster illusion'), pa('p_dual', 'Second Shadow', 'Two shadows get up instead of one, and what they take comes to you.', 'dual symbiote'), pa('p_chair', 'The Chair', 'Your people take up half as much influence.', 'chair')], '', '#8a70c0')
cl('cyborg', 'Cyborg', 'About a third of you is under warranty. The rest was a lorry accident on Route 9.', 'You can do nearly everything, one thing after another, until the needle is in the red.',
   dict(n='Heat', max=100, start=0, fill=True, d='Everything you do adds to it. It falls by itself. Full, you shut down for five seconds with the vents open.'), dict(law_wait=.8, heal=.7, post=1.1),
   [tr('servo', 'Servos', 'You jump higher, and your blows break balance more.'), tr('clockspeed', 'Clock speed', 'Powers come back a fifth sooner.')], tr('vents', 'Runs hot', 'Full heat shuts every power for five seconds, loudly. Medicine hardly takes.'),
   [pa('p_deadfreq', 'Dead Frequency', 'The sets hum a note that hurts whoever comes to look.', 'deadfreq'), pa('p_rerun', 'Rerun', 'Whoever last saw you do something now remembers it as television.', 'rerun'), pa('p_radiator', 'Radiator', 'Heat falls twice as fast.', 'radiator')], '', '#80a0b8')
cl('dream', 'Dream Entity', 'Somebody on this street is asleep, and you are what they are dreaming about.', 'Stay calm and slow and the place does as you say. Panic and it is only a street.',
   dict(n='Lucidity', max=100, start=50, d='Rises when you are still, crouched or walking. Falls when you run or are hurt.'), dict(law_cost=.9, speed=.96, grav=.88),
   [tr('drift', 'Drift', 'You fall a little slowly and your steps are soft.'), tr('unsure', 'Not quite there', 'People take longer to be sure they saw you.')], tr('waking', 'Easily woken', 'Being hurt knocks a quarter of your lucidity out of you.'),
   [pa('p_architect', 'Spatial Architect', 'Spare Room goes where you are looking, and it is wider.', 'architect'), pa('p_nurse', 'Night Nurse', 'Anyone in the Spare Room for three seconds goes to sleep.', 'sleepwalker'), pa('p_witness', 'Witness', 'Look Away works on everyone you can see, and when it ends they fall over.', 'unblinking testimony')], '', '#8070c0')
cl('apparition', 'Apparition', 'There was a person here. Some of it did not get the message.', 'The dark is a door. Being believed in is a meal. Choose when they see you.',
   dict(n='Presence', max=100, start=45, d='Fills while someone is looking at you or afraid, and slowly in the dark. Bright light thins it.'), dict(susp=.8, harm=1.1, noise=.5, dmg=.9),
   [tr('hover', 'No footsteps to speak of', 'Half the noise, and nothing at all when crouched.'), tr('thin', 'Hard to place', 'People need longer to be sure of you.')], tr('faint', 'Faint', 'Under strong light your presence drains and you take more harm.'),
   [pa('p_poltergeist', 'Poltergeist', 'Going through a wall wakes the furniture on the other side.', 'poltergeist'), pa('p_deadair', 'Dead Air', 'Nobody can see or hear you for four seconds after going through a wall.', 'deadair'), pa('p_nobody', 'Nobody', 'The first blow you strike does not spoil a borrowed face, and whatever you do in it was done by them.', 'undefined everybody')], '', '#a0b0d8')
cl('mutant', 'Mutant', 'It started as a rash. The doctor has moved away.', 'Hit, eat, grow. You mend yourself as long as something is feeding it.',
   dict(n='Biomass', max=100, start=40, d='Comes from every blow you land and everything you eat. Turns into health by itself. Starves slowly.'), dict(speed=1.04, dmg=1.05, susp=1.1),
   [tr('regrow', 'Regrowth', 'With biomass in hand, your wounds close by themselves.'), tr('sinew', 'Sinew', 'Every blow you land feeds it.')], tr('hunger', 'Hunger', 'Empty, you slow down and medicine does half. Residents take longer to warm to you.'),
   [pa('p_curator', 'Collector', 'Fetch brings two things at once, and pulls the balance out of anyone it cannot rob.', 'curator magpie'), pa('p_brood', 'Brood', 'Everything you hatch lasts half as long again.', 'brood'), pa('p_regrowth', 'Second Growth', 'You mend twice as fast.', 'regrowth')], '', '#90a040')
cl('occultist', 'Occultist', 'You read the whole contract, including the back. You are the only one who ever has.', 'Everything is on credit. Know how much you owe, and to whom, before you use the last page.',
   dict(n='Debt', max=100, start=0, fill=True, d='Every rite adds to it. It falls slowly, or by ten for each coin you put down. Full, it is collected, from you.'), dict(harm=.95, dmg=.9, post=1.15),
   [tr('ledger', 'Ledger', 'The big rites do not wait for anything but what you owe.'), tr('authority', 'Authority', 'Your blows break balance more.')], tr('collected', 'Collected', 'At a hundred, a third of your health is taken all at once.'),
   [pa('p_falsegod', 'False God', 'Every bent knee gives you breath and takes something off what you owe.', 'falsegod'), pa('p_household', 'Household God', 'When they stand up again they have forgotten why they were cross.', 'household'), pa('p_martyr', 'Protector', 'What strikes you during a vow goes back where it came from, and mends you after.', 'protector martyr')], '', '#c0a050')

# ------------------------------------------------------------------ writing it down
def v(x):
    if isinstance(x, bool): return 'true' if x else 'false'
    if isinstance(x, float) or isinstance(x, int): return repr(x)
    if isinstance(x, str): return json.dumps(x, ensure_ascii=False)
    if isinstance(x, (list, tuple)): return '[' + ', '.join(v(q) for q in x) + ']'
    return '{' + ', '.join('%s: %s' % (v(k), v(q)) for k, q in x.items()) + '}'
def packed(x): return 'PackedStringArray(%s)' % ', '.join(v(q) for q in x)
def save(folder, name, cls, script, body, head=''):
    open(os.path.join(ROOT, folder, name + '.tres'), 'w').write('[gd_resource type="Resource" script_class="%s" format=3]\n\n[ext_resource type="Script" path="res://scripts/powers/%s.gd" id="1"]\n%s\n[resource]\nscript = ExtResource("1")\n%s' % (cls, script, head, body))
for f in ('abilities', 'classes'): shutil.rmtree(os.path.join(ROOT, f), ignore_errors=True); os.makedirs(os.path.join(ROOT, f))
cards = json.load(open(os.path.join(ROOT, '../assets/tex/cards.json'))) + json.load(open(os.path.join(ROOT, '../assets/tex/icons.json')))
for a in A + C: assert a['icon'] in cards, a['icon']
for a in A:
    head = '[ext_resource type="Script" path="res://scripts/powers/effect.gd" id="2"]\n' if a['effects'] else ''
    for i, (op, args) in enumerate(a['effects']): head += '\n[sub_resource type="Resource" id="e%d"]\nscript = ExtResource("2")\nop = %s\nargs = %s\n' % (i, v(op), v(args))
    b = ''
    for k, x in a.items():
        if k in ('classes', 'needs'): b += '%s = %s\n' % (k, packed(x))
        elif k == 'effects':
            if x: b += 'effects = Array[ExtResource("2")]([%s])\n' % ', '.join('SubResource("e%d")' % i for i in range(len(x)))
        elif k == 'branches': b += 'branches = Array[Dictionary](%s)\n' % v([dict(n=n, d=d, set=s, add=each(*add)) for n, d, s, add in x])
        elif k in ('cost', 'breath', 'wait', 'reach', 'arc', 'time'): b += '%s = %s\n' % (k, v(float(x)))
        else: b += '%s = %s\n' % (k, v(x))
    save('abilities', a['id'], 'Ability', 'ability', b, head)
for c in C:
    b = ''
    for k, x in c.items(): b += '%s = %s\n' % (k, 'Array[Dictionary](%s)' % v(x) if k in ('traits', 'paths') else v(x))
    save('classes', c['id'], 'ClassDef', 'class_def', b)
own = [a for a in A if not a['law']]
print('%d classes, %d abilities of their own, %d laws' % (len(C), len(own), len(A) - len(own)))
for c in C: print('  %-12s %s' % (c['id'], ' '.join(a['id'] for a in A if c['id'] in a['classes'])))
