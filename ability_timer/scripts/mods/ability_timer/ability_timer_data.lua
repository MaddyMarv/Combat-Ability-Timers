local mod = get_mod("ability_timer")

if mod:get("bar_position_x") ~= nil and mod:get("number_font") == nil then
	local bar_x = mod:get("bar_position_x")
	local bar_y = mod:get("bar_position_y") or 0

	mod:set("number_font", "machine_medium")
	mod:set("bracket_style", "classic")
	mod:set("dauntless_blitz_timer_x", bar_x)
	mod:set("dauntless_blitz_timer_y", bar_y)
	mod:set("dauntless_blitz_timer_text_size", mod:get("timer_text_size") or 28)
	mod:set("dauntless_blitz_charges_x", bar_x)
	mod:set("dauntless_blitz_charges_y", bar_y)
	mod:set("dauntless_blitz_charges_text_size", mod:get("charges_text_size") or 28)
end

if mod:get("bar_notches") == 0 and mod:get("show_notches") == nil then
	mod:set("show_notches", false)
end

local function _migrate_static_color(toggle_id, static_id, ...)
	if mod:get(toggle_id) ~= false then
		return
	end

	local color = mod:get(static_id)
	if color then
		for i = 1, select("#", ...) do
			mod:set(select(i, ...), color)
		end
	end
	mod:set(toggle_id, nil)
end

_migrate_static_color("use_progress_color", "bar_color", "high_color", "mid_color", "low_color")
_migrate_static_color("cooldown_use_progress_color", "cooldown_color", "cooldown_low_color", "cooldown_high_color")
_migrate_static_color("scriers_use_progress_color", "scriers_static_color", "peril_low_color", "peril_high_color")

local widgets = {
	{
		setting_id = "display_settings",
		type = "group",
		tab = mod:localize("display_settings"),
		sub_widgets = {
			{
				setting_id = "group_display_base",
				display_name = mod:localize("group_display_base"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "display_mode",
						type = "dropdown",
						default_value = "both",
						localize = true,
						options = {
							{ text = "display_mode_both", value = "both" },
							{ text = "display_mode_progress_only", value = "progress_only" },
							{ text = "display_mode_timer_only", value = "timer_only" },
						},
					},
					{
						setting_id = "gauge_alpha",
						display_name = mod:localize("gauge_alpha"),
						type = "numeric",
						default_value = 1.0,
						range = { 0, 1 },
						decimals_number = 2,
						step_size_value = 0.05,
					},
					{
						setting_id = "number_font",
						display_name = mod:localize("number_font"),
						type = "dropdown",
						default_value = "proxima_nova_bold",
						localize = true,
						options = {
							{ text = "number_font_proxima_nova_bold", value = "proxima_nova_bold" },
							{ text = "number_font_proxima_nova_medium", value = "proxima_nova_medium" },
							{ text = "number_font_proxima_nova_light", value = "proxima_nova_light" },
							{ text = "number_font_machine_medium", value = "machine_medium" },
							{ text = "number_font_itc_novarese_medium", value = "itc_novarese_medium" },
							{ text = "number_font_itc_novarese_bold", value = "itc_novarese_bold" },
							{ text = "number_font_friz_quadrata", value = "friz_quadrata" },
							{ text = "number_font_rexlia", value = "rexlia" },
							{ text = "number_font_mono_tide_light", value = "mono_tide_light" },
							{ text = "number_font_mono_tide_regular", value = "mono_tide_regular" },
							{ text = "number_font_mono_tide_medium", value = "mono_tide_medium" },
							{ text = "number_font_mono_tide_bold", value = "mono_tide_bold" },
							{ text = "number_font_arial", value = "arial" },
						},
					},
					{
						setting_id = "always_show_bar",
						display_name = mod:localize("always_show_bar"),
						type = "checkbox",
						default_value = false,
						sub_widgets = {
							{
								setting_id = "idle_opacity",
								display_name = mod:localize("idle_opacity"),
								type = "numeric",
								default_value = 1.0,
								range = { 0, 1 },
								decimals_number = 2,
								step_size_value = 0.05,
							},
							{
								setting_id = "idle_fade_time",
								display_name = mod:localize("idle_fade_time"),
								type = "numeric",
								default_value = 0.5,
								range = { 0, 3 },
								decimals_number = 1,
								step_size_value = 0.1,
							},
						},
					},
					{
						setting_id = "hide_while_aiming",
						display_name = mod:localize("hide_while_aiming"),
						type = "checkbox",
						default_value = false,
					},
					{
						setting_id = "show_second_ability",
						display_name = mod:localize("show_second_ability"),
						type = "checkbox",
						default_value = true,
					},
				},
			},
			{
				setting_id = "group_display_timer",
				display_name = mod:localize("group_display_timer"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "timer_text_phase",
						display_name = mod:localize("timer_text_phase"),
						type = "dropdown",
						default_value = "both",
						localize = true,
						options = {
							{ text = "timer_phase_both", value = "both" },
							{ text = "timer_phase_active", value = "active" },
							{ text = "timer_phase_cooldown", value = "cooldown" },
						},
					},
					{
						setting_id = "cooldown_target_timer",
						display_name = mod:localize("cooldown_target_timer"),
						type = "dropdown",
						default_value = "next_charge",
						localize = true,
						options = {
							{ text = "cooldown_target_next_charge", value = "next_charge" },
							{ text = "cooldown_target_until_full", value = "until_full" },
						},
					},
					{
						setting_id = "show_decimals",
						display_name = mod:localize("show_decimals"),
						type = "checkbox",
						default_value = true,
					},
				},
			},
			{
				setting_id = "group_display_charges",
				display_name = mod:localize("group_display_charges"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "show_charges",
						display_name = mod:localize("show_charges"),
						type = "checkbox",
						default_value = true,
						sub_widgets = {
							{
								setting_id = "always_show_charges",
								display_name = mod:localize("always_show_charges"),
								type = "checkbox",
								default_value = true,
							},
							{
								setting_id = "hide_charges_when_full",
								display_name = mod:localize("hide_charges_when_full"),
								type = "checkbox",
								default_value = false,
							},
						},
					},
				},
			},
			{
				setting_id = "group_display_bubble",
				display_name = mod:localize("group_display_bubble"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "show_bubble_health",
						display_name = mod:localize("show_bubble_health"),
						type = "checkbox",
						default_value = true,
						sub_widgets = {
							{
								setting_id = "hide_bubble_when_undamaged",
								display_name = mod:localize("hide_bubble_when_undamaged"),
								type = "checkbox",
								default_value = false,
							},
							{
								setting_id = "bubble_health_mode",
								display_name = mod:localize("bubble_health_mode"),
								type = "dropdown",
								default_value = "both",
								localize = true,
								options = {
									{ text = "bubble_mode_both", value = "both" },
									{ text = "bubble_mode_both_chronological", value = "both_chronological" },
									{ text = "bubble_mode_lowest", value = "lowest" },
									{ text = "bubble_mode_newest", value = "newest" },
									{ text = "bubble_mode_oldest", value = "oldest" },
								},
							},
						},
					},
				},
			},
			{
				setting_id = "group_display_special",
				display_name = mod:localize("group_display_special"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "use_scriers_gaze_bar",
						display_name = mod:localize("use_scriers_gaze_bar"),
						type = "checkbox",
						default_value = true,
					},
				},
			},
		},
	},
	{
		setting_id = "gauge_settings",
		type = "group",
		tab = mod:localize("gauge_settings"),
		sub_widgets = {
			{
				setting_id = "group_gauge_dimensions",
				display_name = mod:localize("group_gauge_dimensions"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "gauge_length",
						display_name = mod:localize("gauge_length"),
						type = "numeric",
						default_value = 200,
						range = { 100, 450 },
						decimals_number = 0,
						step_size_value = 5,
					},
					{
						setting_id = "gauge_thick",
						display_name = mod:localize("gauge_thick"),
						type = "numeric",
						default_value = 8,
						range = { 5, 50 },
						decimals_number = 0,
						step_size_value = 1,
					},
					{
						setting_id = "comp_orientation",
						display_name = mod:localize("comp_orientation"),
						type = "dropdown",
						default_value = 0,
						options = {
							{ text = "orientation_horizontal", value = 0 },
							{ text = "orientation_vertical", value = 1 },
						},
					},
					{
						setting_id = "bar_direction",
						display_name = mod:localize("bar_direction"),
						type = "dropdown",
						default_value = 1,
						options = {
							{ text = "bar_dir_start", value = 1 },
							{ text = "bar_dir_end", value = 2 },
							{ text = "bar_dir_center", value = 3 },
						},
					},
					{
						setting_id = "show_bracket",
						display_name = mod:localize("show_bracket"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "bracket_style",
						display_name = mod:localize("bracket_style"),
						type = "dropdown",
						default_value = "stamina",
						localize = true,
						options = {
							{ text = "bracket_style_stamina", value = "stamina" },
							{ text = "bracket_style_classic", value = "classic" },
						},
					},
				},
			},
			{
				setting_id = "group_gauge_segments",
				display_name = mod:localize("group_gauge_segments"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "segment_bar",
						display_name = mod:localize("segment_bar"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "cooldown_target_bar",
						display_name = mod:localize("cooldown_target_bar"),
						type = "dropdown",
						default_value = "until_full",
						localize = true,
						options = {
							{ text = "cooldown_target_until_full", value = "until_full" },
							{ text = "cooldown_target_next_charge", value = "next_charge" },
						},
					},
					{
						setting_id = "independent_charge_tracking",
						display_name = mod:localize("independent_charge_tracking"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "lock_charge_slots",
						display_name = mod:localize("lock_charge_slots"),
						type = "checkbox",
						default_value = false,
					},
					{
						setting_id = "consume_order",
						display_name = mod:localize("consume_order"),
						type = "dropdown",
						default_value = "right_to_left",
						localize = true,
						options = {
							{ text = "consume_order_right_to_left", value = "right_to_left" },
							{ text = "consume_order_left_to_right", value = "left_to_right" },
						},
					},
					{
						setting_id = "segment_gap",
						display_name = mod:localize("segment_gap"),
						type = "numeric",
						default_value = 5,
						range = { 0, 15 },
						decimals_number = 0,
						step_size_value = 1,
					},
				},
			},
			{
				setting_id = "group_gauge_notches",
				display_name = mod:localize("group_gauge_notches"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "show_notches",
						display_name = mod:localize("show_notches"),
						type = "checkbox",
						default_value = true,
						sub_widgets = {
							{
								setting_id = "notch_spacing",
								display_name = mod:localize("notch_spacing"),
								type = "numeric",
								default_value = 25,
								range = { 10, 100 },
								decimals_number = 0,
								step_size_value = 5,
							},
							{
								setting_id = "notch_length",
								display_name = mod:localize("notch_length"),
								type = "numeric",
								default_value = 40,
								range = { 10, 100 },
								decimals_number = 0,
								step_size_value = 5,
							},
							{
								setting_id = "notch_width",
								display_name = mod:localize("notch_width"),
								type = "numeric",
								default_value = 2,
								range = { 1, 10 },
								decimals_number = 0,
								step_size_value = 1,
							},
						},
					},
				},
			},
			{
				setting_id = "group_gauge_cooldown",
				display_name = mod:localize("group_gauge_cooldown"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "track_cooldown",
						display_name = mod:localize("track_cooldown"),
						type = "checkbox",
						default_value = true,
						sub_widgets = {
							{
								setting_id = "cooldown_display_mode",
								type = "dropdown",
								default_value = "smooth",
								localize = true,
								options = {
									{ text = "cooldown_mode_smooth", value = "smooth" },
									{ text = "cooldown_mode_full", value = "full" },
								},
							},
						},
					},
				},
			},
		},
	},
	{
		setting_id = "color_settings",
		type = "group",
		tab = mod:localize("color_settings"),
		sub_widgets = {
			{
				setting_id = "group_text_color",
				display_name = mod:localize("group_text_color"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "use_progress_color_text",
						display_name = mod:localize("use_progress_color_text"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "text_color",
						display_name = mod:localize("text_color"),
						type = "color",
						default_value = { 255, 216, 229, 207 },
					},
				},
			},
			{
				setting_id = "group_display_colors_static",
				display_name = mod:localize("group_display_colors_static"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "high_color",
						display_name = mod:localize("high_color"),
						type = "color",
						default_value = { 255, 75, 200, 85 },
					},
					{
						setting_id = "mid_color",
						display_name = mod:localize("mid_color"),
						type = "color",
						default_value = { 255, 255, 205, 50 },
					},
					{
						setting_id = "low_color",
						display_name = mod:localize("low_color"),
						type = "color",
						default_value = { 255, 255, 50, 50 },
					},
				},
			},
			{
				setting_id = "group_colors_segments",
				display_name = mod:localize("group_colors_segments"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "ready_charge_color",
						display_name = mod:localize("ready_charge_color"),
						type = "color",
						default_value = { 255, 0, 150, 255 },
					},
					{
						setting_id = "notch_color",
						display_name = mod:localize("notch_color"),
						type = "color",
						default_value = { 255, 35, 25, 55 },
					},
				},
			},
			{
				setting_id = "group_display_cooldown_colors",
				display_name = mod:localize("group_display_cooldown_colors"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "cooldown_low_color",
						display_name = mod:localize("cooldown_low_color"),
						type = "color",
						default_value = { 255, 180, 115, 255 },
					},
					{
						setting_id = "cooldown_high_color",
						display_name = mod:localize("cooldown_high_color"),
						type = "color",
						default_value = { 255, 130, 75, 215 },
					},
				},
			},
			{
				setting_id = "group_display_scriers_colors",
				display_name = mod:localize("group_display_scriers_colors"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "peril_low_color",
						display_name = mod:localize("peril_low_color"),
						type = "color",
						default_value = { 255, 255, 130, 200 },
					},
					{
						setting_id = "peril_high_color",
						display_name = mod:localize("peril_high_color"),
						type = "color",
						default_value = { 255, 255, 20, 147 },
					},
				},
			},
		},
	},
	{
		setting_id = "position_settings",
		type = "group",
		tab = mod:localize("position_settings"),
		sub_widgets = {
			{
				setting_id = "position_settings_bar",
				display_name = mod:localize("position_settings_bar"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "bar_position_x",
						display_name = mod:localize("bar_position_x"),
						type = "numeric",
						default_value = 260,
						range = { -1920, 1920 },
						decimals_number = 0,
						step_size_value = 1,
					},
					{
						setting_id = "bar_position_y",
						display_name = mod:localize("bar_position_y"),
						type = "numeric",
						default_value = 115,
						range = { -1080, 1080 },
						decimals_number = 0,
						step_size_value = 1,
					},
				},
			},
			{
				setting_id = "position_settings_timer",
				display_name = mod:localize("position_settings_timer"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "timer_position_x",
						display_name = mod:localize("timer_position_x"),
						type = "numeric",
						default_value = 470,
						range = { -1920, 1920 },
						decimals_number = 0,
						step_size_value = 1,
					},
					{
						setting_id = "timer_position_y",
						display_name = mod:localize("timer_position_y"),
						type = "numeric",
						default_value = 136,
						range = { -1080, 1080 },
						decimals_number = 0,
						step_size_value = 1,
					},
					{
						setting_id = "timer_text_size",
						display_name = mod:localize("timer_text_size"),
						type = "numeric",
						default_value = 18,
						range = { 10, 100 },
						decimals_number = 0,
						step_size_value = 1,
					},
					{
						setting_id = "timer_text_alignment",
						display_name = mod:localize("timer_text_alignment"),
						type = "dropdown",
						default_value = "left",
						localize = true,
						options = {
							{ text = "align_left", value = "left" },
							{ text = "align_center", value = "center" },
							{ text = "align_right", value = "right" },
						},
					},
				},
			},
			{
				setting_id = "position_settings_charges",
				display_name = mod:localize("position_settings_charges"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "charges_position_x",
						display_name = mod:localize("charges_position_x"),
						type = "numeric",
						default_value = 45,
						range = { -1920, 1920 },
						decimals_number = 0,
						step_size_value = 1,
					},
					{
						setting_id = "charges_position_y",
						display_name = mod:localize("charges_position_y"),
						type = "numeric",
						default_value = 136,
						range = { -1080, 1080 },
						decimals_number = 0,
						step_size_value = 1,
					},
					{
						setting_id = "charges_text_size",
						display_name = mod:localize("charges_text_size"),
						type = "numeric",
						default_value = 18,
						range = { 10, 100 },
						decimals_number = 0,
						step_size_value = 1,
					},
					{
						setting_id = "charges_text_alignment",
						display_name = mod:localize("charges_text_alignment"),
						type = "dropdown",
						default_value = "right",
						localize = true,
						options = {
							{ text = "align_left", value = "left" },
							{ text = "align_center", value = "center" },
							{ text = "align_right", value = "right" },
						},
					},
				},
			},
			{
				setting_id = "position_settings_health",
				display_name = mod:localize("position_settings_health"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "health_position_x",
						display_name = mod:localize("health_position_x"),
						type = "numeric",
						default_value = 255,
						range = { -1920, 1920 },
						decimals_number = 0,
						step_size_value = 1,
					},
					{
						setting_id = "health_position_y",
						display_name = mod:localize("health_position_y"),
						type = "numeric",
						default_value = 104,
						range = { -1080, 1080 },
						decimals_number = 0,
						step_size_value = 1,
					},
					{
						setting_id = "health_text_size",
						display_name = mod:localize("health_text_size"),
						type = "numeric",
						default_value = 18,
						range = { 10, 100 },
						decimals_number = 0,
						step_size_value = 1,
					},
					{
						setting_id = "health_text_alignment",
						display_name = mod:localize("health_text_alignment"),
						type = "dropdown",
						default_value = "center",
						localize = true,
						options = {
							{ text = "align_left", value = "left" },
							{ text = "align_center", value = "center" },
							{ text = "align_right", value = "right" },
						},
					},
				},
			},
			{
				setting_id = "position_settings_dauntless_blitz_timer",
				display_name = mod:localize("position_settings_dauntless_blitz_timer"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "dauntless_blitz_timer_x",
						display_name = mod:localize("dauntless_blitz_timer_x"),
						type = "numeric",
						default_value = 470,
						range = { -1920, 1920 },
						decimals_number = 0,
						step_size_value = 1,
					},
					{
						setting_id = "dauntless_blitz_timer_y",
						display_name = mod:localize("dauntless_blitz_timer_y"),
						type = "numeric",
						default_value = 95,
						range = { -1080, 1080 },
						decimals_number = 0,
						step_size_value = 1,
					},
					{
						setting_id = "dauntless_blitz_timer_text_size",
						display_name = mod:localize("dauntless_blitz_timer_text_size"),
						type = "numeric",
						default_value = 18,
						range = { 10, 100 },
						decimals_number = 0,
						step_size_value = 1,
					},
					{
						setting_id = "dauntless_blitz_timer_text_alignment",
						display_name = mod:localize("dauntless_blitz_timer_text_alignment"),
						type = "dropdown",
						default_value = "left",
						localize = true,
						options = {
							{ text = "align_left", value = "left" },
							{ text = "align_center", value = "center" },
							{ text = "align_right", value = "right" },
						},
					},
				},
			},
			{
				setting_id = "position_settings_dauntless_blitz_charges",
				display_name = mod:localize("position_settings_dauntless_blitz_charges"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "dauntless_blitz_charges_x",
						display_name = mod:localize("dauntless_blitz_charges_x"),
						type = "numeric",
						default_value = 45,
						range = { -1920, 1920 },
						decimals_number = 0,
						step_size_value = 1,
					},
					{
						setting_id = "dauntless_blitz_charges_y",
						display_name = mod:localize("dauntless_blitz_charges_y"),
						type = "numeric",
						default_value = 95,
						range = { -1080, 1080 },
						decimals_number = 0,
						step_size_value = 1,
					},
					{
						setting_id = "dauntless_blitz_charges_text_size",
						display_name = mod:localize("dauntless_blitz_charges_text_size"),
						type = "numeric",
						default_value = 18,
						range = { 10, 100 },
						decimals_number = 0,
						step_size_value = 1,
					},
					{
						setting_id = "dauntless_blitz_charges_text_alignment",
						display_name = mod:localize("dauntless_blitz_charges_text_alignment"),
						type = "dropdown",
						default_value = "right",
						localize = true,
						options = {
							{ text = "align_left", value = "left" },
							{ text = "align_center", value = "center" },
							{ text = "align_right", value = "right" },
						},
					},
				},
			},
		},
	},
	{
		setting_id = "ability_filters",
		type = "group",
		tab = mod:localize("ability_filters"),
		sub_widgets = {
			{
				setting_id = "ability_filters_veteran",
				display_name = mod:localize("ability_filters_veteran"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "veteran_ability_default",
						display_name = mod:localize("veteran_ability_default"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "veteran_ability_stance",
						display_name = mod:localize("veteran_ability_stance"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "veteran_ability_stealth",
						display_name = mod:localize("veteran_ability_stealth"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "veteran_ability_shout",
						display_name = mod:localize("veteran_ability_shout"),
						type = "checkbox",
						default_value = true,
					},
				},
			},
			{
				setting_id = "ability_filters_zealot",
				display_name = mod:localize("ability_filters_zealot"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "zealot_ability_default",
						display_name = mod:localize("zealot_ability_default"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "zealot_ability_dash",
						display_name = mod:localize("zealot_ability_dash"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "zealot_ability_invisibility",
						display_name = mod:localize("zealot_ability_invisibility"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "zealot_ability_relic",
						display_name = mod:localize("zealot_ability_relic"),
						type = "checkbox",
						default_value = true,
					},
				},
			},
			{
				setting_id = "ability_filters_psyker",
				display_name = mod:localize("ability_filters_psyker"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "psyker_ability_default",
						display_name = mod:localize("psyker_ability_default"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "psyker_ability_shout",
						display_name = mod:localize("psyker_ability_shout"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "psyker_ability_overcharge",
						display_name = mod:localize("psyker_ability_overcharge"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "psyker_ability_shield",
						display_name = mod:localize("psyker_ability_shield"),
						type = "checkbox",
						default_value = true,
					},
				},
			},
			{
				setting_id = "ability_filters_ogryn",
				display_name = mod:localize("ability_filters_ogryn"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "ogryn_ability_default",
						display_name = mod:localize("ogryn_ability_default"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "ogryn_ability_charge",
						display_name = mod:localize("ogryn_ability_charge"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "ogryn_ability_ranged_stance",
						display_name = mod:localize("ogryn_ability_ranged_stance"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "ogryn_ability_taunt",
						display_name = mod:localize("ogryn_ability_taunt"),
						type = "checkbox",
						default_value = true,
					},
				},
			},
			{
				setting_id = "ability_filters_arbites",
				display_name = mod:localize("ability_filters_arbites"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "arbites_ability_drone",
						display_name = mod:localize("arbites_ability_drone"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "arbites_ability_charge",
						display_name = mod:localize("arbites_ability_charge"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "arbites_ability_stance",
						display_name = mod:localize("arbites_ability_stance"),
						type = "checkbox",
						default_value = true,
					},
				},
			},
			{
				setting_id = "ability_filters_broker",
				display_name = mod:localize("ability_filters_broker"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "broker_ability_default",
						display_name = mod:localize("broker_ability_default"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "broker_ability_focus",
						display_name = mod:localize("broker_ability_focus"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "broker_ability_punk_rage",
						display_name = mod:localize("broker_ability_punk_rage"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "broker_ability_stimm_field",
						display_name = mod:localize("broker_ability_stimm_field"),
						type = "checkbox",
						default_value = true,
					},
				},
			},
			{
				setting_id = "ability_filters_cryptic",
				display_name = mod:localize("ability_filters_cryptic"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "cryptic_ability_default",
						display_name = mod:localize("cryptic_ability_default"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "cryptic_ability_discharge",
						display_name = mod:localize("cryptic_ability_discharge"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "cryptic_ability_precision_stance",
						display_name = mod:localize("cryptic_ability_precision_stance"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "cryptic_ability_chordclaw",
						display_name = mod:localize("cryptic_ability_chordclaw"),
						type = "checkbox",
						default_value = true,
					},
				},
			},
			{
				setting_id = "ability_filters_dauntless",
				display_name = mod:localize("ability_filters_dauntless"),
				type = "group",
				sub_widgets = {
					{
						setting_id = "dauntless_ability_prayer",
						display_name = mod:localize("dauntless_ability_prayer"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "dauntless_ability_banner",
						display_name = mod:localize("dauntless_ability_banner"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "dauntless_ability_buff_drone",
						display_name = mod:localize("dauntless_ability_buff_drone"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "dauntless_ability_holy_grenade",
						display_name = mod:localize("dauntless_ability_holy_grenade"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "dauntless_ability_syringe",
						display_name = mod:localize("dauntless_ability_syringe"),
						type = "checkbox",
						default_value = true,
					},
					{
						setting_id = "dauntless_ability_whip",
						display_name = mod:localize("dauntless_ability_whip"),
						type = "checkbox",
						default_value = true,
					},
				},
			},
		},
	},
}

return {
	name = mod:localize("mod_name"),
	description = mod:localize("mod_description"),
	is_togglable = true,
	options = {
		widgets = widgets,
	},
}
