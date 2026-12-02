function EFFECT:Init( data )
	local pos = data:GetOrigin()
	-- self.scale_add = 0.08
	self.scale_add = data:GetRadius() > 0 and data:GetRadius() or 0.08
	self.max_scale = data:GetMagnitude() or 2
	self.firsttime = false
	self.time = CurTime()+0.25
	self.wavemodel = ClientsideModel("models/hunter/tubes/tube4x4x025.mdl", RENDERGROUP_STATIC)
	self.wavemodel:SetPos(pos)
	self.wavemodel:Spawn()
	self.wavemodel:SetMaterial("models/props_combine/stasisshield_sheet")
	self.wavemodel:ManipulateBoneScale(self.wavemodel:LookupBone("static_prop"), Vector(0.1, 0.1, 1))
	local sound_list = {"physics/glass/glass_strain3.wav",
	"physics/glass/glass_strain2.wav", "physics/glass/glass_strain4.wav"}
	self:EmitSound(sound_list[math.random(#sound_list)])
end

function EFFECT:Think()
	-- 190 length
	if self.time > CurTime() then
		local scale_edit = self.wavemodel:GetManipulateBoneScale(self.wavemodel:LookupBone("static_prop"))
		local scale_x = math.Clamp(scale_edit.x+self.scale_add, 0.1, self.max_scale)
		local scale_y = math.Clamp(scale_edit.y+self.scale_add, 0.1, self.max_scale)
		self.wavemodel:ManipulateBoneScale(self.wavemodel:LookupBone("static_prop"), Vector(scale_x, scale_y, 2))
	end
	if self.time < CurTime() then
		self.wavemodel:Remove()
		self:Remove()
	end
	return true
end

function EFFECT:Render()
end
