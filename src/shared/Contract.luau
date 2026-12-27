--!strict
-- Names the server puts on instances and the client reads. "Server time" always means
-- workspace:GetServerTimeNow().
--
-- TAG_CREATURE   BasePart, invisible anchored hitbox (wild or in a pen). Attributes:
--                CreatureId: string, State: "Wander" | "Stunned" | "Chase" | "Pen",
--                WakeAt: number? (server time, while Stunned),
--                Trait: string? / Quality: number? / Income: number? (while Pen)
-- TAG_MACHINE    BasePart, core of a mutation machine. Attributes:
--                OwnerUserId: number (0 = nobody), ActiveUntil: number? (server time),
--                Level: number. Beside it is the model "Skin" with the look of the level.
-- TAG_PROMPT     ProximityPrompt that only its owner may see. Attributes:
--                OwnerUserId: number (0 = nobody), Menu: "Mutation" | nil
--                (Menu set = triggering it opens that menu on the client; the prompt of the
--                trader has Menu = "Shop" but no tag and no owner, everyone may use it;
--                "Planets" is the choice of the destination, once the rocket is good enough)
-- TAG_TREADMILL  Model, one per lab. Parts named "Stripe" move while the attribute
--                Active: boolean is true, faster with a higher Level: number.
-- TAG_TRADER     Model, the gun trader. Parts have the attribute Group: "Body" | "Head" |
--                "ArmL" | "ArmR"; its PrimaryPart marks where he stands.
-- TAG_SPINNER    Model that slowly turns around its pivot (guns, helices). Attribute
--                Range: number? = distance up to which it turns,
--                Speed: number? = radians per second.
-- TAG_UPGRADE    Model, floor button with an LED sign; clients draw the sign. Attributes:
--                Title: string, Level: number, Cost: number? (nil = highest level),
--                Next: string? (name of the next look). Its prompt tells the owner. Parts named
--                "Status" take the colour of the state, "Arrow1" to "Arrow3" light up in turn.
-- PEN_AREA, PEN_SIZE   attributes on a creature in a pen: middle of the floor (CFrame) and its
--                size (Vector2). The server only places the hitbox once; every client lets it
--                roam on its own, see PenLife.
-- IN_LAVA        attribute on a character: true while it burns.
-- EVENT_ID, EVENT_CHANGES_AT   attributes of Workspace: id in Config.FUSION_EVENTS or nil, and
--                the server time when the event ends or, without one, when the next one starts.
--
-- Remotes, server -> client:
--   State(snapshot: Types.Snapshot)           full state, at least once per second
--   Notify(text: string, kind: "Info" | "Good" | "Bad")
--   Flight(userId: number, rocket: Model?, seconds: number)
--                                             to everyone; rocket has a PrimaryPart and
--                                             disabled ParticleEmitters named "Flame";
--                                             attributes PadOffset: pivot height above the pad,
--                                             Facing: Vector3 towards the free side
--   Shot(from: Vector3, to: Vector3, hit: boolean, gunId: string)   to everyone
--   MutationResult(creatureId: string, quality: number, trait: string,
--                                             parentA: string, parentB: string)
--   Lightning(position: Vector3, strikeAt: number)   to everyone on the electric planet;
--                                             the server checks at strikeAt who gets hurt
-- Remotes, client -> server:
--   Shoot(target: Vector3)   Mutate(uidA: string, uidB: string)
--   ReleaseCreature(uid: string)   SelectGun(id: string)   buys it, or equips an owned one
--   Teleport(target: "Shop" | "Lab")
--   Launch(planetId: string)   from the own launch pad, needs the right rocket level
--   TrainPress(seconds: number)   seconds since trainingSince at the moment of the press
--   TrainStop()
--   BuyResearch(id: string)   id in Research, only while sitting at the computer
--   LeaveComputer()
--   Cheat(command: "Money" | "Dna" | "Speed" | "ClearCreatures" | "Ultra" | "Look" | "Tier" |
--         "Event" | "Fusion")   Studio only

return table.freeze({
	TAG_CREATURE = "Creature",
	THIEF = "Thief", -- attribute of a creature: user id of the player with its DNA
	TAG_MACHINE = "MutationMachine",
	TAG_PROMPT = "OwnedPrompt",
	TAG_TREADMILL = "Treadmill",
	TAG_TRADER = "GunTrader",
	TAG_SPINNER = "Spinner",
	TAG_UPGRADE = "UpgradeSign",
	IN_LAVA = "InLava",
	EVENT_ID = "FusionEvent",
	EVENT_CHANGES_AT = "FusionEventChangesAt",
	PEN_AREA = "PenArea",
	PEN_SIZE = "PenSize",
	BACKDROP = "Backdrop", -- model with parts named Planet and Asteroid, turned by clients
	TOOL_NAME = "StunGun",
})
