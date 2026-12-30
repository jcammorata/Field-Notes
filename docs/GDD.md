# Field Notes — Game Design Document

Nov 7, 2026 · @Joe Cammorata · Draft

> This file is the master copy of the GDD. Update it here as decisions are made. The claude.ai links below are private to the project owner and are no longer updated.

## At a glance

*Field Notes* is a beautiful, story-driven adventure where kids learn to think like scientists by figuring out the creatures of strange worlds, then use what they learn to restore an ancient treehouse that once guided a great migration between worlds.

|  |  |
| --- | --- |
| Working title | Field Notes |
| Genre | Exploration adventure: light platforming and point-and-click discovery |
| Platform | iOS and Android phones and tablets, landscape |
| Audience | Ages 7–12, with the core experience tuned for 7–10 |
| Engine | Godot |
| Length | 5–8 hours for the main story, more for full journal completion |
| Session length | 10–20 minutes |
| Inspirations | Pajama Sam (discovery and humor), Hollow Knight, Limbo, Maskborne and Tyto (atmosphere and art), Alba and Botanicula (gentle exploration) |
| Unique hook | A personal field journal where kids draw, name and test creatures; understanding a creature is how you progress |

## Pillars and learning goals

Every feature must serve at least one of three pillars; anything that serves none gets rethought or cut.

- **Discovery.** Kids find out how the world works by watching and testing it.
- **Ingenuity.** Kids make things: builds, item combinations, drawings and unexpected solutions.
- **Problem-solving.** Kids reason through puzzles and learn from wrong guesses.

All three rest on one foundation: a beautiful world where mistakes are safe. The pillars diagram lives in the [core game loop doc](https://claude.ai/artifact/Tw9KMmzK6YoGX49a2VmuBR).

What kids should come away with:

- **The scientific method:** observe, guess, test, and treat a wrong guess as useful information.
- **Ecosystems:** food chains, habitats, predator and prey, how changing one thing affects others, and what happens when migrating creatures disappear.
- **Creature behavior and adaptation:** why creatures act as they do. 
- **Simple machines:** levers, pulleys and ramps, through treehouse building.
- **Creative confidence:** their own drawings, names and ideas are part of the game.

## Learning design

Five rules keep the learning honest; the decisions behind them are listed below with proposals to confirm or change.

1. Every creature has a distinct and repeatable behavior. 
2. Journal entries have logs of previous mistakes so kids can trace back to previous entries.
3. Creatures and their science are invented, but they run on real kinds of cause and effect.
4. A science educator reviews the content.
5. Playtests include a simple before-and-after check.

| Area | Decision | Proposal |
| --- | --- | --- |
| Fantasy | What may be fantastical? | The creatures and their science, the beacons, mural doors, blight and ancients. No creature has a real-world cousin. Physics and building stay real |
| Fantasy | How are gray areas framed? | The companion's wings as a kind of metamorphosis; the blight mirroring mold or invasive species |
| Fantasy | Does the journal mark which facts are real-world? | No: every creature fact belongs to the game's worlds, so there is nothing to mark |
| Creature science | What stays real? | The kinds of cause and effect: eating and hunger, light and dark, hiding, being chased, growing up |
| Creature science | What if a creature looks like a real animal? | It differs in big, obviously magical ways, like a toad that floats, never in small, believable ones that could teach a kid something false |
| Creature science | What keeps it science rather than magic? | Every creature follows the same shared rules, so what kids learn about one helps them predict the next |
| Creature science | Who checks each creature? | The science reviewer, before it's built: its cause and effect holds up, and nothing in it could mislead a kid about real animals |
| Ancients' notes | What follows a confirmed fact? | The ancients' pictograph of it, on the back of the stamped card (see The field journal) |
| Ancients' notes | Reading level | None: the notes are pictures |
| Educator review | Who reviews? | A classroom science teacher for age fit, plus a biologist if budget allows, to check that each creature's cause and effect holds up |
| Educator review | When? | Each world at the concept stage, and once before launch |
| Educator review | Curriculum alignment? | Only if selling to schools; the standards depend on the country |
| Playtest check | What is measured? | Reasoning first: can kids predict and test? |
| Playtest check | Format | Three to five picture-based questions, asked aloud |
| Playtest check | When? | At the systems prototype and the vertical slice |
| Playtest check | Consent and data | Written parent permission; answers stored without names |
| Public claims | What does the game promise? | Only what testing supports, such as "learn to think like scientists", and never "learn about animals", since the creatures are invented |

## Story and setting

A kid helps a lost creature home and finds a ruined treehouse that once guided a migration of creatures between worlds. Restoring it room by room makes the kid its next caretaker.

**The opening.** Near the woods by the kid's home, they find a small, clumsy creature that is clearly lost: a young migrator left behind when the migration failed. It is scared and weak. The kid helps it, and by wandering rather than guiding, it leads them to an old tree deep in the woods, where they discover the treehouse ruin together.

**The treehouse.** The ancients built it high in an old tree as a waystation for the migration. Each room holds a beacon, a lantern or signal tied to one world, and the mural doors are the paths between them. The migrating creatures navigated by those beacons, the way real migrating creatures rely on landmarks and the stars.

**What broke.** When the last caretakers left, the treehouse fell into ruin and the beacons went dark one by one. Without them, the migration lost its way. Each world lost the creatures that pollinated its plants and spread its seeds, began to go quiet, and the blight moved in.

**The ancients.** Long ago, a community of naturalists lived in the treehouse as its caretakers, tending its beacons and the paths between worlds and passing the role from one generation to the next. The last generation left to follow the migration, expecting someone to come after them. No one did, for too long. They left carvings, murals, tools and rooms woven into the branches. They are an original culture, framed as fellow scientists, and the game reveals their story only in pieces.

**Creature symbols.** The ancients wrote in pictographs of creatures and behaviors. A symbol becomes readable once the kid understands that creature in real life, revealing clues, hidden doors and story.

**Creature names.** The ancients named every creature, and each name is that creature's symbol. So the kid meets a creature without knowing what it's called: they see its sign, can't read it yet, and give the creature their own name in the meantime. Discovering the creature makes its sign readable, and its name is the last thing they learn about it. That order fits, because a creature's name usually says what makes it special (the Bubble Toad's bubble), so learning it first would give a discovery away.

**The great mural.** A cracked mural at the heart of the treehouse shows the migration cycle. Restored sections become doorways to other worlds.

**The blight.** Shadows, thorns and spores that spread into a weakened world, the way mold or invasive species take hold in a struggling habitat. Restoring a world pushes it back. It is the only thing kids fight.

**The ending.** Each restored room relights its beacon and reconnects its world. In the finale, one large chain reaction across all worlds lights the last beacon, the whole treehouse glows, and the migration finds its way back through it. The kid's own journal pages go up on the empty wall at the end of the ancients' mural, the space they left for the next caretaker.

## Player character

The player is a young naturalist in a carved wooden mask, whom kids can customize, carrying a backpack and a field journal everywhere.

- **The look.** The naturalist wears a round wooden mask with two short ears, diamond eye holes and the crossroads mark, a Y, painted in teal. A big red knitted scarf trails long tails like a cape. A dark coat with pale patterned trim falls to the shins, and leather bracers, gloves and boots mean no skin shows. On their back is a round leather pack, and the lantern hangs from a brass crook that rises over their head, with the same Y on its glass. See the [concept](references/naturalist-concept-mask.png). The teal-cap kid in the prototype is a stand-in until the new rig is built.
- **Customizable.** Kids choose how their naturalist looks, so the hero feels like theirs.
- **The backpack.** Always on screen and always with them. It holds finds such as rope, pulleys, shells and seeds: a front pocket of 3 for quick access and a main compartment of 8. Each pocket holds one kind of thing, as many as the kid finds, with a count on it. A new kind takes the first free pocket in the main compartment (the front pocket's, once that's full); kids choose what rides in the front pocket by dragging things there in the open pack. When every pocket holds something else, a new find bounces off the pack and the backpack button wiggles, with no words. Items can be combined inside it, and silly wrong combinations are their own small mistake loop. Patches, pins and charms earned on the adventure decorate it. A small beacon charm on the backpack returns the kid home at any time. The kid gets it once they're home from their first trip, so the first way back is one they have to find.
- **The field journal.** The kid's personal record of every creature: drawings, names, guesses and confirmed facts. See Mechanics.
- **The silent companion.** The lost young migrator from the opening. It never speaks, follows the kid everywhere, reacts to discoveries, and grows stronger as each world heals, perhaps growing wings by the end. It carries the story's stakes: kids care about the treehouse because they care about it.

## Core loop

Explore a world, figure out its creatures, carry what you find home, and build the treehouse into something that opens the next discovery.

Four nested loops, each rewarding the next:

| Loop | Time | What happens | Reward |
| --- | --- | --- | --- |
| Moment | Seconds | Explore, tap, react | A reaction |
| Discovery | 2–5 minutes | Spot, sketch, guess, test, stamp | A new ability or helper |
| Expedition | One session | Gather, return home, build | A build that opens something |
| Restoration | Whole game | Relight the treehouse beacons | The treehouse glows again |

The discovery loop is the core. Full detail, including an example first session, is in the [core game loop doc](https://claude.ai/artifact/Tw9KMmzK6YoGX49a2VmuBR).

## First-time experience

The first 15 minutes teach every core skill through helping the lost creature, with no text tutorials.

| Minute | What happens | What it teaches |
| --- | --- | --- |
| 0–1 | Dusk in the woods near the kid's home. A small cry. A clumsy young creature is stuck behind a fallen branch. | Moving with the stick |
| 1–2 | A small gap stands between them. The kid jumps across. | Jump |
| 2–4 | The creature is weak and hungry. The kid offers what's nearby: a leaf gets a sniff and a turned-away head, a berry gets eaten. | Use, and the first guess-and-test |
| 4–5 | The journal opens for the first time: "Ruled out" for the leaf, "Confirmed" for the berry. The kid can sketch the creature and name it, or skip. | The journal, stamps, drawing and naming |
| 5–7 | Stronger now, the creature wanders deeper into the woods and the kid follows. Glowing plants and puffballs react along the path. | Tapping the world, following the companion |
| 7–9 | An old tree with a ruined treehouse. The kid climbs up. Inside, the creature sniffs at a carving of its own kind, which the kid can now read: it shows a dark beacon. | Reading the companion's hints, readable symbols |
| 9–10 | The kid relights the first beacon. A mural section glows and opens a doorway. | The treehouse as home, beacons, mural doors |
| 10–14 | The first world. The kid steps out of the mural doorway onto a cliff, hops down into the valley and can't climb back. Bubble Toad's discovery loop, with the companion's hints if needed, gets them up to the rope they need to repair the ancients' zipline back to the doorway. They find a pulley too. | The full discovery loop, the backpack |
| 14–15 | Home through the doorway. The toad's sign lights up on the ancients' mural, and the kid gets the beacon charm, so later trips home are instant. The kid builds a pulley lift, reviews the journal by lamplight, and the creature curls up to sleep. | Building, returning home, a natural stopping point |

Teaching rules:

- No text tutorials. Each control appears when it's needed, with a gentle visual pulse only if the kid hesitates.
- One new idea at a time.
- Nothing in the first 15 minutes can cost progress.
- The first guess-and-test is about the companion: low stakes, and it makes kids care about it before any puzzle.
- The companion's journal page starts here and keeps filling in across the whole game.
- No reading required. Journal prompts can be read aloud.

## Mechanics

The game's systems all exist to turn understanding into abilities, items into builds, and builds into new places to explore.

### Controls

An on-screen analog stick on the left moves the kid; Jump and Use buttons sit on the right. Tapping objects in the world interacts with them directly. Use acts on what's in front of the kid: it picks up an item, holds out the item in hand to a creature, or lays it on something it fits, such as a leaf over a glowing flower. Use on a glowing flower with nothing that fits makes the kid walk up and slap it, and it flinches shut for a moment. Creatures are never slapped. The item in hand is the last one picked up, and a bubble between Use and Jump shows it. Tapping the bubble puts it away: the kid reaches back and drops it in the pack, a quick, small move. The front pocket's three things peek over the bubble's top, and tapping one puts it in hand. Swiping up from the bubble, or holding it, grows the peeks into a fan; sliding to one and letting go puts it in hand while the world keeps going. With an empty hand the bubble shows an empty stitched pocket, never a hand, since the Use button is the hand. Tapping the backpack button opens the whole pack over the paused world: tap a thing to hold it, drag things between pockets, or tap the hand to empty it. Platforming is forgiving: wide ledges, no fall damage, and a fall returns the kid to the last safe spot.

### Discovery and creatures

Each creature has 2–4 facts. Kids spot it, sketch and name it, guess a fact, test it in the world, and get a stamp: orange "Confirmed" or blue "Ruled out." The stamp lands on its card in the journal and is never shown as words out in the world: a small seal in its color, with the item inside, flies from the creature's "?" into the journal button, which glows in that color until the kid opens the journal. The first fact always unlocks traversal; the rest add depth. Spotting is a tap: a round "?" button floats over each creature not yet understood, and tapping it opens the creature's journal page. The first tap is a moment of its own: the world dims around the creature, "New creature!" appears, and the creature's sign in the ancients' writing sketches itself in glowing light where its "?" was. Then the sign flies into the journal and lands as a pencil sketch at the top of the creature's page (see Creature names).

A creature is discovered once its page has three things: the kid's own name for it, a picture of it, and what it eats, confirmed. A badge on the page fills in for each, and so does a pip under the creature's "?" in the world. With all three, the "?" turns into "!" and the page's stamp is ready: the kid presses it, and a round "Discovered" seal slams onto the page. Now the kid can read the creature's sign: it glows, and the creature's name writes itself in beside it ("Now you can read its name!"). Back in the world, the "?" pops away. The kid presses the stamp rather than the game stamping by itself, so the moment is theirs and never interrupts a drawing.

A confirmed fact can unlock traversal, a job the creature does, a follower, a call to play back, a way of blending in, a partnership between creatures, a life cycle, readable ancient symbols, a habitat at home, or a weakness against the blight.

Creatures run on simple shared rules rather than scripts: what attracts them, what scares them, their moods, and their schedule. Rules stay consistent across all worlds, so kids can predict and experiment, and rule collisions create unscripted chain reactions. Most puzzles have more than one solution, and finding an unintended one earns a "Found a new way!" stamp.

Puzzles chain those rules, so knowing one fact is never the whole answer: acting on it takes a second creature's rule. Every step has something to see, a wrong answer can turn out to be the tool for something else, and no step solves itself by accident. The Bubble Toad's puzzle (see The Bubble Toad) is the model.

Food chains are part of the science: a kid can lead glowmoths to a Bubble Toad, which catches one with its tongue. The kid never hurts a creature directly.

### The field journal

The journal has two layers. The game layer records confirmed facts and drives progression. The creative layer is free: drawing with living watercolor, colors caught from the world, sketch mode with an optional tracing outline, naming species, rubbings, pressed specimens and stickers. Wrong guesses stay on the page, crossed out. The game never grades art: discovering a creature asks for a name and a picture, and any real try counts.

Each creature gets a two-page spread. The left page is the kid's: their drawing of the creature and their own name for it, under the creature's sign, sketched at the top of the page, with its name beside it once it's discovered. The right page holds its questions, each with a card for everything the kid has found, then lines for notes. Found means the kid did something: picked an item up, or tapped a small creature that others might eat (its card flies from the creature into the journal button). Seeing something isn't the same as noticing it, so a card never appears on its own. Before testing, kids can circle the card they think is right. When they test it, the stamp lands on that card, so their prediction stays beside the result. Once everything found has been ruled out, the page nudges the kid to look around for more to try. Once the answer is confirmed, the cards that weren't tested fade and close: the question is answered. Kids write by hand with a finger, never by typing.

Tabs on the book's edge switch between the creature pages and the scratch pages: five spreads of lined paper, free for any writing or drawing, open from the very start. The first one opens with "This journal belongs to:", where the kid writes their name by finger. The arrows turn the pages like a real book's: the page lifts, folds over the spine and lands on the other side.

Tapping a confirmed card turns it over to show the ancients' notes on that discovery: their pictograph of it, so kids can check their result against the scientists who came before them. Together, a creature's pictographs make its symbol readable (see Creature symbols). The notes come in with the ancients, after the phase 1 prototype.

### Backpack and building

Kids gather materials in the worlds, combine them, and build at the treehouse workbench. Every build opens something.

| Build | Made from | Opens |
| --- | --- | --- |
| Pulley lift | Rope, pulley, basket | The treehouse's upper level and high ledges |
| Rain-barrel pond | Barrel, lily pad, water | A home for Bubble Toads |
| Moss lantern | Jar, glowmoss, string | Dark paths and night creatures |
| Diving bell | Bucket, glass, rope | Underwater areas |

### The treehouse

The home base, restored room by room. Each restored world reveals a mural section, opens a room with a new tool (lens bench, lantern loft, listening room, lookout) and relights that room's beacon. Kids build habitats that invite understood creatures to live nearby, and decorate rooms with their journal art, caught colors and collected objects. Decorations are earned, never sold.

### The companion

The silent companion makes the kid better at discovering; it never discovers for them.

- **It is the hint system.** Its behavior escalates after missed guesses: first it just follows, then it looks toward something important, then it sniffs or tugs toward it. Kids learn to read their friend the way they read other creatures.
- **It helps with shy creatures.** As a young migrator, other creatures trust it. Some skittish creatures let the kid near only after the companion approaches first.
- **It senses the blight.** It shivers or hides behind the kid when blight is near. It never fights.
- **It responds to the kid's art.** When a drawing is finished, it peeks at it and does a happy wiggle, celebrating without grading.
- **It is a discovery of its own.** Its journal page fills in across the whole game through the same guess-and-test loop: favorite food, fears, what makes it happy.

It gains one ability for each restored world, based on real migrating creatures. Which world grants which is still open.

| Ability | What it does |
| --- | --- |
| Faint glow | Lights a dark corner for a moment |
| Small paws | Squeezes through gaps to fetch items or pull a lever on the other side |
| Homing sense | Senses the direction of hidden mural doors and paths, as real migrators navigate by the Earth's magnetism and the stars |
| A call | Draws nearby creatures closer |
| Wings | Short glides with the kid, late in the game |

Guardrails: it never solves a puzzle on its own, it can't be hurt or lost, and if it falls behind it simply catches up. The one command is tapping a spot to send it there; everything else it does on its own.

### The blight

The only enemies. Kids push blight back with the Use button: a lantern flash, a seed pod or a splash of water. Blight bursts into petals or light rather than dying. Each type has a weakness tied to a creature or build, such as glowmoth light against shadow wisps. A hit knocks the kid back and may drop one backpack item. Encounters last under a minute.

### Mistakes and hints

No lives, no game over, no timers. Wrong guesses are logged as progress and retries take seconds. Hints escalate after misses but never give the answer. Younger players get fewer choices and clearer creature tells.

The first tell needs no misses. A hungry creature notices its food the moment the kid brings it into sight: it turns to it with a quick double take, then keeps watching it. Things it doesn't eat get no reaction, so kids can find out by comparing. Stronger tells, such as the Bubble Toad licking its lips, wait for misses.

## Progression and structure

Knowledge opens the map: kids progress by understanding creatures, not by collecting power-ups.

Each world takes roughly 60–90 minutes and follows the same arc:

1. Arrive through a mural doorway into a world that has gone quiet.
2. Discover its 5–8 creatures (each page stamped "Discovered"), making its symbols readable and its paths open.
3. Solve its keystone puzzle, an ecosystem chain needing several creatures together.
4. Relight the world's beacon, reconnecting it to the treehouse. Color, sound and creatures return.
5. Restore the matching part of home: a mural section and a treehouse room with its tool.
6. Follow the newly revealed mural to the next world.

Cross-world dependencies, such as a diving bell built at home from items found elsewhere, encourage return trips. Travel between the treehouse and any restored world is instant.

Optional depth for curious kids: every fact on every page, look-alike species, rare night creatures, invent-a-creature pages, and naturalist ranks from Junior to Master. None of it is needed to finish the story.

## Worlds

Plan for 4–5 worlds, each a real biome given a fantastical treatment; only the first is drafted so far.

Every world is defined by the same fields. The first world, a mossy pond valley, is filled in as a working draft:

| Field | First world (draft) |
| --- | --- |
| Biome | Mossy pond and river valley |
| Science theme | Food chains and creature behavior |
| Creatures (5–8) | Bubble Toads, glowmoths, Shellbacks, burrowers; more to come |
| Blight | Shadow wisps |
| Keystone puzzle | To be designed |
| Signature build | Pulley lift |
| Treehouse room restored | Lens bench |
| Mood | A dim, deep green forest pond, painted in muted colors: soft fog, giant leaves on stalks, a shaft of warm light, glowing moths. The approved key frame is `references/pond-valley/test-room-k1b.png`. In the game it's lit darker than the key frame, leaning toward a metroidvania's tone: cool teal shadows, a hazier and lighter background for depth, a vignette at the screen's edges, and warm pools of light (the kid's lantern, the shaft, the flower and the moths) that stand out against the dark. |

Candidate biomes for later worlds: rainforest canopy, coral reef and tide pools, desert, frozen tundra, and deep caves. Each should carry a distinct science theme so the worlds teach different things.

### The Bubble Toad

The first world's first creature, and the one the phase 1 prototype is built around (glowmoths fly there too, as part of its puzzle): a grumpy, heavy-lidded orange toad with floppy skin flaps, one buck tooth and a spotted haunch, with a thin, see-through membrane on its back. The concepts are in `references/bubble-toad/`, and the [Bubble Toad art spec](creatures/bubble-toad.md) covers its art.

- **Hungry,** its membrane hangs deflated over its back. A kid who lands on it only gets a squish.
- **Fed,** it snatches a glowmoth out of the air with its tongue. Then its membrane inflates into a big, shimmering bubble and it floats a little off the ground. Landing on it then bounces the kid high.
- **Size:** a little longer than the kid is tall. Floating, its bubble rises higher than the kid can jump, so the kid bounces by hopping onto its back.

#### Its puzzle: up to the ledge

The prototype's one puzzle, and the model for the rest. The kid needs the rope to get home (see below), and it sits on a ledge too high to jump to: the fed toad's bounce is the only way up. Knowing what the toad eats isn't enough: the kid also has to work out how to get its food to it.

1. **The toad wants the moths.** Glowmoths circle a glowing flower on a low ledge, and the hungry toad stares at them. The kid can see what it wants but can't hand it over: glowmoths are creatures, not items, so they can't be picked up. A jump into one makes it flit away and come back. Tapping one notices it: the glowmoth card flies into the journal. After that, taps on the moths go through to the flower they circle.
2. **Glowmoths fly to the brightest light they can see.** The flower outshines the kid's lantern. When the kid comes near, a moth dips toward the lantern, then goes back to the flower: the clue that moths go to light. Slapping the flower (Use with nothing that fits) or tapping it makes it flinch shut for a moment, and the moths swoop toward the lantern, then go back when it opens.
3. **Cover the flower with the leaf.** With the leaf in hand, Use lays it over the flower, which stays dark. Now the lantern is the brightest light the moths can see, and they follow the kid.
4. **Lead them to the toad.** It does a double take, and its tongue snaps one out of the air: "Confirmed" lands on the glowmoth card. It inflates, and the kid bounces up to the rope.

The leaf is the toad's wrong answer too: offered, it gets a turned-away head and "Ruled out". Glowmoths get their card on the toad's page once the kid taps one (or they follow the lantern), so the guess is the kid's own discovery, and kids can circle it before testing. If playtests show the puzzle is too hard for the youngest kids, a slap can keep the flower shut longer: once it stays dark longer than the moths wait before flying to another light, a slap alone sends them to the lantern.

#### The prototype's start and end: the way home

The puzzle sits inside a short trip that starts and ends at a mural doorway, so the prototype is a piece of the story, not just a room.

- **Arrival.** The kid steps out of the mural doorway from the treehouse onto a cliff at the valley's left end, and hops down. The cliff is too high to jump back up, and the kid doesn't have the beacon charm yet, so the way home is in sight but out of reach. That sets the goal without words. The doorway's mural shows where all the worlds meet: paths from glimpses of each world flowing in to the great tree, invented creatures traveling them (never real animals), and an energy the game draws over it, light flowing along the paths.
- **The broken zipline.** From the valley, the kid can see the ancients' zipline: a carved post by the doorway, another on the high ledge, and the snapped line dangling between them. A zipline only runs downhill, so it can bring the kid from the high ledge to the doorway, but never up.
- **The repair.** On the high ledge, the kid uses the rope on the post, the way the leaf goes on the flower. The new line strings across and stays: the kid's patched-together repair, blending with the ancients' work and keeping the way open.
- **The ride home.** The kid rides it across the valley, over the toad and the flower, lands by the doorway and steps through.
- **Home.** A short end at the treehouse. In the pond's room, the ancients' mural shows the pond's creatures as signs, joined by which needs which. The toad's sign lights up, because the kid can read it now, and a thread glows from it to the glowmoth's sign, because the kid found out what the toad eats. The kid's own toad page, with their drawing and name, goes up beside it: the game's finale in miniature. The other signs stay dim, showing what's left to understand before the pond is reconnected. Then the kid can play again.

What the kid carries home is understanding, not an object: the toad's sign, now readable. The rope stays behind as the repaired line.

## Art and audio direction

Wondrous with a touch of mystery: indie atmosphere in the spirit of Hollow Knight, Limbo, Maskborne and Tyto, softened for kids.

- **Worlds.** Dark, soft and tactile, lit by glowing points of interest. Light guides the eye, so anything interactive catches light or glows. Layered depth with foreground silhouettes: each scene is a stack of painted layers that slide slower, soften and sink further into fog the farther back they are, and only the path the kid walks on is in crisp focus, so sharp means touchable. The camera frames the kid low, as in Maskborne: the ground they walk on sits three quarters of the way down the screen, so the world has room above them, and the ground in front of them is a thin lit strip that sinks into dark foliage. Scenes are made through the [world art pipeline](world-art-pipeline.md).
- **Characters.** Sharp, clean line art that stays crisp at any zoom; it's a selling point. Parts are drawn flat with cel shading, and the game's lights add soft, rounded shading, so characters take on each scene's light, including the lantern's glow. Each character is drawn as separate parts made for the rig, not cut out of a concept painting. See the [naturalist art spec](naturalist-art-spec.md).
- **Creatures.** Strong, readable silhouettes that work on small screens, with clear animated "tells" kids can learn to read. They follow the same art rules as the naturalist and are made through the [creature art pipeline](creature-art-pipeline.md). Anything see-through or glowing, such as the Bubble Toad's bubble, is drawn by the game.
- **The journal.** Ink and watercolor on cream paper, like an old naturalist's field guide. Kids' own drawings are part of the look.
- **The ancients.** Woven rope, carved wood, shell mosaics and glowing moss. The kid's patched-together repairs blend with it over time.
- **Time of day.** Dawn, day, dusk and night repaint the same scenes, tie into creature schedules, and stretch each background further.
- **Tone.** More Studio Ghibli than horror. No gore, no frightening deaths.
- **Audio.** Quiet ambient music, rich nature sounds, and a distinct voice or call for every creature, which also feeds the listening-room mechanic. Sound carries much of the atmosphere at low cost.

Art mockups and the time-of-day palettes are on the [art concept canvas](https://claude.ai/artifact/CG4YU4vN8ybTSBhoqjyBDz). Decided: hand-painted 2D, with characters animated as cutout rigs.

### Reference board

References set principles such as light, scale and depth, never designs to copy. Each one records its source, category, what works, what to watch for, and your own notes.

#### Glowing forest floor

![Maskborne: a tiny glowing hero on a soft, mossy forest floor](references/forest.png)

- **Source:** Maskborne
- **Category:** Environment, lighting
- **What works:** The tiny hero is the brightest thing on screen, so it reads instantly. Soft, felt-like textures, a blurred foreground and glowing points of interest give depth without clutter.
- **Watch for:** The small white hero with a dark mask-like face is strongly tied to this game; our naturalist needs its own silhouette.
- **Your notes:** Also like the light casts.

#### Night water

![Maskborne: a large creature with glowing dotted outlines rising from dark water at night](references/night-water.png)

- **Source:** Maskborne
- **Category:** Environment, creatures, lighting
- **What works:** Dotted glowing outlines and bright ripples make a large creature readable in near darkness. Strong silhouettes against a dark sky.
- **Watch for:** Scenes this dark may feel spooky to younger kids; keep a warm light source nearby.
- **Your notes:** Interesting water effect. Kept simple with reflection and ripples.

#### The giant sleeping frog

![Maskborne: a giant sleeping frog lit by shafts of light beside the tiny hero on a lily pad](references/giant-frog.png)

- **Source:** Maskborne
- **Category:** Creatures, scale
- **What works:** A huge, gentle creature beside a tiny hero creates wonder rather than fear. Shafts of light frame it. The hanging carved objects hint at an older culture, which suits the ancients.
- **Watch for:** Hanging masks are a signature motif of this game; the ancients need their own symbols.
- **Your notes:**

#### Misty hall

![Hollow Knight: the hero in a misty, hand-drawn hall with a small corner HUD](references/misty-hall.png)

- **Source:** Hollow Knight
- **Category:** Environment, HUD
- **What works:** Crisp hand-drawn 2D with misty light and layered depth. The HUD stays small in one corner.
- **Watch for:** Its HUD shows health and currency; ours has no health bar. The combat framing doesn't fit.
- **Your notes:**

#### Blurred depth in the rain

![Maskborne: the hero and a glowing creature on a mossy ledge in a dark, rainy forest of giant leaves, with blurred shapes in front and behind](references/blurred-depth.png)

- **Source:** Maskborne
- **Category:** Environment, depth, lighting
- **What works:** Only the path is in focus. Shapes in front of it are blurred and nearly black, and each layer behind it is softer and sinks further into green fog, so the eye goes straight to the hero and the glowing creature. The glow lights the fog around it, mist pools along the ground, and rain falls in the middle distance.
- **Watch for:** A blurred foreground shape crosses right in front of the hero. Ours should stay at the frame's edges, clear of the kid, creatures and their "?" buttons.
- **Your notes:** The background, depth and blur: different stacks of parallax layers.

#### Layered night forest

![Tyto: a glowing owl flying through a purple night forest built from many layers of tree trunks, with dark silhouette platforms in front](references/layered-forest.png)

- **Source:** Tyto
- **Category:** Environment, depth
- **What works:** Many parallax layers of trunks, each one further back lighter, more purple and simpler, so depth reads at a glance. The platforms are the darkest, crispest shapes, so it's always clear what's solid. The warm, glowing owl stands out against the cool forest.
- **Watch for:** Its platforms are flat black. Ours can keep some texture and a lit top edge, so the ground reads as solid but stays soft and tactile.
- **Your notes:** Tone and style, and the way the parallax layers are done.

## UI and HUD

The HUD stays minimal so the world does the talking.

- **In the world:** analog stick (left), Jump and Use buttons (right) with the hand bubble between them, the backpack button (top left, with a dot per pocket that fills as the pack does), a journal button that glows softly when something new is waiting (in a stamp's color, or warm for a hint), and a small location name on arrival. A round "?" button floats over creatures not yet understood: it pops in when the creature first comes into view and sends out a ripple, like a tap, until the kid's first tap, which opens the creature's journal page. Three pips under it light up as the kid does the steps to discovering the creature; with all three it turns into "!", and it pops away once the page is stamped "Discovered". No health bar.
- **Touch sizing:** round buttons about 1 cm across on a phone (Jump a little bigger, the backpack and journal buttons a little smaller). Each has extra touch room around it, so no touch area is under 44 points (Apple's minimum), and most are well over. The floating stick appears where the thumb lands in the lower left, sized for small hands. Controls keep clear of the screen's sides, where phones have notches and rounded corners. A small push on the stick walks slowly.
- **Screen shapes:** the controls sit in the screen's corners, and the rest of the screen stays free for tapping the world. Wider screens show more of the world instead of black bars.
- **The journal:** opens as a two-page spread, with tabs for the creature pages and the scratch pages, and pages that turn like a book's. Each creature's sign is sketched at the top of its page, with its name beside it once it's discovered. Time pauses while drawing.
- **Parent gate:** a press-and-hold check before saving or printing journal pages, and before any settings or links out of the game.
- **Thoughts:** at a few moments the kid thinks a short line in a thought bubble above their head, drawn like a quick sketch in the journal: paper inside, a wobbly ink outline that shifts a little as if hand-drawn, and a trail of little circles down to them, so it reads as a thought, not speech. Thoughts come when a creature turns down an offer or eats, when a clue happens (a moth dips toward the lantern; the flower closes and the moths come toward the light) and when a ledge is too high. Each shows once, for a few seconds, and never stops play. Thoughts point at what to look at, never at the answer.
- **Reading load:** little required text. Icons, stamps and creature behavior carry meaning so early readers can play, with optional read-aloud for journal prompts. Thoughts are short, optional nudges: the game still works for a kid who can't read them yet.

## Business model, privacy and safety

Parents pay, so the game earns their trust first.

**Business model (undecided between):**

- Free first world as a demo, then a one-time unlock for the full game.
- A parent subscription with new worlds or seasonal creatures over time.
- A pitch to Apple Arcade or Netflix Games to fund development.
- School and classroom licenses later, once a teacher view exists.

**Firm rules:**

- No ads and no purchases aimed at kids. Decorations and cosmetics are earned only.
- Kids' drawings, writing and any voice recordings stay on the device.
- No sharing between kids. Saving or printing pages goes through the parent gate.
- Build to meet COPPA and the Apple Kids Category and Google Families rules from day one; confirm details with a privacy professional before launch.

## Technology

Built in Godot with scenes for everything visible and scripts for behavior, the way the engine is designed to be used.

| What | Godot approach |
| --- | --- |
| Worlds, treehouse, player, HUD, journal | Scenes built and arranged in the editor |
| Creatures | One base Creature scene; each species is an inherited scene with its own art and settings |
| Creature rules | Small reusable rule nodes (such as AttractedBy or ScaredByShadow) added to a creature in the editor |
| Creature facts, items, build recipes | Resource files edited in the inspector |
| Journal, backpack, progress | Autoload scripts holding game-wide state |
| Communication between systems | Signals, such as a creature emitting "fact confirmed" for the journal to hear |
| Touch controls | On-screen stick and buttons as UI nodes |

The game is 2D. Characters are cutout rigs: separately drawn parts bound to a skeleton of bones, so arms and legs bend smoothly without seams. They're animated with AnimationPlayer, while code handles secondary motion such as the scarf and lantern swinging. They're lit by Godot's 2D lights: each part has a lighting map (a normal map made from its outline), each scene sets its own ambient and key light, and the lantern is a light too. Each scene's background is a stack of painted depth layers that slide at their own speeds as the camera follows the kid. Their blur is baked into the pictures, so it costs phones nothing, and the game adds the fog, glows and light, so time of day can repaint the same art.

## Production plan

Build in four phases, and don't move on until real kids' play passes each gate.

1. **One-screen prototype:** the player, one Bubble Toad, glowmoths and their glowing flower, a leaf and a rope; the guess-and-test loop and the toad's puzzle, with a journal kids can draw, write and guess in (plus scratch pages) and a toad they can stamp "Discovered"; and a start and end that make it part of the story (arriving through the mural doorway, repairing the zipline home, a short end at the treehouse), and nothing else. *Gate: kids replay it without being asked.*
2. **Systems prototype:** 3–4 creatures with 3–4 rules each, journal stamps and the mistake loop. *Gate: playtesters find unplanned interactions.*
3. **Vertical slice:** the first world polished end to end (journal, backpack, one build, one treehouse room, blight); doubles as the demo and the pitch. *Gate: ready to pitch or release as a demo.*
4. **Full production:** remaining worlds, the finale and polish, then launch on iOS and Android.

Before phase 1, Godot's official "Your first 2D game" tutorial covers the scenes, scripts and signals the prototype needs. A first version of the journal's creative layer comes into phase 1, so the playtest shows whether kids use it: drawing, naming and notes by hand, and circling a guess before testing. The rest of its creative tools and the treehouse (beyond the prototype's short end there) wait until the guess-and-test loop is fun on its own. Glowmoths come into phase 1 as living creatures with one rule (they fly to the brightest light they can see) because the toad's puzzle needs them; their own journal page waits for phase 2.

## Open questions

These decisions are still open and block later production work.

- [ ] Which 4–5 worlds, and which science theme does each carry?
- [x] Hand-painted 2D or stylized 2.5D? Decided: hand-painted 2D.
- [ ] At the end, does the companion leave with the migration, stay with the kid, or migrate and come back to visit?
- [ ] Are backpack items used up by builds, or reusable?
- [ ] Which business model: one-time unlock, subscription, or a platform deal?
- [ ] What is the first world's keystone puzzle?
- [ ] How much can kids customize their naturalist?
- [x] What does the naturalist look like? Decided: a young naturalist in a carved wooden mask, with a big red scarf, a round pack and a crook lantern (see Player character).
- [ ] Which restored world grants which companion ability?
- [ ] Does the companion have an official name for marketing, with kids free to rename it?
