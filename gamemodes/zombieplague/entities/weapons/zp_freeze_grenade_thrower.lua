SWEP.PrintName			= "Freeze Grenade"
SWEP.Author			= "An Mast"
SWEP.Instructions		= "Freeze enemy"
SWEP.Base = "weapon_base"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.UseHands = true
SWEP.DrawAmmo			= true
SWEP.DrawCrosshair		= true

SWEP.Primary.ClipSize		= 1
SWEP.Primary.DefaultClip	= 1
SWEP.Primary.Automatic		= false
SWEP.Primary.Ammo		= "GrenadeHL1"

SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic	= false
SWEP.Secondary.Ammo		= "none"

SWEP.Weight			= 5
SWEP.AutoSwitchTo		= false
SWEP.AutoSwitchFrom		= false

SWEP.Slot			= 5
SWEP.SlotPos			= 5

SWEP.ViewModel			= "models/weapons/cstrike/c_eq_smokegrenade.mdl"
SWEP.WorldModel			= "models/weapons/w_eq_smokegrenade.mdl"

-- SWEP.AlternateSounds = {
-- 	"weapons/bugbait/bugbait_squeeze1.wav",
-- 	"weapons/bugbait/bugbait_squeeze2.wav",
-- 	"weapons/bugbait/bugbait_squeeze3.wav"
-- }
-- SWEP.AlternateSounds = {
-- 	"weapons/bugbait/bugbait_squeeze1.wav",
-- 	"weapons/bugbait/bugbait_squeeze2.wav",
-- 	"weapons/bugbait/bugbait_squeeze3.wav"
-- }

function SWEP:Initialize()
	self.ID = "FreezeGrenade" .. CurTime()
	self:SetHoldType("grenade")

	self.ProjectileMode = TIME_MODE
	self.ProjectileDelay = 1
	-- timer.Create("SetIdle" .. CurTime(), 0.1, 1, function()
	-- 	if IsValid(self) then
	-- 		self:SendWeaponAnim(ACT_VM_IDLE)
	-- 	end
	-- end)
end
function SWEP:PrimaryAttack()
	if not self:CanPrimaryAttack() then return end

	self:SendWeaponAnim(ACT_VM_THROW)
	if IsValid(self:GetOwner()) then
		self:GetOwner():SetAnimation(PLAYER_ATTACK1)
	end
	self:ShootGrenade(false)

	if SERVER then
		timer.Create(self:WeaponReloadIdentifier(), 0.3, 1, function()
			if IsValid(self) and IsValid(self:GetOwner()) then
				if self:Clip1() <= 0 then
					self:GetOwner():StripWeapon(self:GetClass())
				else
					self:SendWeaponAnim(ACT_VM_IDLE)
				end
			end
		end)
	end
end

function SWEP:SecondaryAttack()
	if not self:CanPrimaryAttack() then return end

	self:SendWeaponAnim(ACT_VM_THROW)
	if IsValid(self:GetOwner()) then
		self:GetOwner():SetAnimation(PLAYER_ATTACK1)
	end
	self:ShootGrenade(true)

	if SERVER then
		timer.Create(self:WeaponReloadIdentifier(), 0.3, 1, function()
			if IsValid(self) and IsValid(self:GetOwner()) then
				if self:Clip1() <= 0 then
					self:GetOwner():StripWeapon(self:GetClass())
				else
					self:SendWeaponAnim(ACT_VM_IDLE)
				end
			end
		end)
	end
end

function SWEP:Reload()
	return true
end

-- Thanks https://wiki.facepunch.com/gmod/Chair_Throwing_Gun
function SWEP:ShootGrenade(weak)
	local Owner = self:GetOwner()

	if weak == nil then weak = false end

	if !Owner:IsValid() then return end

	if CLIENT then return end

	local Ent = ents.Create("zp_freeze_grenade")
	Ent:SetOwner(Owner)

	if !Ent:IsValid() then return end

	Ent:SetMode(self.ProjectileMode)
	Ent:SetExplosionDelay(self.ProjectileDelay)
	if self.ProjectileMode == TIME_MODE then
		Ent:Arm()
	end

	local Aimvec = Owner:GetAimVector()
	local Pos = Aimvec * 40
	Pos:Add(Owner:EyePos())
	Ent:SetPos(Pos)
	Ent:Spawn()

	local Phys = Ent:GetPhysicsObject()
	if !Phys:IsValid() then
		Ent:Remove()
		return
	end

	local power = 100
	if weak == false then power = power * 10 end
	Aimvec:Mul(power)
	--Aimvec:Add(VectorRand(-10, 10))
	Phys:ApplyForceCenter( Aimvec )

	self:TakePrimaryAmmo(1)
end

function SWEP:WeaponReloadIdentifier()
	return self.ID .. "Reload"
end

function SWEP:Deploy()
	local owner = self:GetOwner()
	if IsValid(owner) and CurTime() < owner:GetNW2Float("ZP_NoAutoSwitchTime", 0) then
		return false
	end

	if SERVER then
		if self:Clip1() == 0 && !self.Reloading then
			self:Remove()
		end
	end

	timer.Create("SetIdle" .. CurTime(), 0.1, 1, function()
		if IsValid(self) then
			self:SendWeaponAnim(ACT_VM_IDLE)
		end
	end)

	return true
end

function SWEP:Holster()
	self.Reloading = false
	timer.Remove(self:WeaponReloadIdentifier())

	return true
end