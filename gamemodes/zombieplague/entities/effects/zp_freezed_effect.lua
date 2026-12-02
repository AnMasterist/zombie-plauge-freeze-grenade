local GLASS_MATERIAL = "glass/offwndwb_break"
local SCALE = 1.2
local SHARD_COUNT = 5
local SHARD_LIFETIME = 3

local SHARD_MODELS = {
    "models/gibs/glass_shard01.mdl",
    "models/gibs/glass_shard02.mdl",
    "models/gibs/glass_shard03.mdl",
    "models/gibs/glass_shard04.mdl",
    "models/gibs/glass_shard05.mdl",
    "models/gibs/glass_shard06.mdl"
}
function EFFECT:Init(data)
    self.Ent = data:GetEntity()

    local magnitude = data:GetMagnitude()
    self.Duration = magnitude > 0 and magnitude or 5
    self.DieTime = CurTime() + self.Duration

    if not IsValid(self.Ent) then
        self.Invalid = true
        return
    end

    self.LastPos = self.Ent:GetPos()
    self.Mins = self.Ent:OBBMins()
    self.Maxs = self.Ent:OBBMaxs()
    self.Center = (self.Mins + self.Maxs) * 0.5

    local clone = ClientsideModel(self.Ent:GetModel(), RENDERGROUP_TRANSLUCENT)
    clone:SetParent(self.Ent)
    clone:SetPos(self.Ent:GetPos())
    clone:SetAngles(self.Ent:GetAngles())
    clone:AddEffects(EF_BONEMERGE)
    clone:SetNoDraw(true)
    -- clone:SetMaterial(GLASS_MATERIAL)
    clone:SetMaterial("!freeze_mat_model")
    clone:SetRenderMode(RENDERMODE_TRANSALPHA)
    clone:SetColor(Color(200, 230, 255, 220))
    self.Clone = clone

    local boneScale = Vector(SCALE, SCALE, SCALE)

    for i = 0, clone:GetBoneCount() - 1 do
        clone:ManipulateBoneScale(i, boneScale)
    end

    self:SetPos(self.LastPos)
    self:SetRenderBounds(Vector(-128, -128, -128), Vector(128, 128, 192))
end

function EFFECT:Shatter()
    local pos = self.LastPos
    if not pos then return end

    sound.Play("physics/glass/glass_largesheet_break" .. math.random(1, 3) .. ".wav", pos + Vector(0, 0, 48), 80, 100, 1)

    local half = (self.Maxs - self.Mins) * 0.5 * SCALE

    for i = 1, SHARD_COUNT do
        local spawnPos = pos + self.Center + Vector(
            math.Rand(-half.x, half.x),
            math.Rand(-half.y, half.y),
            math.Rand(-half.z, half.z)
        )

        local shard = ents.CreateClientProp(SHARD_MODELS[math.random(#SHARD_MODELS)])
        if not IsValid(shard) then continue end

        shard:SetPos(spawnPos)
        shard:SetAngles(AngleRand())
        shard:SetModelScale(math.Rand(0.8, 1.6), 0)
        -- shard:SetMaterial(GLASS_MATERIAL)
        shard:SetRenderMode(RENDERMODE_TRANSALPHA)
        shard:SetColor(Color(200, 230, 255, 220))
        shard:Spawn()
        shard:PhysicsInit(SOLID_VPHYSICS)
        shard:SetMoveType(MOVETYPE_VPHYSICS)
        shard:SetSolid(SOLID_VPHYSICS)
        shard:SetCollisionGroup(COLLISION_GROUP_DEBRIS)

        local phys = shard:GetPhysicsObject()

        if IsValid(phys) then
            phys:Wake()
            phys:SetVelocity(VectorRand() * math.Rand(50, 150) + Vector(0, 0, math.Rand(0, 100)))
            phys:AddAngleVelocity(VectorRand() * 200)
        end

        SafeRemoveEntityDelayed(shard, SHARD_LIFETIME)
    end
end

function EFFECT:Think()
    if self.Invalid then return false end

    local ent = self.Ent
    local ent_model = ent:GetModel()

    -- print(self.Clone:GetModel() ~= ent_model)
    if ent_model and self.Clone:GetModel() ~= ent_model then self.Clone:SetModel(ent_model) end
    if not IsValid(ent) or (ent:IsPlayer() and (not ent:Alive() or ent:Team() == TEAM_SPECTATOR) or ent:IsOnFire() ) or CurTime() >= self.DieTime then
        self:Shatter()

        if IsValid(self.Clone) then
            self.Clone:Remove()
        end

        return false
    end

    self.LastPos = ent:GetPos()
    self:SetPos(self.LastPos)

    return true
end

function EFFECT:Render()
    local ent = self.Ent
    local clone = self.Clone
    if not IsValid(ent) or not IsValid(clone) then return end
    if ent == LocalPlayer() and not ent:ShouldDrawLocalPlayer() then return end

    clone:DrawModel()
end