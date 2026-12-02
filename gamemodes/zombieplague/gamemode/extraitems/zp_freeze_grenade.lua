ExtraItem.ID = "ZPFreezeGrenade"
ExtraItem.Name = "ExtraItemFreezeGrenadeName"
ExtraItem.Price = 4
ExtraItem.Order = 3
function ExtraItem:OnBuy(ply)
	local Weap = ply:GetWeapon("zp_freeze_grenade_thrower")
	if IsValid(Weap) then
		Weap:SetClip1(Weap:Clip1() + 1)
	else
		ply:Give("zp_freeze_grenade_thrower")
	end
end