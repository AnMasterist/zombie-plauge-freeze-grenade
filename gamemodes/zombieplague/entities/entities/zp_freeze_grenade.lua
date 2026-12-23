AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "zp_grenade_base"
ENT.PrintName = "Zombie Plague Freeze Grenade"
ENT.Author = "The Fire Fuchs"
ENT.Category = "Zombie Plague"
ENT.Mode = EXPLODE_ON_HIT_MODE
ENT.CountSound =  {
	"weapons/bugbait/bugbait_squeeze1.wav",
	"weapons/bugbait/bugbait_squeeze2.wav",
	"items/gift_drop.wav"
}
ENT.Duration = 5
ENT.Radius = 380
ENT.Radius_sqr = 144400
function ENT:Initialize()
	self.BaseClass.Initialize(self)

	self:SetModel("models/weapons/w_eq_smokegrenade_thrown.mdl")
	-- self:SetColor(Color(0, 0, 250))

	if SERVER then
		local color = Color(255, 255, 255)
		self.Trail = util.SpriteTrail(self, 0, color, true, 5, 1, 1, 1 / (15 + 1) * 0.5, "cable/physbeam")
	end
end

function ENT:Explode()
	local ply = self:GetOwner()

	-- self:EmitSound("weapons/bugbait/bugbait_impact1.wav",100, 50, 1,CHAN_AUTO, SND_NOFLAGS, 12)
	-- self:EmitSound("hl1/ambience/port_suckin1.wav",100, 150, 1,CHAN_AUTO, SND_NOFLAGS, 12)
	-- self:EmitSound("physics/nearmiss/whoosh_huge2.wav",100, 50, 1,CHAN_AUTO, SND_NOFLAGS, 12)
	-- ParticleEffectManager:EmitExplosion(50, Color(0, 130, 0), self:GetPos())

	-- for Key, AliveHuman in pairs(RoundManager:GetAliveHumans()) do
	-- 	if self:Visible(AliveHuman) && self:GetPos():DistToSqr(AliveHuman:GetPos()) <= 20000 and !AliveHuman:IsSurvivor() then
	-- 		if !RoundManager:LastHuman() && !RoundManager:IsSpecialRound() then
	-- 			InfectionManager:Infect(AliveHuman, Ply)
	-- 		else
	-- 			AliveHuman:TakeDamage(10000, Ply, self)
	-- 		end
	-- 	end
	-- end
	local wave_eff = EffectData()
	wave_eff:SetOrigin(self:GetPos())
	-- wave_eff:SetRadius(self.Radius/19)
	wave_eff:SetMagnitude(self.Radius/120)
	util.Effect("zp_freeze_wave", wave_eff)
	for _, ply_other in player.Iterator() do
		-- print(ply_other ~= ply, ply_other:Team() ~= ply:Team())
		if ply_other ~= ply and ply_other:IsAlive() and ply_other:Team() ~= ply:Team() and ply_other:GetPos():Distance(self:GetPos()) < self.Radius and self:Visible(ply_other) then
			local time_dur = CurTime()+self.Duration
			FREZEE_SPICOK[ply_other:EntIndex()] = time_dur
			if ply_other:IsOnFire() then
				ply_other:Extinguish()
			end
			timer.Simple(0.1, function ()
				net.Start("zp_effect_freezed_msg")
				net.WriteFloat(time_dur)
				net.Send(ply_other)
			end)
			local data = EffectData()
			data:SetEntity(ply_other)
			data:SetOrigin(ply_other:GetPos())
			data:SetMagnitude(self.Duration)

			util.Effect("zp_freezed_effect", data)
		end
	end
	self:Remove()
end

-- function ENT:OnHit()
-- 	if !self.Armed then
-- 		self:EmitSound("weapons/bugbait/bugbait_impact3.wav")
-- 	end
-- end