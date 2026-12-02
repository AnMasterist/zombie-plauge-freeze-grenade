-- concommand.Add("zp_test_freeze_grenade", function (ply, cmd, args, argStr)

-- 	local Ent = ents.Create("zp_freeze_grenade")
-- 	Ent:SetOwner(ply)

-- 	if !Ent:IsValid() then return end

-- 	Ent:SetMode(TIME_MODE)
-- 	Ent:SetExplosionDelay(5)
-- 	if true then
-- 		Ent:Arm()
-- 	end

-- 	-- local Aimvec = Owner:GetAimVector()
-- 	-- local Pos = Aimvec * 40
-- 	-- Pos:Add(Owner:EyePos())
-- 	Ent:SetPos(ply:GetPos())
-- 	Ent:Spawn()

-- 	local Phys = Ent:GetPhysicsObject()
-- 	if !Phys:IsValid() then
-- 		Ent:Remove()
-- 		return
-- 	end
-- end)
-- concommand.Add("zp_test_effect_freeze_grenade", function (ply, cmd, args, argStr)

--    local wave_eff = EffectData()
--    wave_eff:SetOrigin(ply:GetPos())
--    util.Effect("zp_freeze_wave", wave_eff)

-- end)
-- concommand.Add("test_player_effect", function(ply, cmd, args)
--     local duration = tonumber(args[1]) or 5
--     if not IsValid(Entity(2)) then print("NV") return end
--     print("VALID")
--     local data = EffectData()
--     data:SetEntity(Entity(2))
--     data:SetOrigin(Entity(2):GetPos())
--     data:SetMagnitude(duration)

--     util.Effect("zp_freezed_effect", data)
-- end)
if SERVER then
    util.AddNetworkString("zp_effect_freezed_msg")
end
if engine.ActiveGamemode() ~= "zombieplague" then return end

FREZEE_SPICOK = {}

hook.Add("Move", "zp_think_freeze", function (ply, mv)
    -- if IsValid(FREZEE_SPICOK[ply:EntIndex()]) and FREZEE_SPICOK[ply:EntIndex()][1] == ply and ply:Alive() and FREZEE_SPICOK[ply:EntIndex()][2] > CurTime() then
    if FREZEE_SPICOK[ply:EntIndex()] ~= nil and FREZEE_SPICOK[ply:EntIndex()] > CurTime() and ply:Alive() then
        -- print(FREZEE_SPICOK[ply:EntIndex()], FREZEE_SPICOK[ply:EntIndex()] - CurTime(), not ply:Alive())
        -- mv:SetMaxClientSpeed(0.00001)
		return true
    elseif FREZEE_SPICOK[ply:EntIndex()] ~= nil and (not ply:Alive() or ply:Team() == TEAM_SPECTATOR or ply:IsOnFire()) then
        FREZEE_SPICOK[ply:EntIndex()] = nil
    elseif FREZEE_SPICOK[ply:EntIndex()] ~= nil and FREZEE_SPICOK[ply:EntIndex()] < CurTime() then
        FREZEE_SPICOK[ply:EntIndex()] = nil
    end
end)
hook.Add("EntityTakeDamage", "zp_think_freeze_damage", function (ent, dmg)
    if ent:IsPlayer() and FREZEE_SPICOK[ent:EntIndex()] ~= nil then return true end
end)
if CLIENT then
    local Material_freeze_screen = CreateMaterial("freeze_mat_screen", "Modulate", {
        ["$basetexture"] = "glass/offwndwb_break",
        ["$translucent"] = 1,
        ["$additive"] = 1,
        ["$mod2x"] = 1,
        ["$znearer"] = 1
    })
    local Material_freeze_model = CreateMaterial("freeze_mat_model", "VertexLitGeneric", {
        ["$basetexture"] = "glass/offwndwb_break",
        ["$model"] = 1,
        ["$translucent"] = 1,
        ["$vertexalpha"] = 1,
        ["$vertexcolor"] = 1
    })
    net.Receive("zp_effect_freezed_msg", function (len, ply)
        local time = net.ReadFloat()
        LocalPlayer().ZPEffectFreezeTime = time
    end)
    hook.Add("RenderScreenspaceEffects", "zp_effect_freezed", function ()
        if LocalPlayer().ZPEffectFreezeTime and LocalPlayer().ZPEffectFreezeTime > CurTime() then
            -- DrawMaterialOverlay("models/props_combine/stasisshield_sheet", 0)
            -- DrawMaterialOverlay("!freeze_mat", 0)
            DrawMaterialOverlay("!freeze_mat_screen", 0)
        end
    end)
    language.Add("ExtraItemFreezeGrenadeName", "Freeze grenade")
end