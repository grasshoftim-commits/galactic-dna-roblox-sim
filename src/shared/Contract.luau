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
--                OwnerUserId: number (0 = nobody), Menu: "Mutation" | "Upgrade" | nil
--                (Menu set = triggering it opens that menu on the client)
--
-- Remotes, server -> client:
--   State(snapshot: Types.Snapshot)           full state, at least once per second
--   Notify(text: string, kind: "Info" | "Good" | "Bad")
--   Flight(userId: number, rocket: Model?, seconds: number)
--                                             to everyone; rocket has a PrimaryPart and
--                                             disabled ParticleEmitters named "Flame"
--   Shot(from: Vector3, to: Vector3, hit: boolean)   to everyone
--   MutationResult(creatureId: string, quality: number, trait: string)
-- Remotes, client -> server:
--   Shoot(target: Vector3)   Mutate(uidA: string, uidB: string)
--   ReleaseCreature(uid: string)   UpgradeStun()
--   Cheat(command: "Money" | "Dna" | "ClearCreatures")   Studio only

return table.freeze({
	TAG_CREATURE = "Creature",
	TAG_MACHINE = "MutationMachine",
	TAG_PROMPT = "OwnedPrompt",
	TOOL_NAME = "StunGun",
})
