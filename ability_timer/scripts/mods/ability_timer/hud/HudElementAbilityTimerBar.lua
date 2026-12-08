local mod = get_mod("ability_timer")

require("scripts/ui/hud/elements/hud_element_base")
local UIHudSettings = require("scripts/settings/ui/ui_hud_settings")
local UIWidget = require("scripts/managers/ui/ui_widget")

local HudElementAbilityTimerBar = class("HudElementAbilityTimerBar", "HudElementBase")

local function _create_scenegraph()
	local bar_w = 210
	local bar_h = 15

	return {
		screen = {
			scale = "fit",
			size = { 1920, 1080 },
			position = { 0, 0, 0 },
		},
		root = {
			parent = "screen",
			horizontal_alignment = "left",
			vertical_alignment = "top",
			size = { 210, 15 },
			position = { 600, 654, 100 },
		},
		bar = {
			parent = "root",
			horizontal_alignment = "left",
			vertical_alignment = "top",
			size = { bar_w, bar_h },
			position = { 0, 0, 0 },
		},
	}
end

local MAX_SEGMENTS = 10
local MAX_NOTCHES = 60
local BRACKET_WIDTH = 1.5
local BRACKET_LINE = 2.25
local BRACKET_GAP = 12
local BRACKET_INSET = 6
local BRACKET_OVERLAP = 3

local RECT_KEYS, BG_KEYS, FILL_KEYS, NOTCH_KEYS = {}, {}, {}, {}
for i = 1, MAX_SEGMENTS do
	RECT_KEYS[i] = "rect_" .. i
	BG_KEYS[i] = "bg_" .. i
	FILL_KEYS[i] = "fill_" .. i
end
for i = 1, MAX_NOTCHES do
	NOTCH_KEYS[i] = "notch_" .. i
end

local function _create_notch_passes()
	local passes = {}
	for i = 1, MAX_NOTCHES do
		passes[i] = {
			pass_type = "rect",
			style_id = NOTCH_KEYS[i],
			style = {
				visible = false,
				vertical_alignment = "top",
				horizontal_alignment = "left",
				color = { 255, 255, 255, 255 },
				offset = { 0, 0, 5 },
				size = { 0, 0 },
			},
		}
	end
	return passes
end

local function _create_widgets()
	local bg_passes = {}
	local fill_passes = {}
	local blitz_passes = {}
	local bracket_passes = {}

	for i = 1, MAX_SEGMENTS do
		bg_passes[i] = {
			visible = false,
			pass_type = "rect",
			style_id = "rect_" .. i,
			style = {
				color = { 160, 0, 0, 0 },
				offset = { 0, 0, 0 },
				size = { 0, 0 },
			},
		}
		fill_passes[i] = {
			visible = false,
			pass_type = "rect",
			style_id = "rect_" .. i,
			style = {
				color = { 220, 255, 255, 255 },
				offset = { 0, 0, 1 },
				size = { 0, 0 },
			},
		}
	end

	for i = 1, MAX_SEGMENTS do
		blitz_passes[#blitz_passes + 1] = {
			pass_type = "rect",
			style_id = "bg_" .. i,
			style = {
				vertical_alignment = "top",
				horizontal_alignment = "left",
				color = { 160, 0, 0, 0 },
				offset = { 0, 0, 0 },
				size = { 0, 0 },
			},
		}
		blitz_passes[#blitz_passes + 1] = {
			pass_type = "rect",
			style_id = "fill_" .. i,
			style = {
				vertical_alignment = "top",
				horizontal_alignment = "left",
				color = { 255, 255, 255, 255 },
				offset = { 0, 0, 1 },
				size = { 0, 0 },
			},
		}
	end

	for i = 1, 3 do
		bracket_passes[i] = {
			pass_type = "rect",
			style_id = "bracket_" .. i,
			style = {
				vertical_alignment = "top",
				horizontal_alignment = "left",
				color = { 255, 255, 255, 255 },
				offset = { 0, 0, 10 },
				size = { 0, 0 },
			},
		}
	end

	return {
		bar_bg = UIWidget.create_definition(bg_passes, "bar"),
		bar_fill = UIWidget.create_definition(fill_passes, "bar"),
		bar_notches = UIWidget.create_definition(_create_notch_passes(), "bar", { visible = false }),
		blitz_notches = UIWidget.create_definition(_create_notch_passes(), "bar", { visible = false }),
		blitz_bar = UIWidget.create_definition(blitz_passes, "bar", { visible = false }),
		rect_bracket = UIWidget.create_definition(bracket_passes, "bar", { visible = false }),
		bracket = UIWidget.create_definition({
			{
				visible = false,
				pass_type = "rotated_texture",
				style_id = "bracket",
				value = "content/ui/materials/hud/stamina_gauge",
				style = {
					vertical_alignment = "center",
					horizontal_alignment = "center",
					offset = { 0, 0, 10 },
					size = { 160, 14 },
					pivot = { 80, 7 },
					color = UIHudSettings.color_tint_main_2,
				},
			},
		}, "bar"),
	}
end

HudElementAbilityTimerBar.init = function(self, parent, draw_layer, start_scale)
	local definitions = {
		scenegraph_definition = _create_scenegraph(),
		widget_definitions = _create_widgets(),
	}

	HudElementAbilityTimerBar.super.init(self, parent, draw_layer, start_scale, definitions)

	self:set_scenegraph_position(
		"root",
		600 + (mod:get("bar_position_x") or 0),
		654 + (mod:get("bar_position_y") or 0),
		100
	)
end

HudElementAbilityTimerBar.update = function(self, dt, t, ui_renderer, render_settings, input_service)
	HudElementAbilityTimerBar.super.update(self, dt, t, ui_renderer, render_settings, input_service)

	if mod:get("show_native_hud") == false then
		self:_set_visible(false)
		return
	end

	local ability_state = mod.get_ability_state()
	if not ability_state or not (ability_state.bar_visible or ability_state.timer_visible) then
		self:_set_visible(false)
		return
	end

	self:_set_visible(true)

	local display_mode = mod:get("display_mode") or "both"
	local show_bar = display_mode == "both" or display_mode == "progress_only"

	local bar_bg = self._widgets_by_name.bar_bg
	local bar_fill = self._widgets_by_name.bar_fill
	local bracket = self._widgets_by_name.bracket

	local gauge_len = mod:get("gauge_length") or 210
	local gauge_thick = mod:get("gauge_thick") or 15
	local orientation = mod:get("comp_orientation") or 0
	local bar_dir = mod:get("bar_direction") or 1
	local alpha = mod:get("gauge_alpha") or 1.0

	local full_w = gauge_len
	local bar_h = gauge_thick
	local is_vertical = orientation == 1

	bracket.style.bracket.color[1] = 255 * alpha

	local frac = ability_state.fraction or 0

	if show_bar then
		bar_bg.content.visible = true
		bar_fill.content.visible = true

		if is_vertical then
			self:_set_scenegraph_size("bar", bar_h, full_w)
		else
			self:_set_scenegraph_size("bar", full_w, bar_h)
		end

		local blitz = ability_state.blitz
		local is_stamina_style = mod:get("bracket_style") == "stamina"
		if mod:get("show_bracket") ~= false and not blitz and not is_stamina_style then
			bracket.content.visible = true
			local spacing = 0
			bracket.style.bracket.size = { full_w + spacing, bar_h }
			bracket.style.bracket.pivot = { (full_w + spacing) / 2, bar_h / 2 }
			if is_vertical then
				bracket.style.bracket.angle = math.pi * 0.5
				bracket.style.bracket.offset = { 0, 0, 10 }
			else
				bracket.style.bracket.angle = 0
				bracket.style.bracket.offset = { 0, 0, 10 }
			end
			bracket.dirty = true
		else
			bracket.content.visible = false
		end

		local num_segments = math.clamp(ability_state.segments or 1, 1, MAX_SEGMENTS)
		local gap = (num_segments > 1) and (ability_state.segment_gap or 3) or 0

		local total_gaps = (num_segments - 1) * gap
		local main_h = blitz and not is_stamina_style and (bar_h - BRACKET_WIDTH) / 2 or bar_h
		local seg_len = math.max(1, (full_w - total_gaps) / num_segments)
		local notch_count = mod.get_notch_count(seg_len)
		if not blitz and not is_stamina_style then
			seg_len = math.floor(seg_len)
		end
		local src_color = ability_state.bar_color
		self:_update_blitz(blitz, full_w, main_h, is_vertical, bar_dir, alpha, is_stamina_style)
		self:_update_rect_bracket(blitz ~= nil, full_w, main_h, is_vertical, alpha, is_stamina_style)

		local charges = ability_state.charges or 0
		local ready_color = mod:get("ready_charge_color") or { 255, 80, 145, 255 }

		local seg_fractions = ability_state.segment_fractions
		for i = 1, num_segments do
			local seg_frac = (seg_fractions and seg_fractions[i])
			if not seg_frac then
				if num_segments == 1 then
					seg_frac = frac
				else
					local seg_lo = (i - 1) / num_segments
					local seg_hi = i / num_segments
					if frac >= seg_hi then
						seg_frac = 1.0
					elseif frac <= seg_lo then
						seg_frac = 0.0
					else
						seg_frac = (frac - seg_lo) * num_segments
					end
				end
			end
			seg_frac = math.clamp(seg_frac, 0, 1)
			local fill_size = seg_len * seg_frac
			if not blitz and not is_stamina_style then
				fill_size = math.floor(fill_size)
			end

			local bg_style = bar_bg.style["rect_" .. i]
			local fill_style = bar_fill.style["rect_" .. i]

			bg_style.color[1] = 160 * alpha

			local is_ready_block = (num_segments > 1 and i <= charges) or ability_state.mode == "ready"
			local seg_color = (ability_state.segment_colors and ability_state.segment_colors[i])
				or (is_ready_block and ready_color or src_color)
			fill_style.color[1] = (seg_color[1] or 255) * alpha
			fill_style.color[2] = seg_color[2]
			fill_style.color[3] = seg_color[3]
			fill_style.color[4] = seg_color[4]

			if is_vertical then
				local seg_start
				local fill_offset_y
				if bar_dir == 1 then
					seg_start = full_w - (i * seg_len + (i - 1) * gap)
					fill_offset_y = seg_start + (seg_len - fill_size)
				elseif bar_dir == 3 then
					seg_start = (i - 1) * (seg_len + gap)
					fill_offset_y = seg_start + math.floor((seg_len - fill_size) / 2)
				else
					seg_start = (i - 1) * (seg_len + gap)
					fill_offset_y = seg_start
				end

				bg_style.size = { main_h, seg_len }
				bg_style.offset = { 0, seg_start, 0 }

				fill_style.size = { main_h, fill_size }
				fill_style.offset = { 0, fill_offset_y, 1 }
				fill_style.horizontal_alignment = "left"
				fill_style.vertical_alignment = "top"
			else
				local seg_start
				local fill_offset_x
				if bar_dir == 2 then
					seg_start = full_w - (i * seg_len + (i - 1) * gap)
					fill_offset_x = seg_start + (seg_len - fill_size)
				elseif bar_dir == 3 then
					seg_start = (i - 1) * (seg_len + gap)
					fill_offset_x = seg_start + math.floor((seg_len - fill_size) / 2)
				else
					seg_start = (i - 1) * (seg_len + gap)
					fill_offset_x = seg_start
				end

				bg_style.size = { seg_len, main_h }
				bg_style.offset = { seg_start, 0, 0 }

				fill_style.size = { fill_size, main_h }
				fill_style.offset = { fill_offset_x, 0, 1 }
				fill_style.horizontal_alignment = "left"
				fill_style.vertical_alignment = blitz and "top" or "center"
			end
		end

		for j = num_segments + 1, MAX_SEGMENTS do
			local bg_style = bar_bg.style["rect_" .. j]
			local fill_style = bar_fill.style["rect_" .. j]
			bg_style.size = { 0, 0 }
			bg_style.color[1] = 0
			fill_style.size = { 0, 0 }
			fill_style.color[1] = 0
		end

		self:_update_notches(
			"bar_notches",
			bar_bg.style,
			RECT_KEYS,
			bar_fill.style,
			RECT_KEYS,
			num_segments,
			notch_count,
			seg_len,
			main_h,
			is_vertical,
			alpha
		)

		bar_bg.dirty = true
		bar_fill.dirty = true
		bracket.dirty = true
	else
		self:_update_blitz(nil)
		self._widgets_by_name.rect_bracket.content.visible = false
		bar_bg.content.visible = false
		bar_fill.content.visible = false
		self._widgets_by_name.bar_notches.content.visible = false
		bracket.content.visible = false
	end
end

HudElementAbilityTimerBar._update_blitz = function(
	self,
	blitz,
	length,
	thickness,
	is_vertical,
	direction,
	alpha,
	is_stamina_style
)
	local widget = self._widgets_by_name.blitz_bar
	widget.content.visible = blitz ~= nil and blitz.fractions ~= nil
	if not widget.content.visible then
		self._widgets_by_name.blitz_notches.content.visible = false
		return
	end

	local num_segments = #blitz.fractions
	local gap = num_segments > 1 and (mod:get("segment_gap") or 3) or 0
	local segment_length = math.max(1, (length - (num_segments - 1) * gap) / num_segments)
	local is_reversed = direction == (is_vertical and 1 or 2)
	local length_axis = is_vertical and 2 or 1
	local thickness_axis = is_vertical and 1 or 2
	local bottom_start = thickness + (is_stamina_style and BRACKET_GAP or BRACKET_WIDTH)

	for i = 1, MAX_SEGMENTS do
		local bg_style = widget.style["bg_" .. i]
		local fill_style = widget.style["fill_" .. i]
		local is_used = i <= num_segments
		bg_style.visible = is_used
		fill_style.visible = is_used

		if is_used then
			local fill_length = segment_length * blitz.fractions[i]
			local start = (i - 1) * (segment_length + gap)
			local fill_start = start
			if is_reversed then
				start = length - start - segment_length
				fill_start = start + segment_length - fill_length
			elseif direction == 3 then
				fill_start = start + (segment_length - fill_length) / 2
			end

			bg_style.size[length_axis], bg_style.size[thickness_axis] = segment_length, thickness
			bg_style.offset[length_axis], bg_style.offset[thickness_axis] = start, bottom_start
			bg_style.color[1] = 160 * alpha

			local color = blitz.colors[i]
			fill_style.size[length_axis], fill_style.size[thickness_axis] = fill_length, thickness
			fill_style.offset[length_axis], fill_style.offset[thickness_axis] = fill_start, bottom_start
			fill_style.color[1] = (color[1] or 255) * alpha
			fill_style.color[2], fill_style.color[3], fill_style.color[4] = color[2], color[3], color[4]
		end
	end

	self:_update_notches(
		"blitz_notches",
		widget.style,
		BG_KEYS,
		widget.style,
		FILL_KEYS,
		num_segments,
		mod.get_notch_count(segment_length),
		segment_length,
		thickness,
		is_vertical,
		alpha
	)

	widget.dirty = true
end

HudElementAbilityTimerBar._update_notches = function(
	self,
	widget_name,
	bg_styles,
	bg_keys,
	fill_styles,
	fill_keys,
	num_segments,
	notch_count,
	segment_length,
	thickness,
	is_vertical,
	alpha
)
	local widget = self._widgets_by_name[widget_name]
	local per_segment = math.min(notch_count, math.floor(MAX_NOTCHES / num_segments))
	widget.content.visible = per_segment > 0
	if per_segment <= 0 then
		return
	end

	local ability_state = mod.get_ability_state()
	local notch_color = ability_state.notch_color
	local bracket_color = self._widgets_by_name.bracket.style.bracket.color
	local notch_length = math.min(thickness, math.max(2, thickness * ability_state.notch_len_pct))
	local ui_scale = RESOLUTION_LOOKUP.scale
	local max_notch_px = math.floor(segment_length * ui_scale / (per_segment + 1) / 2)
	local notch_px = math.min(ability_state.notch_width, math.max(1, max_notch_px))
	local length_axis = is_vertical and 2 or 1
	local thickness_axis = is_vertical and 1 or 2
	local root = is_vertical and 654 + (mod:get("bar_position_y") or 0) or 600 + (mod:get("bar_position_x") or 0)
	local styles = widget.style
	local count = 0

	for i = 1, num_segments do
		local bg_offset = bg_styles[bg_keys[i]].offset
		local fill_style = fill_styles[fill_keys[i]]
		local fill_start = fill_style.offset[length_axis]
		local fill_end = fill_start + fill_style.size[length_axis]

		for k = 1, per_segment do
			count = count + 1
			local style = styles[NOTCH_KEYS[count]]
			local center = bg_offset[length_axis] + segment_length * k / (per_segment + 1)
			local is_filled = center >= fill_start and center <= fill_end
			local color = is_filled and notch_color or bracket_color

			style.visible = true
			style.size[length_axis], style.size[thickness_axis] = notch_px / ui_scale, notch_length
			style.offset[length_axis] = math.round((root + center) * ui_scale - notch_px / 2) / ui_scale - root
			style.offset[thickness_axis] = bg_offset[thickness_axis]
			style.color[1] = notch_color[1] * alpha
			style.color[2], style.color[3], style.color[4] = color[2], color[3], color[4]
		end
	end

	for i = count + 1, MAX_NOTCHES do
		styles[NOTCH_KEYS[i]].visible = false
	end

	widget.dirty = true
end

HudElementAbilityTimerBar._update_rect_bracket = function(
	self,
	is_pair,
	length,
	thickness,
	is_vertical,
	alpha,
	is_stamina_style
)
	local widget = self._widgets_by_name.rect_bracket
	widget.content.visible = mod:get("show_bracket") ~= false and (is_pair or is_stamina_style)
	if not widget.content.visible then
		return
	end

	local inset, line_width, line_start = 0, BRACKET_WIDTH, thickness
	local side_start, side_length = 0, thickness * 2 + BRACKET_WIDTH
	if is_stamina_style then
		local overlap = math.min(BRACKET_OVERLAP, thickness)
		inset = BRACKET_INSET
		line_width = BRACKET_LINE
		line_start = thickness + (BRACKET_GAP - BRACKET_LINE) / 2
		side_start = thickness - overlap
		side_length = is_pair and BRACKET_GAP + overlap * 2 or line_start + line_width - side_start
	end

	local length_axis = is_vertical and 2 or 1
	local thickness_axis = is_vertical and 1 or 2
	local color = self._widgets_by_name.bracket.style.bracket.color
	for i = 1, 3 do
		local style = widget.style["bracket_" .. i]
		local is_line = i == 3
		style.size[length_axis] = is_line and length + inset * 2 or BRACKET_WIDTH
		style.size[thickness_axis] = is_line and line_width or side_length
		style.offset[length_axis] = i == 2 and length + inset - BRACKET_WIDTH or -inset
		style.offset[thickness_axis] = is_line and line_start or side_start
		style.color[1] = 255 * alpha
		style.color[2], style.color[3], style.color[4] = color[2], color[3], color[4]
	end

	widget.dirty = true
end

HudElementAbilityTimerBar._set_visible = function(self, visible)
	local widgets = self._widgets_by_name
	if not visible and widgets then
		if widgets.bar_bg then
			widgets.bar_bg.content.visible = false
		end
		if widgets.bar_fill then
			widgets.bar_fill.content.visible = false
		end
		if widgets.bar_notches then
			widgets.bar_notches.content.visible = false
		end
		if widgets.bracket then
			widgets.bracket.content.visible = false
		end
		if widgets.blitz_notches then
			widgets.blitz_notches.content.visible = false
		end
		if widgets.blitz_bar then
			widgets.blitz_bar.content.visible = false
		end
		if widgets.rect_bracket then
			widgets.rect_bracket.content.visible = false
		end
	end
end

HudElementAbilityTimerBar.draw = function(self, dt, t, ui_renderer, render_settings, input_service)
	HudElementAbilityTimerBar.super.draw(self, dt, t, ui_renderer, render_settings, input_service)
end

HudElementAbilityTimerBar.destroy = function(self, ui_renderer)
	HudElementAbilityTimerBar.super.destroy(self, ui_renderer)
end

return HudElementAbilityTimerBar
