local mod = get_mod("ability_timer")

mod.tracked_deployables = mod.tracked_deployables or {}

mod:io_dofile("ability_timer/scripts/mods/ability_timer/helpers/ability_state")

local packages_to_load = {
	"packages/ui/hud/player_buffs/player_buffs",
	"packages/ui/hud/player_ability/player_ability",
}

mod.on_enabled = function()
	for _, package_path in ipairs(packages_to_load) do
		Managers.package:load(package_path, mod:get_name(), nil, true)
	end

	mod:register_hud_element({
		class_name = "HudElementAbilityTimerText",
		filename = "ability_timer/scripts/mods/ability_timer/hud/HudElementAbilityTimerText",
		visibility_groups = { "alive" },
		use_hud_scale = false,
	})

	mod:register_hud_element({
		class_name = "HudElementAbilityTimerBar",
		filename = "ability_timer/scripts/mods/ability_timer/hud/HudElementAbilityTimerBar",
		visibility_groups = { "alive" },
		use_hud_scale = false,
	})

	mod:register_hud_element({
		class_name = "HudElementAbilityTimerHealth",
		filename = "ability_timer/scripts/mods/ability_timer/hud/HudElementAbilityTimerHealth",
		visibility_groups = { "alive" },
		use_hud_scale = false,
	})

	mod:register_hud_element({
		class_name = "HudElementAbilityTimerCharges",
		filename = "ability_timer/scripts/mods/ability_timer/hud/HudElementAbilityTimerCharges",
		visibility_groups = { "alive" },
		use_hud_scale = false,
	})

	mod:register_hud_element({
		class_name = "HudElementAbilityTimerSisterText",
		filename = "ability_timer/scripts/mods/ability_timer/hud/HudElementAbilityTimerSisterText",
		visibility_groups = { "alive" },
		use_hud_scale = false,
	})

	mod:register_hud_element({
		class_name = "HudElementAbilityTimerSisterCharges",
		filename = "ability_timer/scripts/mods/ability_timer/hud/HudElementAbilityTimerSisterCharges",
		visibility_groups = { "alive" },
		use_hud_scale = false,
	})
end

mod.on_setting_changed = function(setting_id)
	mod.clear_color_cache()

	local ui_manager = Managers.ui
	if not ui_manager then
		return
	end
	local hud = ui_manager._hud
	if not hud or not hud._elements then
		return
	end

	local text = hud._elements["HudElementAbilityTimerText"]
	local bar = hud._elements["HudElementAbilityTimerBar"]
	local health = hud._elements["HudElementAbilityTimerHealth"]
	local charges = hud._elements["HudElementAbilityTimerCharges"]
	local sister_text = hud._elements["HudElementAbilityTimerSisterText"]
	local sister_charges = hud._elements["HudElementAbilityTimerSisterCharges"]

	if text then
		text:set_scenegraph_position(
			"root",
			600 + (mod:get("timer_position_x") or 0),
			620 + (mod:get("timer_position_y") or 0),
			100
		)
	end

	if bar then
		bar:set_scenegraph_position(
			"root",
			600 + (mod:get("bar_position_x") or 0),
			654 + (mod:get("bar_position_y") or 0),
			100
		)
	end

	if health then
		health:set_scenegraph_position(
			"root",
			600 + (mod:get("health_position_x") or 0),
			674 + (mod:get("health_position_y") or 0),
			100
		)
	end

	if charges then
		charges:set_scenegraph_position(
			"root",
			695 + (mod:get("charges_position_x") or 0),
			620 + (mod:get("charges_position_y") or 0),
			100
		)
	end

	if sister_text then
		sister_text:apply_settings()
	end

	if sister_charges then
		sister_charges:apply_settings()
	end
end

local COMBAT_ABILITY = "combat_ability"

local function _add_deployable(unit, name, duration, icon, game_session, game_object_id, max_health)
	if not unit then
		return
	end

	local player = Managers.player and Managers.player:local_player(1)
	local player_unit = player and player.player_unit
	local ability_extension = player_unit and ScriptUnit.has_extension(player_unit, "ability_system")
	local max_charges = 1
	if ability_extension then
		local _
		_, max_charges = mod.get_combat_ability_charges(ability_extension)
	end

	local used_slots = {}
	for _, d in pairs(mod.tracked_deployables) do
		if d.slot then
			used_slots[d.slot] = true
		end
	end

	local ltr = mod:get("consume_order") == "left_to_right"
	local assigned_slot
	if max_charges > 1 then
		if ltr then
			assigned_slot = 1
			while used_slots[assigned_slot] and assigned_slot < max_charges do
				assigned_slot = assigned_slot + 1
			end
		else
			assigned_slot = max_charges
			while used_slots[assigned_slot] and assigned_slot > 1 do
				assigned_slot = assigned_slot - 1
			end
		end
	else
		assigned_slot = 1
	end

	mod.tracked_deployables[unit] = {
		name = name,
		start_time = Managers.time:time("gameplay"),
		duration = duration,
		icon = icon,
		game_session = game_session,
		game_object_id = game_object_id,
		max_health = max_health,
		current_health = max_health,
		damage_taken = 0,
		last_poll_time = -math.huge,
		slot = assigned_slot,
	}
end

local function _remove_deployable(unit)
	if not unit then
		return
	end
	mod.tracked_deployables[unit] = nil
end

mod:hook_safe(
	"PsykerForceFieldUnitExtension",
	"init",
	function(self, context, unit, extension_init_data, game_session, game_object_id)
		local owner_unit = self.owner_unit or extension_init_data.owner_unit
		local local_player = Managers.player:local_player(1)

		if local_player and owner_unit == local_player.player_unit then
			local icon = "content/ui/textures/icons/abilities/hud/psyker/psyker_ability_force_field"
			local talent_settings = require("scripts/settings/talent/talent_settings")
			local shield_settings = talent_settings.psyker_3.combat_ability
			local is_bubble = self:is_sphere_shield()
			local max_health = is_bubble and shield_settings.sphere_health or shield_settings.health

			_add_deployable(
				unit,
				"psyker_shield",
				self._max_duration or 20,
				icon,
				game_session,
				game_object_id,
				max_health
			)
		end
	end
)

mod:hook_safe("PsykerForceFieldUnitExtension", "on_death", function(self)
	_remove_deployable(self._unit)
end)

mod:hook_safe("PsykerForceFieldUnitExtension", "destroy", function(self)
	_remove_deployable(self._unit)
end)

mod:hook_safe("PsykerForceFieldUnitExtension", "game_object_initialized", function(self, session, object_id)
	local deployable = mod.tracked_deployables[self._unit]
	if deployable and deployable.name == "psyker_shield" then
		deployable.game_session = session
		deployable.game_object_id = object_id
	end
end)

mod:hook_safe("UnitSpawnerManager", "spawn_husk_unit", function(self, game_object_id, owner_id)
	local session = self._game_session
	local unit = self._network_units[game_object_id]
	if not unit then
		return
	end

	local local_player = Managers.player:local_player(1)
	if not local_player then
		return
	end

	local unit_template_id = GameSession.game_object_field(session, game_object_id, "unit_template")
	local unit_template_name = self._unit_template_network_lookup[unit_template_id]

	if unit_template_name == "broker_stimm_field_crate_deployable" then
		local owner_unit_id = GameSession.game_object_field(session, game_object_id, "owner_unit_id")
		if owner_unit_id ~= NetworkConstants.invalid_game_object_id then
			local owner_unit = Managers.state.unit_spawner:unit(owner_unit_id)
			if owner_unit and owner_unit == local_player.player_unit then
				local talent_settings = require("scripts/settings/talent/talent_settings")
				local ability_settings = talent_settings.broker.combat_ability.stimm_field
				local lifetime = ability_settings.life_time

				local owner_talent_extension = ScriptUnit.has_extension(owner_unit, "talent_system")
				if owner_talent_extension and owner_talent_extension:has_special_rule("broker_stimm_field_linger") then
					lifetime = ability_settings.sub_1_life_time
				end

				_add_deployable(
					unit,
					"broker_stimm_field",
					lifetime,
					"content/ui/textures/icons/buffs/hud/broker/broker_stimm_field"
				)
			end
		end
	elseif unit_template_name == "item_deployable_projectile" then
		local owner_unit_id = GameSession.game_object_field(session, game_object_id, "owner_unit_id")
		if owner_unit_id ~= NetworkConstants.invalid_game_object_id then
			local owner_unit = Managers.state.unit_spawner:unit(owner_unit_id)
			if owner_unit and owner_unit == local_player.player_unit then
				local item_id = GameSession.game_object_field(session, game_object_id, "item_id")
				local item_name = NetworkLookup.player_item_names[item_id]

				if item_name == "content/items/weapons/player/drone_area_buff" then
					_add_deployable(
						unit,
						"adamant_drone",
						20,
						"content/ui/textures/icons/abilities/hud/adamant/adamant_ability_area_buff_drone"
					)
				end
			end
		end
	end
end)

mod:hook_safe("UnitSpawnerManager", "_remove_network_unit", function(self, unit)
	_remove_deployable(unit)
end)

mod:hook_safe("ProximityBrokerStimmField", "init", function(self, context, init_data, owner_unit)
	local local_player = Managers.player and Managers.player:local_player(1)
	if local_player and owner_unit == local_player.player_unit then
		_add_deployable(
			self._unit,
			"broker_stimm_field",
			self._life_time,
			"content/ui/textures/icons/buffs/hud/broker/broker_stimm_field"
		)
	end
end)

mod:hook_safe("ProximityAreaBuffDrone", "init", function(self, context, init_data, owner_unit)
	local local_player = Managers.player and Managers.player:local_player(1)
	if local_player and owner_unit == local_player.player_unit then
		_add_deployable(
			self._unit,
			"adamant_drone",
			self._life_time,
			"content/ui/textures/icons/abilities/hud/adamant/adamant_ability_area_buff_drone"
		)
	end
end)

local function _add_dauntless_deployable(unit, ability_group, duration, icon)
	local player_unit = Managers.player:local_player(1).player_unit
	local ability_extension = player_unit and ScriptUnit.has_extension(player_unit, "ability_system")
	local equipped_abilities = ability_extension and ability_extension:equipped_abilities()
	local combat_ability = equipped_abilities and equipped_abilities[COMBAT_ABILITY]
	local blitz_ability = equipped_abilities and equipped_abilities.grenade_ability
	local in_combat_slot = combat_ability and combat_ability.ability_group == ability_group
	if not in_combat_slot and not (blitz_ability and blitz_ability.ability_group == ability_group) then
		return
	end

	_add_deployable(unit, ability_group, duration, icon)
	local deployable = mod.tracked_deployables[unit]
	deployable.ability_group = ability_group
	if not in_combat_slot then
		deployable.slot = nil
	end

	return deployable
end

local function _on_dauntless_unit_placed(self)
	local unit = self._unit
	local local_player = Managers.player and Managers.player:local_player(1)
	if
		not local_player
		or not local_player.player_unit
		or mod.tracked_deployables[unit]
		or self._owner_peer_id ~= local_player:peer_id()
		or self._owner_local_player_id ~= local_player:local_player_id()
	then
		return
	end

	local talent_extension = ScriptUnit.has_extension(local_player.player_unit, "talent_system")
	local abilities = require("scripts/settings/talent/talent_settings").dauntless.abilities

	if self._vfx.looping then
		local banner = abilities.banner
		if talent_extension and talent_extension:has_special_rule("dauntless_banner_network") then
			for _, deployable in pairs(mod.tracked_deployables) do
				if deployable.ability_group == "dauntless_banner" then
					deployable.duration = deployable.duration + banner.network_life_time_restored
				end
			end
		end

		_add_dauntless_deployable(
			unit,
			"dauntless_banner",
			banner.unit_settings.life_time,
			"content/ui/textures/icons/abilities/hud/dauntless/dauntless_banner"
		)
	else
		local drone = abilities.buff_drone
		local improved = talent_extension
			and talent_extension:has_special_rule("dauntless_buff_drone_improved_life_time")
		local deployable = _add_dauntless_deployable(
			unit,
			"dauntless_buff_drone",
			improved and drone.drone_improved_life_time.improved_duration or drone.duration,
			"content/ui/textures/icons/abilities/hud/dauntless/dauntless_buff_drone"
		)
		if deployable then
			deployable.paused_at = deployable.start_time
			deployable.pulses_left = drone.charges
			deployable.pulse_interval = drone.pulse_interval_t
		end
	end
end

mod:hook_safe("PredictedUnitExtension", "resolve_transform", _on_dauntless_unit_placed)
mod:hook_safe("PredictedUnitExtension", "server_consumed", _on_dauntless_unit_placed)

mod:hook_safe("PredictedUnitExtension", "destroy", function(self)
	_remove_deployable(self._unit)
end)

mod:hook_require("scripts/settings/fx/effect_templates/dauntless_buff_drone_indicator_no_enemies", function(template)
	mod:hook_safe(template, "start", function(template_data)
		local deployable = mod.tracked_deployables[template_data.unit]
		if deployable and deployable.paused_at then
			deployable.start_time = deployable.start_time + Managers.time:time("gameplay") - deployable.paused_at
			deployable.paused_at = nil
		end
	end)

	mod:hook_safe(template, "stop", function(template_data)
		local deployable = mod.tracked_deployables[template_data.unit]
		if deployable and deployable.pulses_left and not deployable.paused_at then
			deployable.paused_at = Managers.time:time("gameplay")
		end
	end)
end)

mod:hook_require("scripts/settings/fx/effect_templates/dauntless_buff_drone_indicator", function(template)
	mod:hook_safe(template, "start", function(template_data)
		local deployable = mod.tracked_deployables[template_data.unit]
		if deployable and deployable.pulses_left then
			deployable.pulses_end_time = Managers.time:time("gameplay")
				+ deployable.pulses_left * deployable.pulse_interval
			deployable.pulses_left = deployable.pulses_left - 1
		end
	end)
end)

local HOLY_FOG_UNIT = "content/characters/player/human/attachments_combat/smoke_fog/smoke_fog_volume_holy_grenade"

local function _add_holy_grenade(fog_extension, unit, owner_unit)
	local local_player = Managers.player and Managers.player:local_player(1)
	if not local_player or not owner_unit or owner_unit ~= local_player.player_unit then
		return
	end

	local talent_settings = require("scripts/settings/talent/talent_settings")
	local deployable = _add_dauntless_deployable(
		unit,
		"dauntless_holy_grenade",
		talent_settings.dauntless.abilities.holy_grenade.duration,
		"content/ui/textures/icons/abilities/hud/dauntless/dauntless_holy_grenade"
	)
	if deployable then
		deployable.fog_extension = fog_extension
	end
end

mod:hook_safe("SmokeFogExtension", "init", function(self, context, unit)
	if self._smoke_fog_template_name == "holy_grenade_smoke_fog" then
		_add_holy_grenade(self, unit, self.owner_unit)
	end
end)

mod:hook_safe("SmokeFogExtension", "destroy", function(self)
	_remove_deployable(self._unit)
end)

mod:hook_safe(
	"SmokeFogHuskExtension",
	"init",
	function(self, context, unit, extension_init_data, game_session, game_object_id)
		local unit_name_id = GameSession.game_object_field(game_session, game_object_id, "unit_name_id")
		if NetworkLookup.smoke_fog_unit[unit_name_id] ~= HOLY_FOG_UNIT then
			return
		end

		local owner_unit_id = GameSession.game_object_field(game_session, game_object_id, "owner_unit_id")
		if owner_unit_id ~= NetworkConstants.invalid_game_object_id then
			_add_holy_grenade(self, unit, Managers.state.unit_spawner:unit(owner_unit_id))
		end
	end
)

local POLL_INTERVAL = 0.05

local function _update_bubble_health(unit, health_extension, game_session, game_object_id, is_server)
	local deployable = mod.tracked_deployables[unit]
	if not deployable or deployable.name ~= "psyker_shield" then
		return
	end

	if not is_server then
		if game_session and game_object_id then
			deployable.current_health = GameSession.game_object_field(game_session, game_object_id, "health")
				or deployable.max_health
		end
	else
		if health_extension then
			deployable.current_health = health_extension:current_health() or deployable.max_health
		end
	end

	deployable.damage_taken = math.max(0, deployable.max_health - deployable.current_health)
end

mod:hook_safe("PsykerForceFieldUnitHealthExtension", "_add_damage", function(self, damage)
	local unit = self._unit
	local deployable = mod.tracked_deployables[unit]
	if deployable and deployable.name == "psyker_shield" then
		_update_bubble_health(unit, self, self._game_session, self._game_object_id, true)
	end
end)

mod:hook_safe("PsykerForceFieldUnitExtension", "fixed_update", function(self, unit, dt, t)
	local deployable = mod.tracked_deployables[unit]
	if not deployable or deployable.name ~= "psyker_shield" then
		return
	end
	if (t - deployable.last_poll_time) <= POLL_INTERVAL then
		return
	end

	_update_bubble_health(unit, self._health_extension, self._game_session, self._game_object_id, self._is_server)
	deployable.last_poll_time = t
end)
