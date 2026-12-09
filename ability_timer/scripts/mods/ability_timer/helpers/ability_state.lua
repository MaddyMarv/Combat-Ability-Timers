local mod = get_mod("ability_timer")

local PlayerUnitStatus = require("scripts/utilities/attack/player_unit_status")
local TalentSettings = require("scripts/settings/talent/talent_settings")

local COMBAT_ABILITY = "combat_ability"
local BLITZ_ABILITY = "grenade_ability"
local MIN_TIME = 0.05
local MAX_SEGMENTS = 10

local ABILITY_GROUPS = {
	veteran = {
		volley_fire_stance = {
			setting_id = "veteran_ability_stance",
			buff_templates = {
				"veteran_combat_ability_stance_master",
				"veteran_combat_ability_stance_master_increased_duration",
			},
		},
		veteran_stealth = {
			setting_id = "veteran_ability_stealth",
			buff_templates = {
				"veteran_invisibility",
				"veteran_damage_bonus_leaving_invisibility",
				"veteran_toughness_bonus_leaving_invisibility",
			},
		},
		voice_of_command = {
			setting_id = "veteran_ability_shout",
			buff_templates = { "veteran_combat_ability_increase_toughness_to_coherency" },
		},
	},
	zealot = {
		zealot_dash = {
			setting_id = "zealot_ability_dash",
			buff_templates = {
				"zealot_dash_buff",
				"zealot_combat_ability_attack_speed_increase",
				"zealot_combat_ability_attack_speed_increased_duration",
			},
		},
		bolstering_prayer = {
			setting_id = "zealot_ability_relic",
			buff_templates = {
				"zealot_channel_toughness_bonus",
				"zealot_channel_damage",
				"zealot_channel_toughness_damage_reduction",
			},
		},
		zealot_invisibility = {
			setting_id = "zealot_ability_invisibility",
			buff_templates = {
				"zealot_invisibility",
				"zealot_invisibility_increased_duration",
				"zealot_leaving_stealth_restores_toughness",
				"zealot_stealth_improved_with_block",
				"zealot_decrease_threat_increase_backstab_damage",
			},
		},
	},
	psyker = {
		psyker_shout = {
			setting_id = "psyker_ability_shout",
			buff_templates = { "psyker_shout_warp_generation_reduction" },
		},
		psyker_shield = { setting_id = "psyker_ability_shield", buff_templates = nil },
		psyker_overcharge_stance = {
			setting_id = "psyker_ability_overcharge",
			buff_templates = {
				"psyker_overcharge_stance_damage",
				"psyker_overcharge_stance_finesse_damage",
				"psyker_overcharge_stance_infinite_casting",
				"psyker_overcharge_stance_cool_off",
			},
		},
	},
	ogryn = {
		ogryn_charge = {
			setting_id = "ogryn_ability_charge",
			buff_templates = { "ogryn_charge_speed_on_lunge", "ogryn_charge_trample_buff" },
		},
		ogryn_gunlugger_stance = {
			setting_id = "ogryn_ability_ranged_stance",
			buff_templates = { "ogryn_ranged_stance" },
		},
		ogryn_taunt_shout = { setting_id = "ogryn_ability_taunt", buff_templates = { "ogryn_repeat_taunt" } },
	},
	adamant = {
		adamant_charge = { setting_id = "arbites_ability_charge", buff_templates = { "adamant_post_charge_buff" } },
		adamant_stance = { setting_id = "arbites_ability_stance", buff_templates = { "adamant_hunt_stance" } },
		adamant_area_buff_drone = { setting_id = "arbites_ability_drone", buff_templates = nil },
	},
	broker = {
		broker_focus_stance = {
			setting_id = "broker_ability_focus",
			buff_templates = { "broker_focus_stance", "broker_focus_stance_improved" },
		},
		broker_punk_rage_stance = {
			setting_id = "broker_ability_punk_rage",
			buff_templates = { "broker_punk_rage_stance" },
		},
		broker_stimm_field = { setting_id = "broker_ability_stimm_field", buff_templates = nil },
	},
	cryptic = {
		cryptic_discharge = {
			setting_id = "cryptic_ability_discharge",
			buff_templates = { "cryptic_discharge_weapon_shock_effect", "cryptic_discharge_attack_speed_increase" },
		},
		cryptic_precision_stance = {
			setting_id = "cryptic_ability_precision_stance",
			buff_templates = {
				"cryptic_precision_stance_one_charge",
				"cryptic_precision_stance_two_charges",
				"cryptic_precision_stance_three_charges",
			},
		},
		cryptic_chordclaw = {
			setting_id = "cryptic_ability_chordclaw",
			buff_templates = { "cryptic_chordclaw_consecutive_bonus" },
		},
	},
	dauntless = {
		dauntless_prayer = {
			setting_id = "dauntless_ability_prayer",
			own_buffs_only = true,
			buff_templates = { "dauntless_prayer", "dauntless_empowering_prayer", "dauntless_prayer_holy" },
		},
		dauntless_banner = { setting_id = "dauntless_ability_banner", buff_templates = nil },
		dauntless_buff_drone = { setting_id = "dauntless_ability_buff_drone", buff_templates = nil },
		dauntless_holy_grenade = { setting_id = "dauntless_ability_holy_grenade", buff_templates = nil },
		dauntless_syringe = { setting_id = "dauntless_ability_syringe", buff_templates = nil },
		dauntless_whip = { setting_id = "dauntless_ability_whip", buff_templates = nil },
	},
}

local BASE_COMBAT_ABILITIES = {
	veteran_combat_ability_stance = "veteran_ability_default",
	zealot_targeted_dash = "zealot_ability_default",
	psyker_discharge_shout = "psyker_ability_default",
	ogryn_charge = "ogryn_ability_default",
	broker_ability_focus = "broker_ability_default",
	cryptic_discharge_base = "cryptic_ability_default",
}

local CLASS_SETTINGS = {
	veteran = "show_veteran",
	zealot = "show_zealot",
	psyker = "show_psyker",
	ogryn = "show_ogryn",
	adamant = "show_arbites",
	broker = "show_broker",
	cryptic = "show_cryptic",
	dauntless = "show_dauntless",
}

local bar_color = { 255, 80, 145, 255 }
local text_color = { 255, 80, 145, 255 }
local charges_color = { 255, 80, 145, 255 }
local bubble_color = { 255, 80, 145, 255 }

local state = {
	bar_visible = false,
	timer_visible = false,
	remaining = 0,
	duration = 0,
	fraction = 0,
	timer_text = "",
	mode = nil,
	bar_color = bar_color,
	text_color = text_color,
	charges_visible = false,
	charges = 0,
	max_charges = 1,
	segments = 1,
	segment_gap = 3,
	notch_spacing = 0,
	charge_progress = 0,
	charges_color = charges_color,
	bubble_visible = false,
	bubble_percent = 0,
	bubble_text = "",
	bubble_color = bubble_color,
	alpha = 1,
}

local last_resolve_time = nil
local cooldown_start_value = nil
local charge_cooldown_start = nil
local slot_cooldown_start = {}
local fixed_active_cd_slot = nil
local fixed_queued_cd_slots = {}
local fixed_ready_slots = {}
local last_known_charges = nil
local last_known_max_charges = nil
local current_buff_slot = nil

local color_cache = {}

local function _color(setting_id, default)
	local c = color_cache[setting_id]
	if not c then
		c = mod:get(setting_id) or default
		color_cache[setting_id] = c
	end
	return c
end

mod.clear_color_cache = function()
	table.clear(color_cache)
end

local function _apply_progress_color(frac, color)
	local clamped = math.max(0, math.min(1, frac or 0))
	local c_high = _color("high_color", { 255, 80, 145, 255 })
	local c_mid = _color("mid_color", { 255, 255, 115, 80 })
	local c_low = _color("low_color", { 255, 249, 69, 69 })

	if clamped < 0.5 then
		local t = clamped / 0.5
		color[2] = math.floor(c_low[2] + (c_mid[2] - c_low[2]) * t + 0.5)
		color[3] = math.floor(c_low[3] + (c_mid[3] - c_low[3]) * t + 0.5)
		color[4] = math.floor(c_low[4] + (c_mid[4] - c_low[4]) * t + 0.5)
	else
		local t = (clamped - 0.5) / 0.5
		color[2] = math.floor(c_mid[2] + (c_high[2] - c_mid[2]) * t + 0.5)
		color[3] = math.floor(c_mid[3] + (c_high[3] - c_mid[3]) * t + 0.5)
		color[4] = math.floor(c_mid[4] + (c_high[4] - c_mid[4]) * t + 0.5)
	end
end

local function _apply_peril_color(frac, color)
	local clamped = math.max(0, math.min(1, frac or 0))
	local c_low = _color("peril_low_color", { 255, 255, 105, 180 })
	local c_high = _color("peril_high_color", { 255, 249, 69, 69 })

	color[2] = math.floor(c_low[2] + (c_high[2] - c_low[2]) * clamped + 0.5)
	color[3] = math.floor(c_low[3] + (c_high[3] - c_low[3]) * clamped + 0.5)
	color[4] = math.floor(c_low[4] + (c_high[4] - c_low[4]) * clamped + 0.5)
end

local function _apply_cooldown_color(frac, color)
	local clamped = math.max(0, math.min(1, frac or 0))
	local c_low = _color("cooldown_low_color", { 255, 80, 70, 254 })
	local c_high = _color("cooldown_high_color", { 255, 120, 70, 255 })

	color[2] = math.floor(c_low[2] + (c_high[2] - c_low[2]) * clamped + 0.5)
	color[3] = math.floor(c_low[3] + (c_high[3] - c_low[3]) * clamped + 0.5)
	color[4] = math.floor(c_low[4] + (c_high[4] - c_low[4]) * clamped + 0.5)
end

local function _get_remaining_ability_cooldown(ability_extension)
	if ability_extension:is_ability_resource_regen_paused(COMBAT_ABILITY) then
		return 0
	end

	return ability_extension:missing_ability_resource_until_next_charge(COMBAT_ABILITY) or 0
end

local function _get_max_ability_cooldown(ability_extension)
	if ability_extension:uses_ability_charges(COMBAT_ABILITY) then
		local max_time = ability_extension:max_regen_time_for_ability_charge(COMBAT_ABILITY)
		if max_time and max_time > 0 then
			return max_time
		end
		return ability_extension:get_ability_resource_cost_per_charge(COMBAT_ABILITY)
	end

	return ability_extension:max_ability_resource(COMBAT_ABILITY)
end

local function _uses_faith(ability_extension)
	local ability = ability_extension:equipped_abilities()[COMBAT_ABILITY]
	return ability and ability.usage_cost_type == "resource" and ability.resource_pool_override == COMBAT_ABILITY
end

local function _get_faith_charges(ability_extension, ability_type)
	local cost = ability_extension:get_ability_resource_cost_per_use(ability_type)
	if cost <= 0 then
		return 1, 1
	end

	local charges = ability_extension:remaining_ability_resource(COMBAT_ABILITY) / cost
	local max_charges = math.floor(ability_extension:max_ability_resource(COMBAT_ABILITY) / cost + 0.0001)
	return charges, max_charges
end

mod.get_combat_ability_charges = function(ability_extension)
	local charges, max_charges
	if _uses_faith(ability_extension) then
		charges, max_charges = _get_faith_charges(ability_extension, COMBAT_ABILITY)
	else
		charges = ability_extension:remaining_ability_charges(COMBAT_ABILITY) or 0
		max_charges = ability_extension:max_ability_charges(COMBAT_ABILITY)
	end

	max_charges = (max_charges and max_charges > 0) and max_charges or 1
	return math.floor(charges + 0.0001), max_charges
end

local function _get_faith_per_second(ability_extension, buff_extension)
	local ability = ability_extension:equipped_abilities()[COMBAT_ABILITY]
	local base_regen = ability.resource_regen_per_second or 1
	local stat_buffs = buff_extension:stat_buffs()
	local regen = (base_regen + (stat_buffs.combat_ability_resource_flat_regen or 0))
		* (stat_buffs.combat_ability_resource_regen_modifier or 1)
		* (stat_buffs.combat_ability_resource_regen_multiplier or 1)
	regen = regen - ability_extension:get_ability_resource_cost_per_second(COMBAT_ABILITY)

	return regen > 0.01 and regen or base_regen
end

local function _get_buff_remaining_time(buff_extension, buff_template_names, owner_unit)
	local buffs_by_index = buff_template_names and buff_extension._buffs_by_index
	if not buffs_by_index then
		return nil, nil
	end

	local best_remaining, best_duration
	for _, buff in pairs(buffs_by_index) do
		local template = buff:template()
		local template_name = template and template.name
		if template_name then
			for i = 1, #buff_template_names do
				if template_name == buff_template_names[i] then
					if
						not buff._in_invisibility
						and (not owner_unit or (buff:owner_unit() or owner_unit) == owner_unit)
					then
						local progress = buff:duration_progress() or 1
						local duration = buff:duration() or template.duration or template.active_duration or 0
						local remaining = duration * progress
						if not best_remaining or remaining > best_remaining then
							best_remaining = remaining
							best_duration = duration
						end
					end
					break
				end
			end
		end
	end

	return best_remaining, best_duration
end

local function _get_deployable_remaining(data, t)
	local fog_extension = data.fog_extension
	if fog_extension then
		return fog_extension:remaining_duration(t), fog_extension._is_infinite
	end

	local remaining = data.duration - ((data.paused_at or t) - data.start_time)
	if data.paused_at and data.pulses_end_time then
		remaining = math.min(remaining, data.pulses_end_time - t)
	end

	return remaining, false
end

local function _get_active_slot(index, num_active, charges, num_segments)
	local num_ready = math.clamp(charges, 0, num_segments - num_active)
	return num_ready + num_active - index + 1
end

local function _get_active_deployables(ability_group)
	local deployables = mod.tracked_deployables
	if not deployables then
		return {}
	end

	local time_manager = Managers.time
	if not time_manager or not time_manager:has_timer("gameplay") then
		return {}
	end

	local t = time_manager:time("gameplay")
	local active = {}
	for unit, data in pairs(deployables) do
		local remaining, is_infinite = _get_deployable_remaining(data, t)
		if data.ability_group and data.ability_group ~= ability_group or is_infinite then
			data.slot = nil
		elseif remaining > 0 then
			active[#active + 1] = {
				unit = unit,
				data = data,
				remaining = remaining,
				duration = data.duration,
				fraction = math.clamp(remaining / data.duration, 0, 1),
				start_time = data.start_time,
				slot = data.slot,
			}
		else
			deployables[unit] = nil
		end
	end

	table.sort(active, function(a, b)
		return a.start_time < b.start_time
	end)

	local num_segs = math.max(state.segments, #active)
	local lock_slots = mod:get("lock_charge_slots") == true
	local ltr = mod:get("consume_order") == "left_to_right"

	if not lock_slots then
		for i = 1, #active do
			local d = active[i]
			local s = _get_active_slot(i, #active, state.charges, num_segs)
			s = ltr and num_segs - s + 1 or s
			d.data.slot = s
			d.slot = s
		end
	else
		local used_slots = {}
		for i = 1, #active do
			local d = active[i]
			if d.slot and d.slot >= 1 and d.slot <= num_segs and not used_slots[d.slot] then
				used_slots[d.slot] = true
			else
				d.slot = nil
			end
		end
		for i = 1, #active do
			local d = active[i]
			if not d.slot then
				local s
				if ltr then
					for candidate = 1, num_segs do
						if not used_slots[candidate] then
							s = candidate
							break
						end
					end
				else
					for candidate = num_segs, 1, -1 do
						if not used_slots[candidate] then
							s = candidate
							break
						end
					end
				end
				s = s or math.min(i, num_segs)
				used_slots[s] = true
				d.slot = s
				if num_segs > 1 then
					d.data.slot = s
				end
			end
		end
	end

	return active
end

local function _resolve_bubble(active_deployables)
	if mod:get("show_bubble_health") == false then
		return
	end
	if not active_deployables or #active_deployables == 0 then
		return
	end

	local bubble_list = {}
	local lowest_pct = 101
	local any_bubble = false

	for i = 1, #active_deployables do
		local d = active_deployables[i]
		local data = d.data
		if data and data.name == "psyker_shield" and data.max_health and data.max_health > 0 then
			any_bubble = true
			local pct = math.clamp(math.floor((data.current_health / data.max_health) * 100), 0, 100)
			table.insert(bubble_list, {
				slot = d.slot or data.slot or i,
				pct = pct,
				start_time = d.start_time or (data and data.start_time) or 0,
			})
			if pct < lowest_pct then
				lowest_pct = pct
			end
		end
	end

	if not any_bubble or (lowest_pct >= 100 and mod:get("hide_bubble_when_undamaged")) then
		return
	end

	state.bubble_visible = true
	state.bubble_percent = lowest_pct

	local mode = mod:get("bubble_health_mode") or "both"
	if mode == "newest" and #bubble_list > 1 then
		table.sort(bubble_list, function(a, b)
			return a.start_time > b.start_time
		end)
		bubble_list = { bubble_list[1] }
	elseif mode == "oldest" and #bubble_list > 1 then
		table.sort(bubble_list, function(a, b)
			return a.start_time < b.start_time
		end)
		bubble_list = { bubble_list[1] }
	elseif mode == "lowest" and #bubble_list > 1 then
		local lowest_bubble = bubble_list[1]
		for i = 2, #bubble_list do
			if bubble_list[i].pct < lowest_bubble.pct then
				lowest_bubble = bubble_list[i]
			end
		end
		bubble_list = { lowest_bubble }
	elseif mode == "both_chronological" and #bubble_list > 1 then
		table.sort(bubble_list, function(a, b)
			return a.start_time < b.start_time
		end)
	else
		table.sort(bubble_list, function(a, b)
			return (a.slot or 1) < (b.slot or 1)
		end)
	end

	local use_color = mod:get("use_progress_color_text") ~= false

	local function _get_bubble_c(pct)
		local c = { 255, 17, 90, 239 }
		if use_color then
			_apply_progress_color(pct / 100, c)
		else
			local custom = mod:get("text_color") or { 255, 17, 90, 239 }
			c[2], c[3], c[4] = custom[2], custom[3], custom[4]
		end
		return c
	end

	local parts = {}
	for i = 1, #bubble_list do
		local b = bubble_list[i]
		if use_color then
			local c = _get_bubble_c(b.pct)
			table.insert(parts, string.format("{#color(%d,%d,%d)}%d%%{#reset()}", c[2], c[3], c[4], b.pct))
		else
			table.insert(parts, string.format("%d%%", b.pct))
		end
	end
	state.bubble_text = table.concat(parts, " | ")

	local base_color
	if not use_color then
		base_color = _color("text_color", { 255, 216, 229, 207 })
	elseif #bubble_list == 1 then
		base_color = _get_bubble_c(bubble_list[1].pct)
	else
		base_color = require("scripts/settings/ui/ui_hud_settings").color_tint_main_2
	end
	bubble_color[2], bubble_color[3], bubble_color[4] = base_color[2], base_color[3], base_color[4]
end

local function _are_charges_shown(charges, max_charges)
	return mod:get("show_charges") ~= false
		and (max_charges > 1 or mod:get("always_show_charges") ~= false)
		and not (charges >= max_charges and mod:get("hide_charges_when_full"))
end

local function _apply_charges_color(charges, max_charges, color)
	local src
	if mod:get("use_progress_color_text") ~= false then
		local frac = (max_charges > 0) and (charges / max_charges) or 0
		local c_high = mod:get("high_color") or { 255, 80, 145, 255 }
		local c_mid = mod:get("mid_color") or { 255, 255, 115, 80 }
		local c_low = mod:get("low_color") or { 255, 249, 69, 69 }
		src = (frac == 1 and c_high) or (frac == 0 and c_low) or c_mid
	else
		src = mod:get("text_color") or { 255, 80, 145, 255 }
	end
	color[2], color[3], color[4] = src[2], src[3], src[4]
end

local function _resolve_charges()
	if _are_charges_shown(state.charges, state.max_charges) then
		state.charges_visible = true
		_apply_charges_color(state.charges, state.max_charges, charges_color)
	end
end

local function _get_active_color(frac)
	local c = { 255, 80, 145, 255 }
	_apply_progress_color(frac, c)
	return c
end

local function _get_peril_color(frac)
	local c = { 255, 255, 255, 255 }
	_apply_peril_color(frac, c)
	return c
end

local function _get_cooldown_color(frac)
	local c = { 255, 255, 255, 255 }
	_apply_cooldown_color(frac, c)
	return c
end

local function _is_left_to_right()
	return mod:get("consume_order") == "left_to_right"
end

local function _apply_consume_order(fractions, colors)
	if not _is_left_to_right() then
		return
	end

	local num_segments = #fractions
	for i = 1, math.floor(num_segments / 2) do
		local j = num_segments - i + 1
		fractions[i], fractions[j] = fractions[j], fractions[i]
		colors[i], colors[j] = colors[j], colors[i]
	end
end

local function _resolve_timer(
	player_unit,
	archetype_name,
	ability_group,
	tracked,
	ability_enabled,
	ability_extension,
	buff_extension,
	active_deployables
)
	local use_scriers = archetype_name == "psyker"
		and ability_group == "psyker_overcharge_stance"
		and mod:get("use_scriers_gaze_bar") ~= false
		and buff_extension:has_buff_using_buff_template("psyker_overcharge_stance")

	if not ability_enabled and not use_scriers then
		return
	end

	local buff_remaining, buff_duration =
		_get_buff_remaining_time(buff_extension, tracked.buff_templates, tracked.own_buffs_only and player_unit or nil)
	local mode = "active"

	if archetype_name == "cryptic" and ability_group == "cryptic_precision_stance" then
		local has_stance_buff = false
		for i = 1, #tracked.buff_templates do
			if
				buff_extension:has_keyword("cryptic_precision_stance")
				or buff_extension:has_unique_buff_id(tracked.buff_templates[i])
			then
				has_stance_buff = true
				break
			end
		end

		if has_stance_buff then
			local max_charges = ability_extension:max_ability_charges(COMBAT_ABILITY)
			local max_cooldown = _get_max_ability_cooldown(ability_extension)
			local total_cooldown = ability_extension:remaining_ability_resource(COMBAT_ABILITY)

			local precision_settings = TalentSettings.cryptic and TalentSettings.cryptic.precision_stance
			local drain_rate = precision_settings and precision_settings.cooldown_percent_lost_per_second or 0.1

			if max_cooldown and max_cooldown > 0 then
				buff_remaining = total_cooldown / (drain_rate * max_cooldown)
				buff_duration = max_charges / drain_rate
			end
		end
	elseif use_scriers then
		local unit_data_extension = ScriptUnit.has_extension(player_unit, "unit_data_system")
		local warp_charge_component = unit_data_extension and unit_data_extension:read_component("warp_charge")
		if warp_charge_component then
			buff_remaining = (warp_charge_component.current_percentage or 0) * 100
			buff_duration = 100
			mode = "peril"
		end
	end

	local uses_charges = ability_extension:uses_ability_charges(COMBAT_ABILITY)
	local missing_charge = _get_remaining_ability_cooldown(ability_extension)
	local missing_total = ability_extension:missing_ability_resource(COMBAT_ABILITY) or 0
	local max_charge_cd = _get_max_ability_cooldown(ability_extension)
	local charge_progress = ability_extension:get_ability_resource_regen_progress(COMBAT_ABILITY) or 0
	if ability_extension:is_ability_resource_regen_paused(COMBAT_ABILITY) then
		charge_progress = 0
	end

	local cooldown_rate = 1
	if _uses_faith(ability_extension) then
		local faith = ability_extension:remaining_ability_resource(COMBAT_ABILITY)
		max_charge_cd = ability_extension:get_ability_resource_cost_per_use(COMBAT_ABILITY)
		missing_total = math.max(0, state.max_charges * max_charge_cd - faith)
		missing_charge = missing_total > 0 and math.max(0, (state.charges + 1) * max_charge_cd - faith) or 0
		charge_progress = max_charge_cd > 0 and 1 - missing_charge / max_charge_cd or 1
		cooldown_rate = _get_faith_per_second(ability_extension, buff_extension)
		uses_charges = true
	end

	local is_smooth = mod:get("cooldown_display_mode") ~= "full"
	if is_smooth then
		if not charge_cooldown_start or missing_charge > charge_cooldown_start then
			charge_cooldown_start = missing_charge
		end
	else
		charge_cooldown_start = nil
	end

	local current_charge_prog
	if is_smooth and charge_cooldown_start and charge_cooldown_start > 0 then
		current_charge_prog = math.clamp(1 - (missing_charge / charge_cooldown_start), 0, 1)
	else
		current_charge_prog = math.clamp(charge_progress, 0, 1)
	end
	state.charge_progress = current_charge_prog

	local has_cd = (mod:get("track_cooldown") ~= false) and missing_charge and (missing_charge > MIN_TIME)
	local num_active = active_deployables and #active_deployables or 0
	local has_buff = use_scriers or (buff_remaining and buff_remaining >= MIN_TIME)

	local max_charges = state.max_charges or 1
	local charges = state.charges or 0
	local num_segs = state.segments or 1

	local independent = mod:get("independent_charge_tracking") ~= false
	if independent and num_segs < num_active then
		num_segs = num_active
		state.segments = num_segs
	end

	local ready_color = mod:get("ready_charge_color") or { 255, 80, 145, 255 }

	local seg_fractions = {}
	local seg_colors = {}
	local display_remaining = nil
	local display_duration = nil

	if independent and num_segs > 1 then
		local ltr = _is_left_to_right()
		local active_by_slot = {}
		for _, d in ipairs(active_deployables) do
			if d.slot then
				active_by_slot[d.slot] = d
			end
		end

		local last_consumed_slot = nil
		if mod:get("lock_charge_slots") then
			if not last_known_max_charges or last_known_max_charges ~= num_segs then
				last_known_max_charges = num_segs
				last_known_charges = charges
				fixed_active_cd_slot = nil
				fixed_queued_cd_slots = {}
				fixed_ready_slots = {}
				for s = 1, num_segs do
					fixed_ready_slots[s] = ltr and (s > (num_segs - charges)) or (s <= charges)
				end
				if charges < num_segs then
					if ltr then
						fixed_active_cd_slot = 1
						for s = 2, num_segs - charges do
							table.insert(fixed_queued_cd_slots, s)
						end
					else
						fixed_active_cd_slot = num_segs
						for s = num_segs - 1, charges + 1, -1 do
							table.insert(fixed_queued_cd_slots, s)
						end
					end
				end
			else
				if last_known_charges and charges < last_known_charges then
					local diff = last_known_charges - charges
					for _ = 1, diff do
						local consumed_slot = nil
						local start_s = ltr and 1 or num_segs
						local end_s = ltr and num_segs or 1
						local step_s = ltr and 1 or -1
						for s = start_s, end_s, step_s do
							if fixed_ready_slots[s] then
								consumed_slot = s
								break
							end
						end
						if consumed_slot then
							last_consumed_slot = consumed_slot
							fixed_ready_slots[consumed_slot] = false
							if not fixed_active_cd_slot then
								fixed_active_cd_slot = consumed_slot
							else
								table.insert(fixed_queued_cd_slots, consumed_slot)
							end
						end
					end
				elseif last_known_charges and charges > last_known_charges then
					local diff = charges - last_known_charges
					for _ = 1, diff do
						if fixed_active_cd_slot then
							fixed_ready_slots[fixed_active_cd_slot] = true
						end
						fixed_active_cd_slot = table.remove(fixed_queued_cd_slots, 1)
					end
				end

				if charges == num_segs then
					fixed_active_cd_slot = nil
					fixed_queued_cd_slots = {}
					for s = 1, num_segs do
						fixed_ready_slots[s] = true
					end
				elseif not fixed_active_cd_slot and charges < num_segs then
					local start_s = ltr and 1 or num_segs
					local end_s = ltr and num_segs or 1
					local step_s = ltr and 1 or -1
					for s = start_s, end_s, step_s do
						if not fixed_ready_slots[s] then
							fixed_active_cd_slot = s
							break
						end
					end
				end

				local ready_count = 0
				for s = 1, num_segs do
					if fixed_ready_slots[s] then
						ready_count = ready_count + 1
					end
				end
				if ready_count ~= charges then
					fixed_ready_slots = {}
					local assigned = 0
					local start_s = ltr and num_segs or 1
					local end_s = ltr and 1 or num_segs
					local step_s = ltr and -1 or 1
					for s = start_s, end_s, step_s do
						if s ~= fixed_active_cd_slot and assigned < charges then
							fixed_ready_slots[s] = true
							assigned = assigned + 1
						else
							fixed_ready_slots[s] = false
						end
					end
					if assigned < charges and fixed_active_cd_slot then
						fixed_ready_slots[fixed_active_cd_slot] = true
						fixed_active_cd_slot = nil
					end
				end
			end
			last_known_charges = charges
		end

		if has_buff then
			local b_slot
			if mod:get("lock_charge_slots") then
				if last_consumed_slot and not active_by_slot[last_consumed_slot] then
					current_buff_slot = last_consumed_slot
					b_slot = current_buff_slot
				elseif current_buff_slot and not active_by_slot[current_buff_slot] then
					b_slot = current_buff_slot
				else
					local start_s = ltr and 1 or num_segs
					local end_s = ltr and num_segs or 1
					local step_s = ltr and 1 or -1
					for s = start_s, end_s, step_s do
						if not fixed_ready_slots[s] and not active_by_slot[s] then
							b_slot = s
							break
						end
					end
					b_slot = b_slot or (ltr and 1 or num_segs)
					current_buff_slot = b_slot
				end
			else
				b_slot = _get_active_slot(1, 1, charges, num_segs)
				b_slot = ltr and num_segs - b_slot + 1 or b_slot
			end

			if not active_by_slot[b_slot] and (num_active == 0 or mod:get("lock_charge_slots")) then
				active_by_slot[b_slot] = {
					remaining = buff_remaining,
					duration = buff_duration,
					fraction = math.clamp(buff_remaining / buff_duration, 0, 1),
				}
			end
		else
			current_buff_slot = nil
		end

		local any_active = false
		for s, d in pairs(active_by_slot) do
			slot_cooldown_start[s] = nil
		end

		for i = 1, num_segs do
			if active_by_slot[i] then
				any_active = true
				local f = active_by_slot[i].fraction
				seg_fractions[i] = f
				seg_colors[i] = (use_scriers and _get_peril_color(f)) or _get_active_color(f)
				if not display_remaining or active_by_slot[i].remaining < display_remaining then
					display_remaining = active_by_slot[i].remaining
					display_duration = active_by_slot[i].duration
				end
			end
		end

		if any_active then
			mode = (use_scriers and "peril") or "active"
			state.timer_visible = true
			cooldown_start_value = nil
			charge_cooldown_start = nil
		end

		local cd_slot_used = nil
		if mod:get("lock_charge_slots") then
			cd_slot_used = fixed_active_cd_slot
			local s_prog = 0
			if fixed_active_cd_slot then
				if is_smooth then
					if
						not slot_cooldown_start[fixed_active_cd_slot]
						or missing_charge > slot_cooldown_start[fixed_active_cd_slot]
					then
						slot_cooldown_start[fixed_active_cd_slot] = missing_charge
					end
					s_prog = (slot_cooldown_start[fixed_active_cd_slot] > 0)
							and math.clamp(1 - (missing_charge / slot_cooldown_start[fixed_active_cd_slot]), 0, 1)
						or 0
				else
					slot_cooldown_start[fixed_active_cd_slot] = nil
					s_prog = (max_charge_cd > 0) and math.clamp(1 - (missing_charge / max_charge_cd), 0, 1)
						or math.clamp(charge_progress, 0, 1)
				end
			end

			for i = 1, num_segs do
				if not active_by_slot[i] then
					if fixed_ready_slots[i] then
						slot_cooldown_start[i] = nil
						seg_fractions[i] = 1.0
						seg_colors[i] = { ready_color[1], ready_color[2], ready_color[3], ready_color[4] }
					elseif has_cd and i == fixed_active_cd_slot then
						seg_fractions[i] = s_prog
						seg_colors[i] = _get_cooldown_color(s_prog)
					else
						slot_cooldown_start[i] = nil
						seg_fractions[i] = 0.0
						seg_colors[i] = _get_cooldown_color(0.0)
					end
				end
			end
		else
			local free_slots = {}
			for i = 1, num_segs do
				local slot = ltr and num_segs - i + 1 or i
				if not active_by_slot[slot] then
					free_slots[#free_slots + 1] = slot
				end
			end

			if #free_slots > 0 then
				local ready_to_give = math.clamp(charges, 0, #free_slots)
				local ready_slot_map = {}

				for k = 1, ready_to_give do
					ready_slot_map[free_slots[k]] = true
				end

				local cd_given = false
				for _, slot_idx in ipairs(free_slots) do
					if ready_slot_map[slot_idx] then
						slot_cooldown_start[slot_idx] = nil
						seg_fractions[slot_idx] = 1.0
						seg_colors[slot_idx] = { ready_color[1], ready_color[2], ready_color[3], ready_color[4] }
					elseif has_cd and not cd_given then
						cd_given = true
						cd_slot_used = slot_idx
						local s_prog
						if is_smooth then
							if not slot_cooldown_start[slot_idx] or missing_charge > slot_cooldown_start[slot_idx] then
								slot_cooldown_start[slot_idx] = missing_charge
							end
							s_prog = (slot_cooldown_start[slot_idx] > 0)
									and math.clamp(1 - (missing_charge / slot_cooldown_start[slot_idx]), 0, 1)
								or 0
						else
							slot_cooldown_start[slot_idx] = nil
							s_prog = (max_charge_cd > 0) and math.clamp(1 - (missing_charge / max_charge_cd), 0, 1)
								or math.clamp(charge_progress, 0, 1)
						end
						seg_fractions[slot_idx] = s_prog
						seg_colors[slot_idx] = _get_cooldown_color(s_prog)
					else
						slot_cooldown_start[slot_idx] = nil
						seg_fractions[slot_idx] = 0.0
						seg_colors[slot_idx] = _get_cooldown_color(0.0)
					end
				end
			end
		end

		if not any_active then
			if charges == max_charges then
				slot_cooldown_start = {}
				cooldown_start_value = nil
				charge_cooldown_start = nil
			end

			if has_cd then
				mode = "cooldown"
				local target_timer = mod:get("cooldown_target_timer") or "next_charge"
				if target_timer == "until_full" and uses_charges and max_charges > 1 then
					display_remaining = missing_total
					if is_smooth then
						if not cooldown_start_value or missing_total > cooldown_start_value then
							cooldown_start_value = missing_total
						end
						display_duration = cooldown_start_value
					else
						cooldown_start_value = nil
						display_duration = max_charge_cd * max_charges
					end
				else
					display_remaining = missing_charge
					local cd_ref = (cd_slot_used and slot_cooldown_start[cd_slot_used]) or missing_charge
					if is_smooth then
						display_duration = cd_ref
					else
						display_duration = max_charge_cd
					end
				end
				state.timer_visible = true
			elseif charges == max_charges and mod:get("always_show_bar") then
				mode = "ready"
			else
				cooldown_start_value = nil
				charge_cooldown_start = nil
				slot_cooldown_start = {}
			end
		end
	elseif num_active > 0 or has_buff then
		current_buff_slot = nil
		cooldown_start_value = nil
		charge_cooldown_start = nil
		mode = (use_scriers and "peril") or "active"
		local act_rem = (num_active > 0) and active_deployables[1].remaining or buff_remaining
		local act_dur = (num_active > 0) and active_deployables[1].duration or buff_duration
		local act_frac = math.clamp(act_rem / act_dur, 0, 1)
		display_remaining = act_rem
		display_duration = act_dur

		local target_bar = mod:get("cooldown_target_bar") or "until_full"
		local bar_frac = act_frac
		if target_bar == "until_full" and max_charges > 1 and mode ~= "peril" then
			bar_frac = math.clamp((charges + act_frac) / max_charges, 0, 1)
		end

		for i = 1, num_segs do
			if num_segs == 1 then
				seg_fractions[i] = bar_frac
			else
				local seg_lo = (i - 1) / num_segs
				local seg_hi = i / num_segs
				if bar_frac >= seg_hi then
					seg_fractions[i] = 1.0
				elseif bar_frac <= seg_lo then
					seg_fractions[i] = 0.0
				else
					seg_fractions[i] = (bar_frac - seg_lo) * num_segs
				end
			end
			local is_ready_block = (num_segs > 1 and i <= charges and mode ~= "peril")
			if is_ready_block then
				seg_colors[i] = { ready_color[1], ready_color[2], ready_color[3], ready_color[4] }
			else
				seg_colors[i] = (mode == "peril" and _get_peril_color(act_frac)) or _get_active_color(act_frac)
			end
		end
		if mode ~= "peril" then
			_apply_consume_order(seg_fractions, seg_colors)
		end
		state.timer_visible = true
	elseif has_cd then
		mode = "cooldown"
		local target_timer = mod:get("cooldown_target_timer") or "next_charge"
		if target_timer == "until_full" and uses_charges and max_charges > 1 then
			display_remaining = missing_total
			if is_smooth then
				if not cooldown_start_value or missing_total > cooldown_start_value then
					cooldown_start_value = missing_total
				end
				display_duration = cooldown_start_value
			else
				cooldown_start_value = nil
				display_duration = max_charge_cd * max_charges
			end
		else
			display_remaining = missing_charge
			if is_smooth then
				if not cooldown_start_value or missing_charge > cooldown_start_value then
					cooldown_start_value = missing_charge
				end
				display_duration = cooldown_start_value
			else
				cooldown_start_value = nil
				display_duration = max_charge_cd
			end
		end

		local bar_prog
		if is_smooth and cooldown_start_value and cooldown_start_value > 0 then
			bar_prog = math.clamp(1 - (display_remaining / cooldown_start_value), 0, 1)
		else
			bar_prog = (max_charge_cd > 0) and math.clamp(1 - (missing_charge / max_charge_cd), 0, 1)
				or math.clamp(charge_progress, 0, 1)
		end

		local target_bar = mod:get("cooldown_target_bar") or "until_full"
		local bar_frac = bar_prog
		if target_bar == "until_full" and max_charges > 1 then
			bar_frac = math.clamp((charges + bar_prog) / max_charges, 0, 1)
		end

		for i = 1, num_segs do
			if num_segs == 1 then
				seg_fractions[i] = bar_frac
			else
				local seg_lo = (i - 1) / num_segs
				local seg_hi = i / num_segs
				if bar_frac >= seg_hi then
					seg_fractions[i] = 1.0
				elseif bar_frac <= seg_lo then
					seg_fractions[i] = 0.0
				else
					seg_fractions[i] = (bar_frac - seg_lo) * num_segs
				end
			end
			local is_ready_block = (target_bar == "until_full" and num_segs > 1 and i <= charges)
			seg_colors[i] = is_ready_block and { ready_color[1], ready_color[2], ready_color[3], ready_color[4] }
				or _get_cooldown_color(bar_prog)
		end
		_apply_consume_order(seg_fractions, seg_colors)
		state.timer_visible = true
	else
		cooldown_start_value = nil
		charge_cooldown_start = nil
		if charges == max_charges and mod:get("always_show_bar") then
			mode = "ready"
			for i = 1, num_segs do
				seg_fractions[i] = 1.0
				seg_colors[i] = { ready_color[1], ready_color[2], ready_color[3], ready_color[4] }
			end
		end
	end

	if state.timer_visible then
		local display_rate = mode == "cooldown" and cooldown_rate or 1
		state.bar_visible = true
		state.remaining = (display_remaining or 0) / display_rate
		state.duration = (display_duration or 0) / display_rate
		state.mode = mode
		state.timer_text = string.format(mod:get("show_decimals") ~= false and "%.1f" or "%d", state.remaining)
	end

	state.cooldown_remaining = (missing_charge or 0) / cooldown_rate
	state.cooldown_duration = (max_charge_cd or 0) / cooldown_rate
	state.cooldown_fraction = (max_charge_cd and max_charge_cd > 0)
			and math.clamp(1 - (missing_charge / max_charge_cd), 0, 1)
		or charge_progress
	state.active_remaining = (buff_remaining and buff_remaining >= MIN_TIME and buff_remaining)
		or (active_deployables and active_deployables[1] and active_deployables[1].remaining)
		or 0
	state.active_duration = (buff_duration and buff_duration > 0 and buff_duration)
		or (active_deployables and active_deployables[1] and active_deployables[1].duration)
		or 0
	state.active_fraction = (state.active_duration > 0)
			and math.clamp(state.active_remaining / state.active_duration, 0, 1)
		or 0

	local total_frac = 0
	for i = 1, num_segs do
		total_frac = total_frac + (seg_fractions[i] or 0)
	end
	state.fraction = math.clamp(total_frac / num_segs, 0, 1)
	state.segment_fractions = seg_fractions
	state.segment_colors = seg_colors

	if seg_colors[1] then
		bar_color[2], bar_color[3], bar_color[4] = seg_colors[1][2], seg_colors[1][3], seg_colors[1][4]
	end

	if mod:get("use_progress_color_text") == false then
		local c = _color("text_color", { 255, 216, 229, 207 })
		text_color[2], text_color[3], text_color[4] = c[2], c[3], c[4]
	elseif mode == "cooldown" then
		local cd_prog = (state.duration and state.duration > 0)
				and math.clamp(1 - (state.remaining / state.duration), 0, 1)
			or state.fraction
		local cd_c = _get_cooldown_color(cd_prog)
		text_color[2], text_color[3], text_color[4] = cd_c[2], cd_c[3], cd_c[4]
	elseif mode == "ready" then
		text_color[2], text_color[3], text_color[4] = ready_color[2], ready_color[3], ready_color[4]
	elseif mode == "peril" then
		_apply_peril_color(state.fraction, text_color)
	else
		local dur_frac = (state.duration and state.duration > 0) and math.clamp(state.remaining / state.duration, 0, 1)
			or 0
		_apply_progress_color(dur_frac, text_color)
	end
end

local function _by_start_time(a, b)
	return a.start_time < b.start_time
end

local function _get_blitz_timers(player_unit, ability_group, tracked)
	local timers = {}
	local t = Managers.time:time("gameplay")
	for unit, data in pairs(mod.tracked_deployables) do
		if data.ability_group == ability_group then
			local remaining, is_infinite = _get_deployable_remaining(data, t)
			if remaining <= 0 then
				mod.tracked_deployables[unit] = nil
			elseif not is_infinite then
				timers[#timers + 1] =
					{ source = unit, remaining = remaining, duration = data.duration, start_time = data.start_time }
			end
		end
	end
	table.sort(timers, _by_start_time)

	local buff_extension = tracked.buff_templates and ScriptUnit.has_extension(player_unit, "buff_system")
	if buff_extension then
		local remaining, duration = _get_buff_remaining_time(buff_extension, tracked.buff_templates, player_unit)
		if remaining and remaining >= MIN_TIME then
			timers[#timers + 1] = { source = "buff", remaining = remaining, duration = duration }
		end
	end

	return timers
end

local blitz_cooldown_start = nil
local blitz_cooldown_charges = nil
local blitz_cooldown_slot = nil

local function _get_blitz_cooldown_progress(missing, cost, charges)
	if mod:get("cooldown_display_mode") == "full" then
		blitz_cooldown_start = nil
		return math.clamp(1 - missing / cost, 0, 1)
	end

	if not blitz_cooldown_start or charges > blitz_cooldown_charges or missing > blitz_cooldown_start then
		blitz_cooldown_start = missing
	end
	blitz_cooldown_charges = charges
	return math.clamp(1 - missing / blitz_cooldown_start, 0, 1)
end

local function _get_soonest_timer(timers)
	local soonest = timers[1]
	for i = 2, #timers do
		if timers[i].remaining < soonest.remaining then
			soonest = timers[i]
		end
	end
	return soonest
end

local function _get_idle_segments(ready_color)
	local num_segments = state.segments
	local charges = state.charges
	local cooldown_remaining = state.cooldown_remaining or 0
	if charges < state.max_charges and cooldown_remaining > 0 and cooldown_remaining <= MIN_TIME then
		charges = charges + 1
	end

	local fractions = {}
	local colors = {}
	for i = 1, num_segments do
		if num_segments == 1 then
			fractions[i] = charges / math.max(1, state.max_charges)
		else
			fractions[i] = i <= charges and 1 or 0
		end
		colors[i] = ready_color
	end
	_apply_consume_order(fractions, colors)
	return fractions, colors
end

local blitz_empty_slots = {}
local blitz_num_slots = nil
local blitz_timer_slots = {}

local function _update_blitz_empty_slots(charges, num_segments)
	if blitz_num_slots ~= num_segments then
		blitz_num_slots = num_segments
		blitz_empty_slots = {}
	end

	local num_empty = math.max(0, num_segments - charges)
	while #blitz_empty_slots > num_empty do
		table.remove(blitz_empty_slots, 1)
	end

	local is_empty = {}
	for i = 1, #blitz_empty_slots do
		is_empty[blitz_empty_slots[i]] = true
	end
	for slot = num_segments, 1, -1 do
		if #blitz_empty_slots < num_empty and not is_empty[slot] then
			blitz_empty_slots[#blitz_empty_slots + 1] = slot
			is_empty[slot] = true
		end
	end
	return is_empty
end

local function _get_free_blitz_slot(timer_by_slot, num_segments)
	for i = #blitz_empty_slots, 1, -1 do
		if not timer_by_slot[blitz_empty_slots[i]] then
			return blitz_empty_slots[i]
		end
	end
	for slot = num_segments, 1, -1 do
		if not timer_by_slot[slot] then
			return slot
		end
	end
end

local function _get_blitz_timer_slots(timers, charges, num_segments, is_fixed)
	local timer_by_slot = {}
	local num_timers = math.min(#timers, num_segments)
	if not is_fixed then
		for i = 1, num_timers do
			timer_by_slot[_get_active_slot(i, num_timers, charges, num_segments)] = timers[i]
		end
		return timer_by_slot
	end

	local slots = {}
	for i = 1, num_timers do
		local source = timers[i].source
		local slot = blitz_timer_slots[source]
		if slot and slot <= num_segments and not timer_by_slot[slot] then
			slots[source] = slot
			timer_by_slot[slot] = timers[i]
		end
	end
	for i = 1, num_timers do
		local source = timers[i].source
		if not slots[source] then
			local slot = _get_free_blitz_slot(timer_by_slot, num_segments)
			slots[source] = slot
			timer_by_slot[slot] = timers[i]
		end
	end
	blitz_timer_slots = slots
	return timer_by_slot
end

local function _get_independent_blitz_segments(timers, charges, num_segments, progress, missing, ready_color)
	local is_fixed = mod:get("lock_charge_slots") == true
	local is_empty = is_fixed and _update_blitz_empty_slots(charges, num_segments)
	local timer_by_slot = _get_blitz_timer_slots(timers, charges, num_segments, is_fixed)
	local fractions = {}
	local colors = {}
	local num_free = 0
	local is_cooldown_shown = false
	for i = 1, num_segments do
		local timer = timer_by_slot[i]
		if timer then
			fractions[i] = math.clamp(timer.remaining / timer.duration, 0, 1)
			colors[i] = _get_active_color(fractions[i])
		else
			num_free = num_free + 1
			local is_ready = num_free <= charges
			local is_next = num_free == charges + 1
			if is_fixed then
				is_ready = not is_empty[i]
				is_next = i == blitz_empty_slots[1]
			end
			if is_next and not is_fixed and i ~= blitz_cooldown_slot and mod:get("cooldown_display_mode") ~= "full" then
				blitz_cooldown_start = missing
				progress = 0
			end
			if is_next then
				blitz_cooldown_slot = i
				is_cooldown_shown = true
			end
			fractions[i] = is_ready and 1 or is_next and progress or 0
			colors[i] = is_ready and ready_color or _get_cooldown_color(fractions[i])
		end
	end
	if not is_cooldown_shown then
		blitz_cooldown_start = nil
		blitz_cooldown_slot = nil
	end
	return fractions, colors
end

local function _get_blitz_segments(timers, charges, max_charges, has_cooldown, progress, missing)
	local ready_color = _color("ready_charge_color", { 255, 80, 145, 255 })
	local is_until_full = (mod:get("cooldown_target_bar") or "until_full") == "until_full" and max_charges > 1
	local num_segments = is_until_full and mod:get("segment_bar") ~= false and math.min(max_charges, MAX_SEGMENTS) or 1
	local cooldown_progress = has_cooldown and progress or 0
	local fractions, colors

	if mod:get("independent_charge_tracking") ~= false and math.max(num_segments, #timers) > 1 then
		num_segments = math.min(math.max(num_segments, #timers), MAX_SEGMENTS)
		fractions, colors =
			_get_independent_blitz_segments(timers, charges, num_segments, cooldown_progress, missing, ready_color)
	else
		blitz_num_slots = nil
		local timer = _get_soonest_timer(timers)
		if timer then
			blitz_cooldown_start = nil
		end
		local current = timer and math.clamp(timer.remaining / timer.duration, 0, 1) or cooldown_progress
		local color = timer and _get_active_color(current) or _get_cooldown_color(current)
		fractions = {}
		colors = {}
		if num_segments > 1 then
			for i = 1, num_segments do
				fractions[i] = math.clamp(charges + current - i + 1, 0, 1)
				colors[i] = i <= charges and ready_color or color
			end
		elseif timer or has_cooldown then
			fractions[1] = is_until_full and math.clamp((charges + current) / max_charges, 0, 1) or current
			colors[1] = color
		else
			fractions[1] = charges / math.max(1, max_charges)
			colors[1] = ready_color
		end
	end

	_apply_consume_order(fractions, colors)
	return fractions, colors
end

local function _set_bar_segments(fractions, colors)
	local total = 0
	for i = 1, #fractions do
		total = total + fractions[i]
	end

	state.segments = #fractions
	state.fraction = total / #fractions
	state.segment_fractions = fractions
	state.segment_colors = colors
	bar_color[2], bar_color[3], bar_color[4] = colors[1][2], colors[1][3], colors[1][4]
end

local function _get_blitz_timer(player_unit, ability_extension, timers, cost, max_charges, missing_charge, progress)
	if #timers > 0 then
		local soonest = _get_soonest_timer(timers)
		local color = _get_active_color(math.clamp(soonest.remaining / soonest.duration, 0, 1))
		return soonest.remaining, soonest.duration, "active", color
	end

	local is_until_full = mod:get("cooldown_target_timer") == "until_full"
	local faith = ability_extension:remaining_ability_resource(COMBAT_ABILITY)
	local missing = is_until_full and max_charges * cost - faith or missing_charge
	local full = is_until_full and max_charges * cost or cost
	local buff_extension = ScriptUnit.has_extension(player_unit, "buff_system")
	local rate = _get_faith_per_second(ability_extension, buff_extension)
	return missing / rate, full / rate, "cooldown", _get_cooldown_color(progress)
end

local function _resolve_blitz_bar(player_unit, ability_extension, timers, charges, max_charges, is_combat_shown)
	local cost = ability_extension:get_ability_resource_cost_per_use(BLITZ_ABILITY)
	local faith = ability_extension:remaining_ability_resource(COMBAT_ABILITY)
	local missing_charge = charges < max_charges and math.max(0, (charges + 1) * cost - faith) or 0
	local has_cooldown = mod:get("track_cooldown") ~= false and missing_charge > MIN_TIME
	local is_running = #timers > 0 or has_cooldown

	if not has_cooldown then
		blitz_cooldown_start = nil
	end
	if not state.bar_visible and not is_running and not mod:get("always_show_bar") then
		blitz_num_slots = nil
		return
	end

	local progress = has_cooldown and _get_blitz_cooldown_progress(missing_charge, cost, charges) or 1
	local fractions, colors = _get_blitz_segments(timers, charges, max_charges, has_cooldown, progress, missing_charge)
	local timer_text = ""
	local remaining, duration, mode, color
	if is_running then
		remaining, duration, mode, color =
			_get_blitz_timer(player_unit, ability_extension, timers, cost, max_charges, missing_charge, progress)
		timer_text = string.format(mod:get("show_decimals") ~= false and "%.1f" or "%d", remaining)
		if mod:get("use_progress_color_text") == false then
			color = _color("text_color", { 255, 216, 229, 207 })
		end
	end

	if is_combat_shown then
		local blitz = state.blitz
		blitz.fractions = fractions
		blitz.colors = colors
		blitz.timer_text = timer_text
		blitz.text_color = color
		blitz.mode = mode
		if not state.bar_visible then
			_set_bar_segments(_get_idle_segments(_color("ready_charge_color", { 255, 80, 145, 255 })))
		end
	else
		_set_bar_segments(fractions, colors)
		if is_running then
			state.timer_visible = true
			state.remaining = remaining
			state.duration = duration
			state.mode = mode
			state.timer_text = timer_text
			text_color[2], text_color[3], text_color[4] = color[2], color[3], color[4]
		end
	end

	state.bar_visible = true
	state.mode = state.mode or "ready"
end

local function _resolve_blitz(player_unit, ability_extension, is_combat_shown)
	if mod:get("show_dauntless") == false then
		return
	end

	local blitz_ability = ability_extension:equipped_abilities()[BLITZ_ABILITY]
	local ability_group = blitz_ability and blitz_ability.ability_group
	local tracked = ability_group and ABILITY_GROUPS.dauntless[ability_group]
	if not tracked or mod:get(tracked.setting_id) == false then
		return
	end

	local charges, max_charges = _get_faith_charges(ability_extension, BLITZ_ABILITY)
	charges = math.floor(charges + 0.0001)
	if is_combat_shown then
		local charges_color = { 255, 255, 255, 255 }
		_apply_charges_color(charges, max_charges, charges_color)
		state.blitz = {
			charges = charges,
			charges_visible = _are_charges_shown(charges, max_charges),
			charges_color = charges_color,
		}
	else
		state.charges = charges
		state.max_charges = max_charges
		_resolve_charges()
	end

	local timers = _get_blitz_timers(player_unit, ability_group, tracked)
	_resolve_blitz_bar(player_unit, ability_extension, timers, charges, max_charges, is_combat_shown)
end

local function _resolve_notches()
	state.notch_spacing = mod:get("show_notches") ~= false and (mod:get("notch_spacing") or 25) or 0
	state.notch_len_pct = (mod:get("notch_length") or 40) / 100
	state.notch_width = math.max(1, tonumber(mod:get("notch_width")) or 2)
	state.notch_color = _color("notch_color", { 255, 35, 25, 55 })
end

mod.get_notch_count = function(segment_length)
	local spacing = state.notch_spacing
	return spacing > 0 and math.max(1, math.round(segment_length / spacing) - 1) or 0
end

local function _is_hogtied(player_unit)
	local unit_data_extension = ScriptUnit.has_extension(player_unit, "unit_data_system")
	return unit_data_extension and PlayerUnitStatus.is_hogtied(unit_data_extension:read_component("character_state"))
end

local function _resolve()
	state.blitz = nil
	state.bar_visible = false
	state.timer_visible = false
	state.remaining = 0
	state.duration = 0
	state.fraction = 0
	state.timer_text = ""
	state.mode = nil
	state.charges_visible = false
	state.charges = 0
	state.max_charges = 1
	state.segments = 1
	state.segment_gap = mod:get("segment_gap") or 3
	state.notch_spacing = 0
	state.notch_len_pct = 0.5
	state.notch_width = 2
	state.notch_color = nil
	state.segment_colors = nil
	state.segment_fractions = nil
	state.charge_progress = 0
	state.bubble_visible = false
	state.bubble_percent = 0
	state.bubble_text = ""

	if not mod:is_enabled() then
		cooldown_start_value = nil
		charge_cooldown_start = nil
		return
	end

	local game_mode_manager = Managers.state.game_mode
	local game_mode_name = game_mode_manager and game_mode_manager:game_mode_name()
	if not game_mode_name or game_mode_name == "hub" or game_mode_name == "prologue_hub" then
		cooldown_start_value = nil
		charge_cooldown_start = nil
		return
	end

	local player = Managers.player:local_player(1)
	local player_unit = player and player.player_unit
	if not player_unit or not HEALTH_ALIVE[player_unit] or _is_hogtied(player_unit) then
		fixed_active_cd_slot = nil
		fixed_queued_cd_slots = {}
		fixed_ready_slots = {}
		last_known_charges = nil
		last_known_max_charges = nil
		current_buff_slot = nil
		return
	end

	local ability_extension = ScriptUnit.has_extension(player_unit, "ability_system")
	if not ability_extension then
		return
	end

	local charges, max_charges = mod.get_combat_ability_charges(ability_extension)

	state.charges = charges
	state.max_charges = max_charges

	local target_bar = mod:get("cooldown_target_bar") or "until_full"
	if target_bar == "until_full" and max_charges > 1 and mod:get("segment_bar") ~= false then
		state.segments = max_charges
	else
		state.segments = 1
	end

	local archetype_name = player:archetype_name()
	local equipped = ability_extension:equipped_abilities()
	local combat_ability = equipped and equipped[COMBAT_ABILITY]
	local ability_group = combat_ability and combat_ability.ability_group
	local per_class = ABILITY_GROUPS[archetype_name]
	local tracked = per_class and ability_group and per_class[ability_group]
	if not tracked then
		if archetype_name == "dauntless" then
			_resolve_blitz(player_unit, ability_extension, false)
			_resolve_notches()
		end
		return
	end

	if mod:get(CLASS_SETTINGS[archetype_name]) == false then
		return
	end

	local default_setting_id = combat_ability and BASE_COMBAT_ABILITIES[combat_ability.name]
	local setting_id = default_setting_id or tracked.setting_id
	local ability_enabled = mod:get(setting_id) ~= false
	local active_deployables = _get_active_deployables(ability_group)

	if ability_enabled then
		_resolve_bubble(active_deployables)
		_resolve_charges()
	end

	local buff_extension = ScriptUnit.has_extension(player_unit, "buff_system")
	if buff_extension then
		_resolve_timer(
			player_unit,
			archetype_name,
			ability_group,
			tracked,
			ability_enabled,
			ability_extension,
			buff_extension,
			active_deployables
		)
	end

	if state.timer_visible then
		state.bar_visible = true
	elseif ability_enabled and mod:get("always_show_bar") then
		state.bar_visible = true
		state.mode = "ready"
		_set_bar_segments(_get_idle_segments(_color("ready_charge_color", { 255, 80, 145, 255 })))
	end

	if archetype_name == "dauntless" and (not ability_enabled or mod:get("show_second_ability") ~= false) then
		_resolve_blitz(player_unit, ability_extension, ability_enabled)
	end

	_resolve_notches()
end

local function _is_aiming()
	local player = Managers.player:local_player_safe(1)
	local player_unit = player and player.player_unit
	local unit_data_extension = player_unit and ScriptUnit.has_extension(player_unit, "unit_data_system")
	return unit_data_extension and unit_data_extension:read_component("alternate_fire").is_active
end

local idle_factor = 1
local last_fade_time = nil

local function _update_idle_factor(is_running, now)
	local target = (is_running or not mod:get("always_show_bar")) and 1 or (mod:get("idle_opacity") or 1)
	local fade_time = mod:get("idle_fade_time") or 0
	if fade_time <= 0 or not now or not last_fade_time then
		idle_factor = target
	else
		local step = (now - last_fade_time) / fade_time
		if idle_factor < target then
			idle_factor = math.min(target, idle_factor + step)
		else
			idle_factor = math.max(target, idle_factor - step)
		end
	end
	last_fade_time = now
end

local function _apply_visibility_filters(now)
	if mod:get("hide_while_aiming") and _is_aiming() then
		last_fade_time = now
		state.bar_visible = false
		state.timer_visible = false
		state.charges_visible = false
		state.bubble_visible = false
		state.blitz = nil
		return
	end

	local blitz = state.blitz
	local is_running = state.timer_visible or (blitz and blitz.text_color ~= nil)
	_update_idle_factor(is_running, now)
	state.alpha = (mod:get("gauge_alpha") or 1) * idle_factor

	local phase = mod:get("timer_text_phase") or "both"
	if phase == "both" then
		return
	end
	local wants_cooldown = phase == "cooldown"
	if state.timer_visible and (state.mode == "cooldown") ~= wants_cooldown then
		state.timer_visible = false
	end
	if blitz and blitz.text_color and (blitz.mode == "cooldown") ~= wants_cooldown then
		blitz.text_color = nil
	end
end

mod.get_ability_state = function()
	local time_manager = Managers.time
	local now = time_manager and time_manager:has_timer("main") and time_manager:time("main")
	if not now or now ~= last_resolve_time then
		last_resolve_time = now
		_resolve()
		_apply_visibility_filters(now)
	end
	return state
end
