--!strict
-- Pulls the own character up a little under a suction beam and sets it down softly afterwards.

local Players = game:GetService("Players")

local ClientState = require(script.Parent.Parent.ClientState)
local Swarm = require(script.Parent.Swarm)

local HEIGHT = 17 -- of the middle of the character above the ground
local FASTEST_UP, FASTEST_DOWN = 10, 6
local SINK = 11 -- studs per second on the way down
local SINK_SECONDS = 1.8
local STRENGTH = 400 -- studs per second², a bit more than twice the gravity
local STATE_PAUSE = 0.3

type Hold = {
	root: BasePart,
	humanoid: Humanoid,
	attachment: Attachment,
	force: LinearVelocity,
	sinking: number, -- seconds since the beam let go
	nextState: number,
}

local Lift = {}

local hold: Hold? = nil

local function release()
	local current = hold
	if current then
		hold = nil
		current.force:Destroy()
		current.attachment:Destroy()
	end
end
Lift.release = release

-- Only a character that walks around freely in the lobby may be pulled.
local function freeCharacter(): (BasePart?, Humanoid?)
	local snapshot = ClientState.get()
	if
		not snapshot
		or snapshot.location ~= "Lab"
		or snapshot.trainingSince
		or snapshot.atComputer
	then
		return nil, nil
	end
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if
		not root
		or not root:IsA("BasePart")
		or root.Anchored
		or not humanoid
		or humanoid.Health <= 0
		or humanoid.Sit
	then
		return nil, nil
	end
	return root, humanoid
end

local function grab(root: BasePart, humanoid: Humanoid): Hold
	local attachment = Instance.new("Attachment")
	attachment.Name = "UfoLift"
	attachment.Parent = root
	-- Works along the vertical only, so walking out of the beam stays possible.
	local force = Instance.new("LinearVelocity")
	force.Name = "UfoLift"
	force.Attachment0 = attachment
	force.RelativeTo = Enum.ActuatorRelativeTo.World
	force.VelocityConstraintMode = Enum.VelocityConstraintMode.Line
	force.LineDirection = Vector3.yAxis
	force.LineVelocity = 0
	force.MaxForce = root.AssemblyMass * STRENGTH
	force.Parent = root
	return {
		root = root,
		humanoid = humanoid,
		attachment = attachment,
		force = force,
		sinking = 0,
		nextState = 0,
	}
end

-- Height the beam pulls to, nil if the character is not in it.
local function goalOf(position: Vector3, pull: Swarm.Pull): number?
	local beside = (position - pull.top) * Vector3.new(1, 0, 1)
	local goal = math.min(pull.ground + HEIGHT, pull.top.Y - 7)
	if beside.Magnitude > pull.radius then
		return nil
	end
	-- Not through the roof of a lab, and nobody is pushed down from above.
	return if position.Y > pull.ground and position.Y < goal + 3 then goal else nil
end

function Lift.update(pulls: { Swarm.Pull }, dt: number)
	local root, humanoid = freeCharacter()
	local current = hold
	if current and (current.root ~= root or not current.force.Parent) then
		release()
		current = nil
	end
	if not root or not humanoid then
		return
	end

	for _, pull in pulls do
		local goal = goalOf(root.Position, pull)
		if goal then
			local held = current or grab(root, humanoid)
			hold = held
			held.sinking = 0
			held.force.LineVelocity = pull.strength
				* math.clamp((goal - root.Position.Y) * 1.8, -FASTEST_DOWN, FASTEST_UP)
			-- A standing humanoid holds on to the floor until it is told that it falls.
			local now = os.clock()
			if humanoid.FloorMaterial ~= Enum.Material.Air and now >= held.nextState then
				held.nextState = now + STATE_PAUSE
				humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
			end
			return
		end
	end

	if current then
		current.sinking += dt
		current.force.LineVelocity = -SINK
		if current.sinking >= SINK_SECONDS or humanoid.FloorMaterial ~= Enum.Material.Air then
			release()
		end
	end
end

return Lift
