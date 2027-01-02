--!strict
-- Names the server puts on instances and the client reads. "Server time" always means
-- workspace:GetServerTimeNow().
--
-- TAG_CREATURE   BasePart, invisible anchored hitbox (wild or in a pen). Attributes:
--                CreatureId: string, State: "Wander" | "Stunned" | "Chase" | "Pen" |
--                "Held" (not anchored, in the hand of a player),
--                WakeAt: number? (server time, while Stunned),
--                Trait: string? / Quality: number? / Income: number? (while Pen or Held),
--                Ufo: boolean? (has the UFO trait, wild or in a pen),
--                SizeId: string? (while Pen or Held: id in Config.SIZES)
-- TAG_MACHINE    BasePart, core of a mutation machine. Attributes:
--                OwnerUserId: number (0 = nobody), ActiveUntil: number? (server time),
--                Level: number. Beside it is the model "Skin" with the look of the level.
-- TAG_PROMPT     ProximityPrompt that only its owner may see. Attributes:
--                OwnerUserId: number (0 = nobody), Menu: "Mutation" | nil
--                (Menu set = triggering it opens that menu on the client; the prompt of the
--                trader has Menu = "Shop" but no tag and no owner, everyone may use it;
--                "Planets" is the choice of the destination)
-- TAG_TREADMILL  Model, one per lab. Parts named "Stripe" move while the attribute
--                Active: boolean is true, faster with a higher Level: number.
-- TAG_TRADER     Model, the gun trader. Parts have the attribute Group: "Body" | "Head" |
--                "ArmL" | "ArmR"; its PrimaryPart marks where he stands.
-- TAG_SELLER     Model, the buyer of creatures and DNA at his stand, made like the gun trader. His prompt has
--                Menu = "Sell", everyone may use it.
-- TAG_SPINNER    Model that slowly turns around its pivot (guns, helices). Attribute
--                Range: number? = distance up to which it turns,
--                Speed: number? = radians per second.
-- TAG_UPGRADE    Model, floor button with an LED sign; clients draw the sign. Attributes:
--                Title: string, Level: number, Cost: number? (nil = highest level),
--                Next: string? (name of the next look). Its prompt tells the owner. Parts named
--                "Status" take the colour of the state, "Arrow1" to "Arrow3" light up in turn.
-- TAG_GUN        Gun on show at the trader (Model) or its price plate (BasePart). Attribute
--                Gun: string = its id; clients blacken what cannot be bought yet, see GunShow.
-- LEAVES_AT      attribute on a wild creature: server time when it despawns; nil while it is stunned
--                with stolen DNA or angry.
-- TAG_LOOK       Model with the simple parts of a thing on a planet, see Kit.look; clients show the
--                finished thing instead. Attributes: Look (name in Shared.WorldPlates), Frame, Scale.
-- TAG_THROWER    Model on a planet that throws something: a monkey, an archer, Zeus. Inside is a
--                model "Arm" whose pivot is the shoulder; clients swing it, see StrikeFx.
-- PEN_AREA, PEN_SIZE   attributes on a creature in a pen: middle of the floor (CFrame) and its
--                size (Vector2). The server only places the hitbox once; every client lets it
--                roam on its own, see PenLife.
-- HARM           attribute on a character: what the ground does to it right now, a key of
--                Hazards.ZONES, nil on harmless ground.
-- UFO_STARTED, UFO_CHANGES_AT   attributes of Workspace: server time when the running UFO event
--                began, nil without one, and the server time when it ends or the next one starts.
-- REBIRTHS       attribute of a player: number, for the title above the head, see Titles.
--
-- Remotes, server -> client:
--   State(snapshot: Types.Snapshot)           full state, at least once per second
--   Storage(creatures: { Types.OwnedCreature })   the inventory, only when it has changed
--   Notify(text: string, kind: "Info" | "Good" | "Bad")
--   Flight(userId: number, rocket: Model?, seconds: number)
--                                             to everyone; rocket has a PrimaryPart and
--                                             disabled ParticleEmitters named "Flame";
--                                             attributes PadOffset: pivot height above the pad,
--                                             Facing: Vector3 towards the free side
--   Shot(from: Vector3, to: Vector3, hit: boolean, gunId: string, userId: number)   to everyone
--   MutationResult(creatureId: string, quality: number, trait: string,
--                                             parentA: string, parentB: string, ufo: boolean,
--                                             size: string)
--   RareSpawn(creatureId: string, ufo: boolean)   to everyone, one of the best of a planet
--   Lightning(position: Vector3, strikeAt: number)   to everyone on the electric planet;
--                                             the server checks at strikeAt who gets hurt
--   Strike(planetId: string, spot: Vector3, from: Vector3, strikeAt: number)   to everyone on that
--                                             planet: something flies from `from` to `spot`, see
--                                             Hazards.STRIKES; the server checks who gets hurt
--   Knock(velocity: Vector3)                  a rolling ball or a tornado hit the player
-- Remotes, client -> server:
--   Shoot(target: Vector3)   Mutate(uidA: string, uidB: string)
--   WheelDone()              the wheel of fortune has stopped or was skipped: mix now
--   ClaimReward(kind: "Play" | "Day", index: number)   index in Rewards.PLAY or Rewards.DAYS
--   StoryDone()              the newcomer has seen the story
--   EquipCreature(uid: string)   from the inventory into the enclosure
--   StoreCreature(uid: string)   back into the inventory
--   EquipBest()
--   HoldCreature(uid: string?)   takes it into the hand, nil puts it away; only at home
--   GiveCreature(userId: number)   gives the one in the hand to a player nearby
--   SellCreatures(uids: { string })   of the inventory, only at the stand
--   SellDna(uids: { string })   from the shelf, only at the stand
--   ReleaseCreature(uid: string)   SelectGun(id: string)   buys it, or equips an owned one
--   Teleport(target: "Shop" | "Lab")
--   Launch(planetId: string)   from the own launch pad, needs the right rocket level
--   SkipFlight()             on the way to a planet: only the last LANDING_SECONDS are left
--   TrainPress(seconds: number)   seconds since trainingSince at the moment of the press
--   TrainStop()
--   SetPace(share: number)   regulator of the own speed, PACE_MIN to 1
--   BuyResearch(id: string)   id in Research, only while sitting at the computer
--   LeaveComputer()
--   SelectSkin(planetId: string)   skin of the lab, only of a planet that is complete in the
--                                             index; an empty text takes it off
--   Cheat(command: "Money" | "Dna" | "Speed" | "ClearCreatures" | "Ultra" | "Look" | "Tier" |
--         "Ufo" | "Rare" | "Title" | "Fusion" | "Index" | "Size" | "Fill" | "Luck" |
--         "Gifts" | "Day" | "Story")   Studio only

return table.freeze({
	TAG_CREATURE = "Creature",
	THIEF = "Thief", -- attribute of a creature: user id of the player with its DNA
	TAG_MACHINE = "MutationMachine",
	TAG_PROMPT = "OwnedPrompt",
	TAG_TREADMILL = "Treadmill",
	TAG_TRADER = "GunTrader",
	TAG_SELLER = "CreatureBuyer",
	TAG_SPINNER = "Spinner",
	TAG_UPGRADE = "UpgradeSign",
	TAG_GUN = "GunExhibit",
	LEAVES_AT = "LeavesAt",
	TAG_THROWER = "Thrower",
	TAG_LOOK = "WorldLook",
	GROUND_PATCH = "GroundPatch",
	HARM = "Harm",
	UFO_STARTED = "UfoStarted",
	UFO_CHANGES_AT = "UfoChangesAt",
	REBIRTHS = "Rebirths",
	PEN_AREA = "PenArea",
	PEN_SIZE = "PenSize",
	BACKDROP = "Backdrop", -- model with parts named Planet and Asteroid, turned by clients
	TOOL_NAME = "StunGun",
	HELD_NAME = "Creature", -- tool with the creature in the hand
})
