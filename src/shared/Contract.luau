--!strict
-- Names the server puts on instances and the client reads. "Server time" always means
-- workspace:GetServerTimeNow().
--
-- TAG_CREATURE   BasePart, invisible anchored hitbox (wild or in a pen). Attributes:
--                CreatureId: string, State: "Wander" | "Stunned" | "Chase" | "Pen",
--                WakeAt: number? (server time, while Stunned),
--                Trait: string? / Quality: number? / Income: number? (while Pen)
-- TAG_MACHINE    BasePart, core of a mutation machine. Attributes:
--                OwnerUserId: number (0 = nobody), ActiveUntil: number? (server time)
-- TAG_PROMPT     ProximityPrompt that only its owner may see. Attributes:
--                OwnerUserId: number (0 = nobody), Menu: "Mutation" | nil
--                (Menu set = triggering it opens that menu on the client; the prompt of the
--                trader has Menu = "Shop" but no tag and no owner, everyone may use it)
-- TAG_TREADMILL  Model, one per lab. Parts named "Stripe" move while the attribute
--                Active: boolean is true, faster with a higher Level: number.
-- TAG_TRADER     Model, the gun trader. Parts have the attribute Group: "Body" | "Head" |
--                "ArmL" | "ArmR"; its PrimaryPart marks where he stands.
-- TAG_SPINNER    Model that slowly turns around its pivot (guns, helices). Attribute
--                Range: number? = distance up to which it turns,
--                Speed: number? = radians per second.
-- IN_LAVA        attribute on a character: true while it burns.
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
--   MutationResult(creatureId: string, quality: number, trait: string)
-- Remotes, client -> server:
--   Shoot(target: Vector3)   Mutate(uidA: string, uidB: string)
--   ReleaseCreature(uid: string)   SelectGun(id: string)   buys it, or equips an owned one
--   Teleport(target: "Shop" | "Lab")
--   TrainPress(seconds: number)   seconds since trainingSince at the moment of the press
--   TrainStop()
--   Cheat(command: "Money" | "Dna" | "Speed" | "ClearCreatures" | "Ultra" | "Look")   Studio only

return table.freeze({
	TAG_CREATURE = "Creature",
	TAG_MACHINE = "MutationMachine",
	TAG_PROMPT = "OwnedPrompt",
	TAG_TREADMILL = "Treadmill",
	TAG_TRADER = "GunTrader",
	TAG_SPINNER = "Spinner",
	IN_LAVA = "InLava",
	BACKDROP = "Backdrop", -- model with parts named Planet and Asteroid, turned by clients
	TOOL_NAME = "StunGun",
})
