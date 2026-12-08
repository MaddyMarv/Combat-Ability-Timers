local mod = get_mod("ability_timer")

require("scripts/ui/hud/elements/hud_element_base")
local UIWidget = require("scripts/managers/ui/ui_widget")
local UIFontSettings = require("scripts/managers/ui/ui_font_settings")

local HudElementAbilityTimerSisterCharges = class("HudElementAbilityTimerSisterCharges", "HudElementBase")

local ROOT_X = 695
local BAR_Y = 654
local STAMINA_STYLE_GAP = 12
local TEXT_SIZE = { 110, 33.6 }

local function _create_definitions()
	local text_style = table.clone(UIFontSettings.hud_body)
	text_style.font_type = "machine_medium"
	text_style.font_size = 28
	text_style.drop_shadow = true
	text_style.text_horizontal_alignment = "right"
	text_style.text_vertical_alignment = "center"
	text_style.text_color = { 255, 255, 255, 255 }
	text_style.offset = { 0, 0, 1 }

	return {
		scenegraph_definition = {
			screen = {
				scale = "fit",
				size = { 1920, 1080 },
				position = { 0, 0, 0 },
			},
			root = {
				parent = "screen",
				horizontal_alignment = "left",
				vertical_alignment = "top",
				size = table.clone(TEXT_SIZE),
				position = { ROOT_X, 668, 100 },
			},
			charges_text = {
				parent = "root",
				horizontal_alignment = "center",
				vertical_alignment = "top",
				size = table.clone(TEXT_SIZE),
				position = { 0, 0, 0 },
			},
		},
		widget_definitions = {
			charges_text = UIWidget.create_definition({
				{
					pass_type = "text",
					style_id = "text",
					value = "",
					value_id = "text",
					style = text_style,
				},
			}, "charges_text", { visible = false }),
		},
	}
end

HudElementAbilityTimerSisterCharges.init = function(self, parent, draw_layer, start_scale)
	HudElementAbilityTimerSisterCharges.super.init(self, parent, draw_layer, start_scale, _create_definitions())
	self:apply_settings()
end

HudElementAbilityTimerSisterCharges.apply_settings = function(self)
	local is_vertical = mod:get("comp_orientation") == 1
	local bar_height = is_vertical and (mod:get("gauge_length") or 210) or (mod:get("gauge_thick") or 15)
	if not is_vertical and mod:get("bracket_style") == "stamina" then
		bar_height = bar_height * 2 + STAMINA_STYLE_GAP
	end

	self:set_scenegraph_position(
		"root",
		ROOT_X + (mod:get("dauntless_blitz_charges_x") or 0),
		BAR_Y + bar_height - 1 + (mod:get("dauntless_blitz_charges_y") or 0),
		100
	)

	local widget = self._widgets_by_name.charges_text
	widget.style.text.font_type = mod:get("number_font") or "machine_medium"
	widget.style.text.font_size = mod:get("dauntless_blitz_charges_text_size") or 28
	widget.style.text.text_horizontal_alignment = mod:get("dauntless_blitz_charges_text_alignment") or "right"
	widget.dirty = true
end

HudElementAbilityTimerSisterCharges.update = function(self, dt, t, ui_renderer, render_settings, input_service)
	HudElementAbilityTimerSisterCharges.super.update(self, dt, t, ui_renderer, render_settings, input_service)

	local ability_state = mod:get("show_native_hud") ~= false and mod.get_ability_state()
	local blitz = ability_state and ability_state.blitz
	local is_visible = blitz and blitz.charges_visible
	self:_set_visible(is_visible)
	if not is_visible then
		return
	end

	local widget = self._widgets_by_name.charges_text
	local text_color = widget.style.text.text_color
	local color = blitz.charges_color
	text_color[1] = 255 * (mod:get("gauge_alpha") or 1)
	text_color[2], text_color[3], text_color[4] = color[2], color[3], color[4]
	widget.content.text = string.format("%d", blitz.charges)
	widget.dirty = true
end

HudElementAbilityTimerSisterCharges._set_visible = function(self, visible)
	self._widgets_by_name.charges_text.content.visible = visible and true or false
end

return HudElementAbilityTimerSisterCharges
