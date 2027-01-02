--!strict
-- While the player has a creature in the hand: a card that says so, and a button at every other player
-- nearby to give it away. The server checks everything again.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClientState = require(script.Parent.Parent.ClientState)
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local Net = require(Shared.Net)
local Stock = require(Shared.Util.Stock)
local Ui = require(script.Parent.Parent.Ui)

local COLORS = Ui.COLORS
local PROMPT_NAME = "GivePrompt"
local HOLD_SECONDS = 0.8 -- long enough that nobody gives something away by accident
local CHECK_SECONDS = 0.5

local Presents = {}

local card: Frame
local label: TextLabel
local shownUid: string? = nil
local prompts: { [Player]: ProximityPrompt } = {}

local function dropPrompt(player: Player)
	local prompt = prompts[player]
	if prompt then
		prompts[player] = nil
		prompt:Destroy()
	end
end

local function offer(player: Player, name: string)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local prompt = prompts[player]
	if prompt and prompt.Parent ~= root then
		dropPrompt(player)
		prompt = nil :: any
	end
	if not root then
		return
	end
	if not prompt then
		prompt = Instance.new("ProximityPrompt")
		prompt.Name = PROMPT_NAME
		prompt.HoldDuration = HOLD_SECONDS
		prompt.KeyboardKeyCode = Enum.KeyCode.E
		prompt.MaxActivationDistance = Config.GIVE_RANGE - 3
		prompt.RequiresLineOfSight = false
		prompt.Triggered:Connect(function()
			Net.event("GiveCreature"):FireServer(player.UserId)
		end)
		prompt.Parent = root
		prompts[player] = prompt
	end
	prompt.ActionText = `{name} verschenken`
	prompt.ObjectText = player.DisplayName
end

local function update()
	local snapshot = ClientState.get()
	local uid = snapshot and snapshot.holding
	local creature = if snapshot and uid then Stock.find(snapshot, uid) else nil
	card.Visible = creature ~= nil
	if not creature then
		shownUid = nil
		for player in prompts do
			dropPrompt(player)
		end
		return
	end
	local name = Creatures.get(creature.creatureId).name
	if shownUid ~= uid then
		shownUid = uid
		label.Text = `🐾 {name} ist in deiner Hand. Geh zu einem Spieler und verschenke sie!`
		Ui.popIn(card, 0.6)
	end
	for _, player in Players:GetPlayers() do
		if player ~= Players.LocalPlayer then
			offer(player, name)
		end
	end
end

function Presents.start()
	local gui = Ui.screen("Presents", 12)
	card = Ui.tile({
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromOffset(430, 74),
		Visible = false,
		Parent = gui,
	}, COLORS.pink)
	label = Ui.tileLabel("", 20, {
		Position = UDim2.fromOffset(12, 6),
		Size = UDim2.new(1, -148, 1, -18),
		TextWrapped = true,
		ZIndex = 3,
		Parent = card,
	})
	Ui.button("Weglegen", COLORS.raised, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.46, 0),
		Size = UDim2.fromOffset(118, 46),
		ZIndex = 3,
		Parent = card,
	}, function()
		Net.event("HoldCreature"):FireServer()
	end)
	Ui.onOrientation(gui, function(portrait)
		card.Position = if portrait then UDim2.fromScale(0.5, 0.74) else UDim2.new(0.5, 0, 1, -84)
		card.Size = UDim2.fromOffset(if portrait then 340 else 430, 74)
	end)
	Players.PlayerRemoving:Connect(dropPrompt)
	ClientState.observe(update)
	-- Characters come and go between two snapshots.
	while true do
		task.wait(CHECK_SECONDS)
		if shownUid then
			update()
		end
	end
end

return Presents
