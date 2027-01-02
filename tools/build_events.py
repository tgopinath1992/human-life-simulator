#!/usr/bin/env python3
"""Writes configurations/game.json and localization/en.json from the life events below.
Effects: F family, L learning, W work, H health, R friends, J joy. Edit here, then run this file."""
import json, pathlib, re
R = pathlib.Path(__file__).resolve().parent.parent
AREA = dict(F="family", L="learning", W="work", H="health", R="friends", J="joy")
E = []
def ev(id, art, lo, hi, ask, *choices, needs=(), no=(), low=None, high=None):
    E.append(dict(id=id, art=art, lo=lo, hi=hi, ask=ask, choices=choices, needs=list(needs), no=list(no), low=low or {}, high=high or {}))
# Childhood
ev("first_day","book",4,7,"It is your first day at school, and the gate looks very tall.",("Hold a new friend's hand","R8 J3","","You both cried a little, then shared a biscuit."),("Run straight to the books","L8 J2","","You found one about whales and took it everywhere."))
ev("puppy","puppy",5,16,"A small brown puppy has followed you home in the rain.",("Ask to keep it","J9 H3 F-2","pet","It slept on your feet that night, and every night after."),("Find it a good home","R7 F3","","The family next door said yes. You still visit."),no=["pet"])
ev("kite","kite",5,12,"The wind is strong today and your kite is ready.",("Fly it from the hill","J9 H3","","It went so high that you could not see the tail."),("Teach a younger cousin","F7 J4","","They laughed so much they fell over."))
ev("guitar","guitar",6,18,"Your grandmother's old guitar is in the cupboard.",("Ask her to teach you","J8 F5","music","Three chords, and a whole world opened."),("Listen while she plays","F8","","You still know that song by heart."),no=["music"])
ev("stars","telescope",7,16,"There is a power cut, and the sky is full of stars.",("Ask why they shine","L9 J3","science","One question became a hundred."),("Lie on the roof with your family","F8 J4","","Nobody wanted the lights to come back."),no=["science"])
ev("football","football",6,18,"The neighbourhood team needs one more player.",("Join in","H9 R5","sport","You lost by six goals and could not wait for the next match."),("Keep score","R5 L3","","You became the one everybody trusted to be fair."),no=["sport"])
ev("lie","album",7,13,"You broke a vase, and nobody saw.",("Own up","F8 J-1","honest","They were upset for a minute and proud for a year."),("Blame the wind","F-4 J2","","The wind never argued, but you remembered it."))
ev("garden_seed","plant",5,14,"Your teacher gives everybody one seed.",("Water it each day","L4 J6","","It grew taller than you."),("Plant it with a friend","R7 J3","","You gave it a silly name together."))
ev("new_kid","mugs",7,15,"A new child sits alone at lunch.",("Sit beside them","R9 J3","","They had the best jokes in the whole school."),("Wave and smile","R4 L2","","It was a small thing, and they told you years later that it mattered."))
ev("library","book",8,16,"The library is open all summer.",("Read one book a week","L10 J2","","By August you had been to the sea, the moon and ancient Egypt."),("Go for the cool air and the company","R6 L3","","You whispered so much that you were moved twice."))
ev("fever","apple",4,14,"You are in bed with a fever for a week.",("Let everyone look after you","H5 F6","","Soup, stories and a cold hand on your forehead."),("Draw pictures until it passes","J6 H3","","The wall still has a small blue elephant."))
ev("moving","home",8,17,"Your family is moving to another town.",("Write to your old friends","R6 F2","","One of them kept every letter."),("Explore the new streets","J6 H3","","You found a shortcut, a bakery and a very old cat."))
# Youth
ev("exam","book",14,18,"The big exam is a month away.",("Study every evening","L11 H-3 J-2","","You knew more than you thought."),("Study a little, sleep well","L6 H4","","A calm mind turned out to be worth a few marks."))
ev("band","guitar",14,26,"Some friends want to start a band.",("Play with them","J10 R7 L-2","","Your first show had eleven people. Two of them were asleep."),("Write the songs","J7 L4","","One of them still gets sung at birthdays."),needs=["music"])
ev("final","football",14,28,"It is the last minute of the final and the ball is at your feet.",("Take the shot","H5 J8","","It hit the post, went in, and the whole street heard about it."),("Pass it","R10 J4","","Your friend scored. They never forgot who passed."),needs=["sport"])
ev("science_fair","telescope",13,20,"The science fair needs a project.",("Build a tiny rocket","L8 J6","","It flew for nine seconds. That was enough."),("Measure the local river","L10 R2","","The town used your numbers to clean it."),needs=["science"])
ev("first_job","bag",15,22,"A shop nearby offers you a weekend job.",("Take it","W9 L-2","","Your first pay went on a gift and a very large ice cream."),("Keep weekends free","R6 J5","","You have never regretted one of those Saturdays."))
ev("college","bag",17,21,"It is time to choose what comes next.",("Study further away","L12 F-4","studied","You learned the subject, and also how to cook rice."),("Learn a trade","W10 L4","trade","Your hands became very clever."),("Stay near home and work","W7 F6","","The same street, but now you carried the shopping."),no=["studied","trade"])
ev("crush","mugs",15,24,"Somebody in your class keeps smiling at you.",("Say hello","J8 R4","","You talked about nothing for three hours."),("Smile back","J5 L2","","That was all, and it was lovely."))
ev("trip","key",17,30,"Your friends plan a long trip by train.",("Go with them","R10 J7 W-3","","Nine days, four towns and one lost shoe."),("Go alone","J7 L6","","You found out that you are good company."))
ev("mentor","telescope",16,32,"A teacher offers to spend extra time with you.",("Say yes","L11 W3","","They asked better questions than anybody you had met."),("Bring a friend along","L6 R7","","Learning together made it stick."),high={"L":35})
ev("night_run","apple",16,40,"You feel tired all the time.",("Start walking each morning","H11 J2","","The first week was awful. The second was not."),("Cook proper meals","H8 F3","","You now have opinions about onions."),low={"H":40})
ev("lonely","mugs",16,80,"You notice that you have not laughed with anybody for weeks.",("Call an old friend","R12 J4","","They said they had been about to call you."),("Join a class","R8 L5","","Pottery. You were terrible, and so was everyone else."),low={"R":30})
ev("apology","mugs",16,45,"You had a silly argument with a close friend.",("Say sorry first","R10","","They said it at the same moment."),("Give it time","R3 J2","","It healed slowly, with a small scar."))
# Adult
ev("meet","rings",21,48,"You meet somebody who makes ordinary days feel bright.",("Build a life together","F12 J6","partner","You promised to be kind on the hard days too."),("Stay close friends","R9 J3","","Some loves are friendships, and last just as long."),no=["partner"])
ev("child","cradle",24,46,"You talk about having a child in the family.",("Welcome a child","F14 J5 H-4 W-3","child","So small, so loud, and suddenly the centre of everything."),("Be the favourite aunt or uncle","F6 J6 R3","","You always had the best snacks."),no=["child"])
ev("house","home",25,55,"A small house with a good tree is for sale.",("Make it yours","F8 J4 W-3","house","The roof leaked, and you loved it anyway."),("Keep travelling light","J7 R4","","Everything you owned fitted in two bags."),no=["house"])
ev("promotion","bag",26,55,"You are offered a bigger job.",("Accept it","W12 F-3 H-2","","New desk, new worries, new pride."),("Stay where you are happy","J6 F4","","You had enough, and you knew it."),high={"W":35})
ev("shop","key",26,55,"An empty shop on the corner could be yours.",("Open your own place","W10 J6 H-3","shop","The first customer was your neighbour. The second was a cat."),("Help a friend open theirs","R9 W4","","Your name is written under the counter."),no=["shop"])
ev("late_nights","hourglass",25,58,"Work has eaten every evening this month.",("Leave on time from now on","F7 H6 W-4","","The work was still there in the morning. It always is."),("Finish the big project","W10 H-5","","It was good work, and then you slept for two days."),high={"W":45})
ev("bedtime","book",26,48,"Your child asks for one more story.",("Read one more","F10 J4","","You did all the voices."),("Make one up together","F7 J7","","The dragon was called Kevin."),needs=["child"])
ev("school_play","kite",30,52,"Your child has one line in the school play.",("Be in the front row","F10 W-2","","They said it perfectly, then waved."),("Help make the costumes","F7 J5","","Forty paper leaves. Never again. Well, maybe once."),needs=["child"])
ev("dog_walk","puppy",18,60,"Your dog waits by the door with the lead.",("Take the long way","H8 J5","","You both came home muddy."),("Invite a neighbour","R8 H4","","Now it happens every Sunday."),needs=["pet"])
ev("garden","plant",24,75,"There is a bare patch of earth behind the building.",("Plant a garden","J8 H5","garden","Tomatoes first. Then everything."),("Share it with the street","R10 H3","garden","Everybody argued about carrots, happily."),no=["garden"])
ev("song_again","guitar",28,70,"You find the guitar behind some boxes.",("Play every evening","J10","","Your fingers remembered more than you did."),("Teach somebody small","J6 F6","","Three chords, and a whole world opened for them."),needs=["music"])
ev("help_parent","apple",34,62,"Your parents are getting older and need help.",("Visit each week","F11 W-3","","They told you stories you had never heard."),("Bring them to live nearby","F8 J3 W-2","","There is always soup now."))
ev("storm","home",26,70,"A storm floods the street.",("Open your door to neighbours","R11 F3","","Fourteen people, one stove, and the best night in years."),("Help clear the road","H5 R7","","Your back hurt. Your heart did not."))
ev("class","telescope",35,70,"The local school asks if you will give a talk.",("Talk about what you do","W5 L4 R4","","One child asked forty questions. You saw yourself."),("Show them the stars","L6 J7","","Somebody gasped. That was the whole point."))
ev("check_up","apple",38,72,"The doctor says to take better care of yourself.",("Change your habits","H13 J-1","","Less salt, more walking, better mornings."),("Promise to try","H5 J2","","You did try, on most days."))
ev("reunion","mugs",35,68,"Your old school friends are meeting again.",("Go","R11 J5","","Everybody looked different until they laughed."),("Host it at home","R9 F4 H-1","","They stayed until the birds woke up."))
ev("teach_ride","kite",28,54,"Your child wants to ride a bicycle without help.",("Run beside them","F9 H4","","You let go long before they noticed."),("Cheer from the gate","F6 J5","","One scraped knee and one enormous grin."),needs=["child"])
ev("old_dog","puppy",40,78,"Your old dog sleeps most of the day now.",("Carry it into the sun","F5 J6","","It sighed, and put its head on your foot, just as it always had."),("Cook its favourite meal","J7","","It ate every bit, and then looked for more."),needs=["pet"])
ev("rest","hourglass",30,70,"You have a completely free week, the first in years.",("Do nothing at all","J9 H5","","You watched an ant for an hour. Excellent ant."),("See somewhere new","J7 L5","","You came home with a stone and a recipe."))
# Later life
ev("retire","bag",58,66,"It is time to think about stopping work.",("Stop and rest","J8 H6 W-6","","On the first Monday you woke at six, smiled, and slept again."),("Keep a few mornings","W5 R5","","They would not have known where the keys were anyway."))
ev("grandchild","cradle",54,80,"A grandchild arrives.",("Hold them first","F12 J6","","They held your finger, and would not let go."),("Plant a tree for them","F8 H3 J4","","It will be taller than the house one day."),needs=["child"])
ev("letters","album",60,90,"You find a box of old letters.",("Read them all","J8 F4","","You had forgotten how brave you were."),("Answer one at last","R10","","The reply came in two weeks, in the same handwriting."))
ev("recipe","mugs",58,90,"Everybody keeps asking for your recipe.",("Write it down","F8 L3","","It says: until it smells right."),("Cook it with them","F7 R5 J3","","The kitchen needed a whole day to recover."))
ev("morning_group","football",58,88,"A group does exercises in the park at sunrise.",("Join them","H10 R6","","You are the youngest there. Just."),("Bring them tea","R9 J3","","You became the most popular person in the park."))
ev("new_thing","telescope",62,90,"A class for beginners starts next week.",("Learn to paint","J9 L5","","Your first mango looked like a potato. The tenth did not."),("Learn to use the new machines","L9 F4","","Now you send far too many pictures."))
ev("advice","key",64,92,"A young neighbour asks what matters most.",("Tell them a story","R7 J5","","They wrote it down. You pretended not to see."),("Ask what they think","R9 L3","","They already knew. They only needed to hear it aloud."))
ev("bench","plant",68,95,"The evening is warm, and the bench is free.",("Sit with somebody you love","F9 J5","","You did not say much. You did not need to."),("Listen to the birds","J8 H4","","The same song as when you were small."))
ev("album_page","album",66,95,"There is one empty page left in the album.",("Take a picture of everybody","F10 R4","","Somebody blinked. It is perfect."),("Leave it for the next story","J9","","Some pages are not yours to fill."))
# Any time in between
ev("rain_walk","apple",18,70,"It starts to rain, and you have no umbrella.",("Walk home slowly","J8 H3","","You arrived soaked, and oddly happy."),("Share a shop doorway","R7 J2","","Two strangers, one packet of peanuts, forty minutes."))
ev("wedding","mugs",20,60,"An old friend is getting married far away.",("Go, whatever it takes","R10 J3 W-2","","Two buses and a boat. You danced in borrowed shoes."),("Send something made by hand","R6 L2","","It still hangs in their hallway."))
ev("bad_boss","bag",22,58,"Somebody at work takes the credit for your idea.",("Speak up kindly","W7 R2","","The room went quiet, and then your name went on it."),("Let the next idea answer","W5 L4","","The next one was better anyway."),high={"W":20})
ev("language","book",20,72,"You keep hearing a language you do not know.",("Learn it","L10 R3","","You ordered lunch and received a chair. You kept going."),("Learn its songs","J8 L3","","You had no idea what they meant. They were wonderful."))
ev("family_photo","album",24,70,"The whole family is together for one afternoon.",("Cook for everybody","F10 H-1","","There were not enough plates, and nobody minded."),("Ask the oldest for stories","F7 L4","","You wrote three of them down on a paper bag."))
ev("volunteer","apple",22,76,"The clinic down the road needs helpers.",("Give one morning a week","R7 J5","","You were thanked by people who had very little time to say it."),("Help them raise money","W4 R6","","A cake sale. You ate most of the evidence."))
ev("broken_arm","apple",18,66,"You fall off a ladder and break your arm.",("Let friends help","R8 H-2","","You discovered who makes the best rice."),("Learn to write with the other hand","L7 H-2 J2","","Your shopping lists looked like spiders."))
ev("night_sky","telescope",26,80,"There is a shower of shooting stars tonight.",("Wake everybody up","F8 J5","","They complained until the first one fell."),("Watch alone","J9","","You counted to thirty and forgot to make a wish."))
ev("mango","plant",22,85,"The mango tree gave far too many mangoes this year.",("Give them to the whole street","R9 J2","","You got nine jars of pickle back."),("Make jam with the family","F8 J3","","The kitchen was sticky until winter."))
ev("market","mugs",28,82,"You see a stranger trying to carry too much at the market.",("Carry half","R7 H2","","They lived four doors away. All those years."),("Find them a cart","R4 J4","","It had one bad wheel, and you both laughed the whole way."))
ev("old_teacher","book",24,58,"You meet the teacher who once believed in you.",("Say thank you","R6 J6","","They remembered your handwriting."),("Ask one more question","L9","","They still answered with another question."))
ev("marathon","football",24,62,"There is a charity run in the spring.",("Train for it","H11 J2","","You came four hundred and sixth, and told everybody."),("Cheer with a drum","R7 J5","","Runners still talk about the drum."))
ev("sea","kite",6,90,"You have one whole day by the sea.",("Swim","H6 J7","","The water was cold for a second and perfect after that."),("Build a castle","J7 F4","","It had a moat, two towers and a crab."))
ev("lost_wallet","key",16,84,"You find a wallet on the pavement.",("Take it to its owner","R6 J4","honest","Inside was one old photograph. That was what they wanted back."),("Hand it in","J4 L1","","You never heard what happened, and that was fine."))
ev("power_cut","hourglass",22,88,"The lights are out for the whole evening.",("Tell stories by candle","F8 J4","","The shadows helped with the scary parts."),("Go out and talk","R8 J2","","The whole street was sitting on its steps."))
ev("museum","telescope",12,90,"The museum is free today.",("Read every label","L9","","You now know a great deal about spoons."),("Make up the stories","J8","","The king with the small nose was your favourite."))
ev("train_friend","mugs",26,88,"The person beside you on the train starts to talk.",("Talk all the way","R8 J3","","You missed your stop. Both of you."),("Share your food","R6 F2","","They gave you half an orange in return."))
ev("repair","key",28,90,"The old chair is broken again.",("Fix it yourself","L5 J6","","It leans a little. So do you."),("Fix it with somebody young","F7 L3","","They hammered one thumb, and asked to do the other chair."))
ev("birthday","home",30,92,"Everybody has forgotten your birthday. Or so it seems.",("Go home as usual","J7 F6","","Nineteen people were hiding in one small kitchen."),("Invite people yourself","R9 J3","","It is easier than waiting, and there was more cake."))
ev("choir","guitar",36,92,"The choir needs one more voice.",("Sing loudly","J8 R5","","You were asked, very kindly, to stand at the back."),("Turn the pages","R7 L2","","You only dropped them once."))
ev("song_taught","guitar",60,95,"Somebody hums a tune you have not heard for fifty years.",("Sing the rest","J10","","Every word was still there."),("Ask where they learned it","F5 R6","","It had come from you, by a very long road."))
ev("slow_morning","mugs",66,95,"There is nowhere you need to be this morning.",("Make tea for two","F7 J4","","It was still hot when they came in."),("Walk to the corner and back","H7 J3","","Eleven people said good morning."))
ev("garden_gift","plant",64,95,"A child next door asks for a seed.",("Give them the best one","R7 J5","","Your teacher once did the same."),("Plant it together","J6 H4","","They gave it a silly name."))
ev("quiet","hourglass",4,99,"A quiet stretch of time goes by.",("Enjoy it","J4 H3","","Nothing happened, and it was good."),("Spend it with others","R4 F3","","The ordinary days turned out to be the ones you kept."))

def fx(s): return {AREA[m[0]]: int(m[1:]) for m in s.split()}
cfg = {"areas": list(AREA.values()), "turn_years": 2, "start_age": 4, "work_age": 14, "start": 30, "decay": 4.6, "gain": 9.0,
 "stages": [{"id": "childhood", "from": 0, "time": 3}, {"id": "youth", "from": 13, "time": 4}, {"id": "adult", "from": 25, "time": 5}, {"id": "elder", "from": 60, "time": 4}],
 "things": {"pet": "puppy", "music": "guitar", "sport": "football", "science": "telescope", "partner": "rings", "child": "cradle", "house": "home", "shop": "key", "garden": "plant"},
 "heirlooms": {"family": "album", "learning": "book", "work": "bag", "health": "apple", "friends": "mugs", "joy": "kite"},
 "events": [dict(id=e["id"], art=e["art"], lo=e["lo"], hi=e["hi"], needs=e["needs"], no=e["no"], low={AREA[k]: v for k, v in e["low"].items()}, high={AREA[k]: v for k, v in e["high"].items()}, choices=[dict(fx=fx(c[1]), flag=c[2]) for c in e["choices"]]) for e in E],
 "achievements": [dict(id=a, stat=s, goal=g) for a, s, g in (("life", "lives", 1), ("three", "lives", 3), ("ninety", "age", 90), ("balance", "balance", 1), ("stories", "seen", 60), ("heirlooms", "heirlooms", 6))]}
(R / "configurations/game.json").write_text(json.dumps(cfg, indent=1))
T = {"app.name": "Human Life Simulator", "app.tagline": "Live a full life, then carry it into the next generation.",
"tab.life": "Life", "tab.album": "Album", "tab.family": "Family", "tab.more": "More",
"ui.ok": "Continue", "ui.cancel": "Not now", "ui.on": "On", "ui.off": "Off", "ui.max": "Max",
"area.family": "Family", "area.learning": "Learning", "area.work": "Work", "area.health": "Health", "area.friends": "Friends", "area.joy": "Joy",
"stage.childhood": "Childhood", "stage.youth": "Youth", "stage.adult": "Grown up", "stage.elder": "Later years",
"hud.age": "Age {n}", "hud.gen": "Life {n}", "life.left": "You have {n} pieces of time. Where will they go?", "life.left1": "One piece of time left", "life.ready": "Your time is planned", "life.go": "Live the next two years", "life.less": "Take one piece of time from {n}", "life.more": "Give one piece of time to {n}", "life.later": "From age {n}",
"album.empty": "Your memories will appear here.", "album.age": "Age {n}",
"family.now": "This is life {n} in your family story.", "family.none": "When this life is complete, you choose something to pass on.", "family.line": "Life {n} · lived to {a}", "family.heirlooms": "Passed down", "family.heirloom.info": "Each new life starts with more {n}",
"heir.family": "The photo album", "heir.learning": "The worn book", "heir.work": "The old work bag", "heir.health": "The apple tree", "heir.friends": "The two mugs", "heir.joy": "The bright kite",
"end.small": "A whole life", "end.title": "{n} good years", "end.pass": "Choose what to pass on", "end.pass.info": "The next life in your family starts with a little more of it.", "end.next": "A new life begins",
"sum.family": "You were the one everybody came home to", "sum.learning": "You never stopped asking why", "sum.work": "You built things that lasted", "sum.health": "You were strong and steady", "sum.friends": "Your table was always full of friends", "sum.joy": "You knew how to enjoy a day", "sum.and": "{a}. {b}. You kept {n} memories.", "sum.things": "You leave behind {n}.",
"thing.pet": "a loyal dog", "thing.music": "music", "thing.sport": "a love of the game", "thing.science": "a telescope", "thing.partner": "a great love", "thing.child": "a family", "thing.house": "a home", "thing.shop": "a shop on the corner", "thing.garden": "a garden",
"more.achievements": "Achievements", "more.settings": "Settings", "more.reset": "Delete progress", "more.version": "Version {v}", "reset.info": "This deletes your saved game on this device. It cannot be undone.", "reset.yes": "Delete it",
"set.sound": "Sounds", "set.music": "Background sound", "set.haptics": "Vibration", "set.reduced_motion": "Less movement", "set.high_contrast": "High contrast", "set.large_text": "Larger text",
"ach.life": "A whole life", "ach.three": "Three generations", "ach.ninety": "Ninety years", "ach.balance": "A bit of everything", "ach.stories": "60 different stories", "ach.heirlooms": "Every heirloom"}
for e in E:
    T["ev." + e["id"]] = e["ask"]
    for i, c in enumerate(e["choices"]):
        T[f"ev.{e['id']}.{i}"] = c[0]; T[f"ev.{e['id']}.{i}.r"] = c[3]
(R / "localization/en.json").write_text(json.dumps(T, indent=1, ensure_ascii=False))
print(len(E), "events")
