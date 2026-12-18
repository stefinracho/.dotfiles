--------------------------------------------------------------------------------
-- Variables
--------------------------------------------------------------------------------
hl.env("HYPRCURSOR_THEME", "rose-pine-hyprcursor")

local LAUNCH_APP <const> = "uwsm app -- "
local BAR <const> = "quickshell"
local BROWSER <const> = "mullvad-browser"
local COLOR_PICKER <const> = "hyprpicker"
local DICT <const> = "goldendict"
local MAIL <const> = "electron-mail"
local MENU <const> = "hyprlauncher"
local NOTIF <const> = "dunst"
local VPN <const> = "protonvpn-app"
local TERM <const> = "ghostty"

local OPACITY_OPAQUE <const> = 1.0
local OPACITY_ACTIVE <const> = 0.95
local OPACITY_INACTIVE <const> = 0.85

local GAPS_OUT <const> = 8
local GAPS_IN <const> = 4
local GAPS_ZERO <const> = 0

local ROUNDING <const> = 8

local MAIN_MOD <const> = "SUPER"

--------------------------------------------------------------------------------
-- Helper Functions
--------------------------------------------------------------------------------
local function reload_services()
	hl.dispatch(hl.dsp.exec_cmd("systemctl --user restart hyprpaper.service"))
	hl.dispatch(hl.dsp.exec_cmd("dunstctl reload"))
	hl.dispatch(hl.dsp.exec_cmd("killall " .. BAR .. " " .. MENU .. " " .. VPN))
	hl.dispatch(hl.dsp.exec_cmd(LAUNCH_APP .. BAR .. " -d"))
	hl.dispatch(hl.dsp.exec_cmd(LAUNCH_APP .. MENU .. " -d"))
	hl.dispatch(hl.dsp.exec_cmd(LAUNCH_APP .. VPN .. " --start-minimized"))
	hl.notification.create({ text = "Reloaded services", timeout = 5000, icon = "info" })
end

local function mon_status_notif()
	hl.timer(function() -- HACK
		local monitors = hl.get_monitors({ all = true })
		for _, monitor in ipairs(monitors) do
			local status = monitor.enabled and "Enabled" or "Disabled"
			hl.notification.create({
				text = monitor.description
					.. "\nScale: "
					.. string.format("%.2f", monitor.scale)
					.. "\nStatus: "
					.. status,
				timeout = 10000,
				icon = "info",
			})
		end
	end, { timeout = 1000, type = "oneshot" })
end

--------------------------------------------------------------------------------
-- Monitors
--------------------------------------------------------------------------------
---@alias Mon { output: string, mode: string, scales: number[] }
---@alias Mons { [string]: Mon }

---@type Mons
local mons = {
	mon1 = {
		output = "desc:AOC AG241QG4 0x000003A3",
		mode = "highres@highrr",
		scales = { 0.5, 0.800000011920929, 1.0, 1.25, 1.6000000238418579, 2.0, 2.5, 3.2000000476837158, 4.0 },
	},
	mon2 = {
		output = "desc:LG Electronics LG TV SSCR2 0x01010101",
		mode = "3840x2160@60",
		scales = { 1.0, 1.25, 1.5, 2.0, 2.5, 3.0, 3.3333332538604736, 4.0, 5.0 },
	},
	mon3 = {
		output = "desc:BOE NE135A1M-NY1",
		mode = "highres@highrr",
		scales = { 0.5, 0.75, 1.0, 1.25, 1.5, 2.0, 3.0 },
	},
}
hl.monitor({
	output = mons.mon1.output,
	mode = mons.mon1.mode,
	scale = mons.mon1.scales[3],
})
hl.monitor({
	output = mons.mon2.output,
	mode = mons.mon2.mode,
	position = "0x0",
	scale = mons.mon2.scales[6],
	bitdepth = 10,
})
hl.monitor({
	output = mons.mon3.output,
	mode = mons.mon3.mode,
	scale = mons.mon3.scales[5],
	vrr = true,
})
hl.monitor({ -- Catchall
	output = "",
	mode = "highres@highrr",
})

--------------------------------------------------------------------------------
-- Autostart
--------------------------------------------------------------------------------
hl.on("hyprland.start", function()
	hl.exec_cmd(LAUNCH_APP .. NOTIF)
	hl.exec_cmd(LAUNCH_APP .. "kdeconnect-indicator")
	hl.exec_cmd(LAUNCH_APP .. MAIL)
	hl.exec_cmd(LAUNCH_APP .. MENU .. " -d")
	hl.exec_cmd(LAUNCH_APP .. VPN .. " --start-minimized")
	hl.exec_cmd(LAUNCH_APP .. BAR .. " -d")
	hl.exec_cmd(LAUNCH_APP .. "nm-applet")
	hl.exec_cmd("systemctl --user import-environment QT_QPA_PLATFORMTHEME")
end)

--------------------------------------------------------------------------------
-- Look & Feel
--------------------------------------------------------------------------------
hl.config({
	general = {
		gaps_out = {
			top = GAPS_OUT,
			right = GAPS_OUT,
			bottom = GAPS_OUT,
			left = GAPS_OUT,
		},
		gaps_in = {
			top = GAPS_IN,
			right = GAPS_IN,
			bottom = GAPS_IN,
			left = GAPS_IN,
		},
		layout = "master",
	},
	decoration = {
		rounding = ROUNDING,
		active_opacity = OPACITY_ACTIVE,
		inactive_opacity = OPACITY_INACTIVE,
	},
	input = {
		touchpad = {
			natural_scroll = true,
			scroll_factor = 0.3,
		},
	},
	misc = {
		disable_hyprland_logo = true,
		disable_splash_rendering = true,
	},
	dwindle = {
		preserve_split = true,
	},
})

--------------------------------------------------------------------------------
-- Keybindings
--------------------------------------------------------------------------------
-- General
hl.bind(MAIN_MOD .. " + SPACE", hl.dsp.exec_cmd(LAUNCH_APP .. MENU), { description = "App launcher (" .. MENU .. ")" })
hl.bind(
	MAIN_MOD .. " + ESCAPE",
	hl.dsp.exec_cmd('echo -e "Suspend\nReboot\nShutdown" | ' .. MENU .. [[ --dmenu | 
    { read -r selection; case "$selection" in
    Suspend) systemctl suspend;;
    Reboot) hyprshutdown -t 'Rebooting...' --post-cmd 'reboot';;
    Shutdown) hyprshutdown -t 'Shutting down...' --post-cmd 'shutdown -h now';; 
    esac }]]),
	{ description = "Power options" }
)
hl.bind(MAIN_MOD .. " + Q", hl.dsp.window.close(), { description = "(Q)uit application" })
hl.bind(MAIN_MOD .. " + B", hl.dsp.exec_cmd(LAUNCH_APP .. BROWSER), { description = "(B)rowser (" .. BROWSER .. ")" })
hl.bind(MAIN_MOD .. " + T", hl.dsp.exec_cmd(LAUNCH_APP .. TERM), { description = "(T)erminal (" .. TERM .. ")" })
hl.bind("PRINT", hl.dsp.exec_cmd('grim -g "$(slurp)" - | ksnip -'), { description = "Screenshot" })
hl.bind(
	MAIN_MOD .. " + C",
	hl.dsp.exec_cmd(LAUNCH_APP .. COLOR_PICKER .. " -an"),
	{ description = "(C)olor picker (" .. COLOR_PICKER .. ")" }
)
hl.bind(MAIN_MOD .. " + D", hl.dsp.exec_cmd(LAUNCH_APP .. DICT), { description = "(D)ictionary (" .. DICT .. ")" })

hl.bind(
	MAIN_MOD .. " + R",
	reload_services,
	{ description = "(R)eload " .. NOTIF .. ", " .. MENU .. ", and other services" }
)

-- Track Time
local submap_time
hl.bind(MAIN_MOD .. " + ALT + T", function()
	submap_time = hl.notification.create({ text = "Submap: Time", icon = "info", timeout = 500 })
	submap_time:pause()
	hl.dispatch(hl.dsp.submap("time"))
end, { description = "(T)rack Time: Submap toggle" })
hl.define_submap("time", function()
	hl.bind(
		"S",
		hl.dsp.exec_cmd([[
            tags_all=()
            tags_all_count=$(timew get dom.tags.count)
            for ((i = 1; i <= tags_all_count; i++)); do
                tags_all[i]=$(timew get dom.tags."$i")
            done
            chosen_tag_all=$(printf "%s\n" "${tags_all[@]}" | ]] .. MENU .. [[ --dmenu)
            if [ -z "$chosen_tag_all" ] || [ "$chosen_tag_all" = "Exited without selection" ]; then
                exit 0
            fi
            timew start "$chosen_tag_all"
            quickshell ipc call timetracker refresh
            msg="Started tracking $chosen_tag_all"
            dunstify Timewarrior "$msg" --app-name time_track -u low --stack-tag time_track_tag_start]]),
		{ description = "Track Time: (S)tart" }
	)
	hl.bind(
		"SHIFT + S",
		hl.dsp.exec_cmd([[
            tags_active=()
            tags_active_count=$(timew get dom.active.tags.count)
            for ((i = 1; i <= tags_active_count; i++)); do
                tags_active[i]=$(timew get dom.active.tags."$i")
            done
            chosen_tag_active=$(printf "%s\n" "${tags_active[@]}" | ]] .. MENU .. [[ --dmenu)
            if [ -z "$chosen_tag_active" ] || [ "$chosen_tag_active" = "Exited without selection" ]; then
                exit 0
            fi
            timew stop "$chosen_tag_active"
            quickshell ipc call timetracker refresh
            interval_duration=$(timew summary @1 | tail -2 | head -1 | awk "{print $NF}" | xargs)
            today_total=$(timew summary "$chosen_tag_active" | tail -2 | head -1 | awk "{print $NF}" | xargs)
            msg="Stopped tracking ${chosen_tag_active}\n\nInterval: ${interval_duration}\nToday: ${today_total}"
            dunstify Timewarrior "$msg" --app-name time_track -u low --stack-tag time_track_tag_stop]]),
		{ description = "Track Time: (S)top" }
	)
	hl.bind(
		"A",
		hl.dsp.exec_cmd([[
            active_duration=$(timew get dom.active.duration | sed 's/.*T//')
            [ -z "$active_duration" ] && exit 0
            active_tags=$(timew get dom.active.tags)
            msg="${active_tags} duration: ${active_duration}"
            dunstify Timewarrior "$msg" --app-name time_track -u low --stack-tag time_track_tag_duration]]),
		{ description = "Track Time: (A)ctive Duration" }
	)
	hl.bind(
		"Y",
		hl.dsp.exec_cmd([=[
            tags_all=()
            tags_all_count=$(timew get dom.tags.count)
            for ((i = 1; i <= tags_all_count; i++)); do
                tags_all[i]="$(timew get dom.tags."$i")"
            done
            msg="Today's Summary\n\n"
            for tag in "${tags_all[@]}"
            do
                tag_total=$(timew summary "$tag" | tail -2 | head -1 | awk "{print $NF}" | xargs)
                if [[ "$tag_total" == *"No filtered data"* ]]; then continue; fi
                msg+="${tag}: ${tag_total}\n"
            done
            dunstify Timewarrior "$msg" --app-name time_track -u low --stack-tag time_track_tag_summary]=]),
		{ description = "Track Time: Summar(Y)" }
	)
	hl.bind(MAIN_MOD .. " + ALT + T", function()
		hl.dispatch(hl.dsp.submap("reset"))
		submap_time:resume()
	end, { description = "(T)rack Time: Submap toggle" })
end)

-- Notifications
local submap_notif
hl.bind(MAIN_MOD .. " + ALT + N", function()
	submap_notif = hl.notification.create({ text = "Submap: Notification", icon = "info", timeout = 500 })
	submap_notif:pause()
	hl.dispatch(hl.dsp.submap("notification"))
end, { description = "(N)otification: Submap toggle" })
hl.define_submap("notification", function()
	hl.bind("Escape", hl.dsp.exec_cmd("dunstctl close"), { description = "Notification: Close topmost notification" })

	hl.bind(
		"H",
		hl.dsp.exec_cmd([[
        NOTIF=$(dunstctl history | \
            jq -r '.data[0][] | "\(.id.data)| \(.summary.data) \(.body.data | gsub("\n"; " "))"' | \
            column -t -s '|' | \
             hyprlauncher --dmenu)
        [ -z "$NOTIF" ] && exit 0
        NOTIF_ID=$(echo "$NOTIF" | awk '{print $1}')
        dunstctl history-pop "$NOTIF_ID"
    ]]),
		{ description = "Notification: (H)istory" }
	)

	hl.bind("A", hl.dsp.exec_cmd("dunstctl context"), { description = "Notification: Take (A)ction" })

	hl.bind(MAIN_MOD .. " + ALT + N", function()
		hl.dispatch(hl.dsp.submap("reset"))
		submap_notif:resume()
	end, { description = "(N)otification: Submap toggle" })
end)

-- Monitors
local submap_mon
local disabled_mon_1 = false
local disabled_mon_2 = false
hl.bind(MAIN_MOD .. " + ALT + M", function()
	submap_mon = hl.notification.create({ text = "Submap: Monitor", icon = "info", timeout = 500 })
	submap_mon:pause()
	hl.dispatch(hl.dsp.submap("monitor"))
end, { locked = true, description = "(M)onitor: Submap toggle" })
hl.define_submap("monitor", function()
	hl.bind("Tab", function()
		if not disabled_mon_1 and not disabled_mon_2 then -- both -> output_mon_1
			hl.monitor({
				output = mons.mon2.output,
				disabled = true,
			})
			disabled_mon_2 = true
		elseif disabled_mon_2 then -- output_mon_1 -> output_mon_2
			hl.monitor({
				output = mons.mon2.output,
				disabled = false,
			})
			hl.timer(function() -- HACK
				local workspaces = hl.get_workspaces()
				for _, workspace in ipairs(workspaces) do
					hl.dispatch(hl.dsp.workspace.move({ workspace = workspace.id, monitor = mons.mon2.output }))
				end
			end, { timeout = 1000, type = "oneshot" })
			hl.monitor({
				output = mons.mon1.output,
				disabled = true,
			})
			disabled_mon_2 = false
			disabled_mon_1 = true
		elseif disabled_mon_1 then -- output_mon_2 -> both
			hl.monitor({
				output = mons.mon1.output,
				disabled = false,
			})
			disabled_mon_1 = false
		end

		reload_services()
		mon_status_notif()
	end, { locked = true, description = "Cycle Monitors" })

	hl.bind("S", mon_status_notif, { description = "Monitor (S)tatus notification" })

	hl.bind(MAIN_MOD .. " + ALT + M", function()
		hl.dispatch(hl.dsp.submap("reset"))
		submap_mon:resume()
	end, { description = "(M)onitor: Submap toggle" })
end)

-- Layouts
hl.bind(MAIN_MOD .. "+ ALT + L", function()
	local layouts = { "scrolling", "dwindle", "master", "monocle" }
	local workspace = hl.get_active_workspace()
	if hl.get_active_special_workspace() then
		workspace = hl.get_active_special_workspace()
	end

	local next_layout = "dwindle"

	if not workspace then
		return
	end

	for i = 1, #layouts do
		if layouts[i] == workspace.tiled_layout then
			local next_layout_idx = (i % #layouts) + 1
			next_layout = layouts[next_layout_idx]
			break
		end
	end

	if workspace.special then
		hl.workspace_rule({ workspace = tostring(workspace.name), layout = next_layout })
	else
		hl.workspace_rule({ workspace = tostring(workspace.id), layout = next_layout })
	end
	hl.notification.create({ text = next_layout, timeout = 5000, icon = "info" })
end, { description = "Cycle (L)ayouts" })

hl.bind(MAIN_MOD .. " + CTRL + M", function()
	if hl.get_active_workspace().tiled_layout == "master" then
		hl.dispatch(hl.dsp.layout("swapwithmaster"))
	end
end, { description = "Swap window with (M)aster (Master)" })

hl.bind(MAIN_MOD .. " + CTRL + N", function()
	if hl.get_active_workspace().tiled_layout == "monocle" then
		hl.dispatch(hl.dsp.layout("cyclenext"))
	end
end, { description = "(N)ext window (Monocle)" })

hl.bind(MAIN_MOD .. " + CTRL + P", function()
	if hl.get_active_workspace().tiled_layout == "monocle" then
		hl.dispatch(hl.dsp.layout("cycleprev"))
	end
end, { description = "(P)revious window (Monocle)" })

-- Window Focus
hl.bind(MAIN_MOD .. " + H", hl.dsp.focus({ direction = "left" }), { description = "Focus left" })
hl.bind(MAIN_MOD .. " + J", hl.dsp.focus({ direction = "down" }), { description = "Focus down" })
hl.bind(MAIN_MOD .. " + K", hl.dsp.focus({ direction = "up" }), { description = "Focus up" })
hl.bind(MAIN_MOD .. " + L", hl.dsp.focus({ direction = "right" }), { description = "Focus right" })
hl.bind(MAIN_MOD .. " + N", hl.dsp.window.cycle_next({}), { description = "Focus (N)ext" })
hl.bind(MAIN_MOD .. " + P", hl.dsp.window.cycle_next({ next = false }), { description = "Focus (P)revious" })

-- Window Movement
hl.bind(
	MAIN_MOD .. " + CTRL + H",
	hl.dsp.window.move({ direction = "left", relative = true }),
	{ repeating = true, description = "Move window left" }
)
hl.bind(
	MAIN_MOD .. " + CTRL + J",
	hl.dsp.window.move({ direction = "down", relative = true }),
	{ repeating = true, description = "Move window down" }
)
hl.bind(
	MAIN_MOD .. " + CTRL + K",
	hl.dsp.window.move({ direction = "up", relative = true }),
	{ repeating = true, description = "Move window up" }
)
hl.bind(
	MAIN_MOD .. " + CTRL + L",
	hl.dsp.window.move({ direction = "right", relative = true }),
	{ repeating = true, description = "Move window right" }
)
hl.bind(MAIN_MOD .. " + mouse:272", hl.dsp.window.drag(), { mouse = true, description = "Move window (Mouse)" })

-- Workspace Focus & Window Movement
for i = 1, 10 do
	local key = i % 10
	hl.bind(
		MAIN_MOD .. " + " .. key,
		hl.dsp.focus({ workspace = i }),
		{ description = "Move focus to workspace " .. key }
	)
	hl.bind(
		MAIN_MOD .. " + SHIFT + " .. key,
		hl.dsp.window.move({ workspace = i }),
		{ description = "Move window to workspace " .. key }
	)
end

-- Window Size
hl.bind(MAIN_MOD .. " + M", hl.dsp.window.fullscreen({ mode = "maximized" }), { description = "(M)aximize window" })
hl.bind(MAIN_MOD .. " + F", hl.dsp.window.fullscreen(), { description = "(F)ullscreen window" })
hl.bind(
	MAIN_MOD .. " + ALT + F",
	hl.dsp.window.fullscreen_state({
		internal = 0,
		client = 2,
		action = "toggle",
	}),
	{ description = "(F)ullscreen client" }
)
hl.bind(
	MAIN_MOD .. " + SHIFT + H",
	hl.dsp.window.resize({ x = -50, y = 0, relative = true }),
	{ repeating = true, description = "Resize window leftward" }
)
hl.bind(
	MAIN_MOD .. " + SHIFT + J",
	hl.dsp.window.resize({ x = 0, y = 50, relative = true }),
	{ repeating = true, description = "Resize window downward" }
)
hl.bind(
	MAIN_MOD .. " + SHIFT + K",
	hl.dsp.window.resize({ x = 0, y = -50, relative = true }),
	{ repeating = true, description = "Resize window upward" }
)
hl.bind(
	MAIN_MOD .. " + SHIFT + L",
	hl.dsp.window.resize({ x = 50, y = 0, relative = true }),
	{ repeating = true, description = "Resize window rightward" }
)
hl.bind(MAIN_MOD .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Resize window (Mouse)" })

-- Window State
hl.bind(MAIN_MOD .. " + SHIFT + F", hl.dsp.window.float(), { description = "(F)loat window" })
hl.bind(MAIN_MOD .. " + SHIFT + P", function()
	hl.dispatch(hl.dsp.window.float({ action = "on" }))
	hl.dispatch(hl.dsp.window.pin())
end, { description = "(P)in window (float first)" })

-- Hyprland Configuration
local submap_hypr
hl.bind(MAIN_MOD .. " + ALT + H", function()
	submap_hypr = hl.notification.create({ text = "Submap: Hyprland Configuration", icon = "info", timeout = 500 })
	submap_hypr:pause()
	hl.dispatch(hl.dsp.submap("hypr"))
end, { description = "(H)ypr config: Submap toggle" })
hl.define_submap("hypr", function()
	local is_animated = true
	hl.bind("A", function()
		hl.config({
			animations = {
				enabled = not is_animated,
			},
		})
		is_animated = not is_animated
		hl.notification.create({ text = "Animations: " .. tostring(is_animated), icon = "info", timeout = 5000 })
	end, { description = "Hypr config: (A)nimations" })

	local is_opaque = false
	hl.bind("O", function()
		hl.config({
			decoration = {
				shadow = { enabled = is_opaque },
				blur = { enabled = is_opaque },
				active_opacity = is_opaque and OPACITY_ACTIVE or OPACITY_OPAQUE,
				inactive_opacity = is_opaque and OPACITY_INACTIVE or OPACITY_OPAQUE,
			},
		})
		is_opaque = not is_opaque
	end, { description = "Hypr config: (O)pacity, draw little power" })

	local is_gapped = true
	hl.bind("G", function()
		hl.config({
			general = {
				gaps_out = {
					top = is_gapped and GAPS_ZERO or GAPS_OUT,
					right = is_gapped and GAPS_ZERO or GAPS_OUT,
					bottom = is_gapped and GAPS_ZERO or GAPS_OUT,
					left = is_gapped and GAPS_ZERO or GAPS_OUT,
				},
				gaps_in = {
					top = is_gapped and GAPS_ZERO or GAPS_IN,
					right = is_gapped and GAPS_ZERO or GAPS_IN,
					bottom = is_gapped and GAPS_ZERO or GAPS_IN,
					left = is_gapped and GAPS_ZERO or GAPS_IN,
				},
			},
			decoration = {
				rounding = is_gapped and 0 or ROUNDING,
			},
		})
		is_gapped = not is_gapped
	end, { description = "Hypr config: (G)ap windows" })

	hl.bind("B", hl.dsp.exec_cmd("quickshell ipc call bar toggle"), { description = "Hypr config: (B)ar" })

	local border = true
	hl.bind("ALT + B", function()
		hl.config({
			general = {
				border_size = border and 0 or 1,
			},
		})
		border = not border
	end, { description = "Hypr config: (B)order" })

	hl.bind(MAIN_MOD .. " + ALT + H", function()
		hl.dispatch(hl.dsp.submap("reset"))
		submap_hypr:resume()
	end, { description = "(H)ypr config: Submap toggle" })
end)

-- Volume
local vol_cmd_template = [[
    VOL=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{print int($2*100)}');
    if wpctl get-volume @DEFAULT_AUDIO_SINK@ | grep -q '\[MUTED\]'; then
        dunstify "Volume Muted" --app-name vol_and_bright -u low --icon audio-volume-muted-symbolic --stack-tag vol_tag -h int:value:"$VOL";
    else
        dunstify "Volume" --app-name vol_and_bright -u low --icon %s --stack-tag vol_tag -h int:value:"$VOL";
    fi ]]
local vol_binds = {
	{
		action = "Raise",
		bind = "XF86AudioRaiseVolume",
		cmd = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+",
		icon = "audio-volume-high-symbolic ",
	},
	{
		action = "Lower",
		bind = "XF86AudioLowerVolume",
		cmd = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-",
		icon = "audio-volume-low-symbolic ",
	},
	{
		action = "Mute",
		bind = "XF86AudioMute",
		cmd = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle",
		icon = "audio-volume-high-symbolic",
	},
}
for _, vol_bind in ipairs(vol_binds) do
	local formatted_cmd = string.format(vol_cmd_template, vol_bind.icon)
	local final_cmd = vol_bind.cmd .. "; " .. formatted_cmd
	hl.bind(vol_bind.bind, hl.dsp.exec_cmd(final_cmd), { repeating = true, description = vol_bind.action .. " volume" })
end

-- Brightness
local brightness_cmd_template = [[ &&
    dunstify Brightness \
    --app-name vol_and_bright \
    -u low \
    --icon xfpm-brightness-lcd \
    --stack-tag brightness_tag \
    -h int:value:$(( $(brightnessctl get) * 100 / $(brightnessctl max) ))]]
local brightness_binds = {
	{
		action = "Increase",
		bind = "XF86MonBrightnessUp",
		cmd = "brightnessctl -e4 -n2 set 5%+",
	},
	{
		action = "Decrease",
		bind = "XF86MonBrightnessDown",
		cmd = "brightnessctl -e4 -n2 set 5%-",
	},
}
for _, brightness_bind in ipairs(brightness_binds) do
	local final_cmd = brightness_bind.cmd .. brightness_cmd_template
	hl.bind(
		brightness_bind.bind,
		hl.dsp.exec_cmd(final_cmd),
		{ repeating = true, description = brightness_bind.action .. " brightness" }
	)
end

-- Zoom
local MAX_ZOOM = 100
local MIN_ZOOM = 1
local ZOOM_TOGGLE_FACTOR = 1
---@param offset number
---@return nil
local function zoom(offset)
	local current = hl.get_config("cursor.zoom_factor")
	if offset ~= nil then
		current = current + offset
	elseif current ~= MIN_ZOOM then
		current = MIN_ZOOM
	else
		current = ZOOM_TOGGLE_FACTOR
	end
	current = math.max(MIN_ZOOM, math.min(MAX_ZOOM, current))
	hl.config({ cursor = { zoom_factor = current } })
end
hl.bind(MAIN_MOD .. " + Z", zoom, { description = "Zoom reset" })
hl.bind(MAIN_MOD .. " + mouse_up", function()
	zoom(0.5)
end, { description = "Zoom in (Scroll wheel)" })
hl.bind(MAIN_MOD .. " + code:21", function()
	zoom(0.5)
end, { repeating = true, description = "Zoom in (Keyboard)" })
hl.bind(MAIN_MOD .. " + mouse_down", function()
	zoom(-0.5)
end, { description = "Zoom out (Scroll wheel)" })
hl.bind(MAIN_MOD .. " + code:20", function()
	zoom(-0.5)
end, { repeating = true, description = "Zoom out (Keyboard)" })
hl.gesture({ fingers = 2, mods = MAIN_MOD, direction = "pinch", action = "cursorZoom", zoom_level = 1, mode = "live" })

-- Scale
---@param sign string
---@return nil
local function scale(sign)
	local active_mon = hl.get_active_monitor()

	if active_mon == nil then
		return
	end

	---@param mon Mon
	---@return nil
	local function set_scale(mon)
		local cur_scale = active_mon.scale
		local scale_idx

		for i, scale in ipairs(mon.scales) do
			if sign == "+" and cur_scale < scale then
				scale_idx = i
				break
			elseif sign == "-" and cur_scale > scale then
				scale_idx = i
			end
		end

		hl.monitor({
			output = mon.output,
			scale = mon.scales[scale_idx],
		})
	end

	if mons.mon1.output == "desc:" .. active_mon.description then
		set_scale(mons.mon1)
	elseif mons.mon2.output == "desc:" .. active_mon.description then
		set_scale(mons.mon2)
	elseif mons.mon3.output == "desc:" .. active_mon.description then
		set_scale(mons.mon3)
	end

	hl.timer(function() -- HACK
		local notifs = hl.notification.get()
		for _, notif in pairs(notifs) do
			notif:dismiss()
		end

		hl.notification.create({
			text = "Scale: " .. string.format("%.2f", hl.get_active_monitor().scale),
			timeout = 5000,
			icon = "info",
		})
	end, { timeout = 1000, type = "oneshot" })
end
hl.bind(MAIN_MOD .. " + CTRL + mouse_up", function()
	scale("+")
end, { description = "Scale monitor increase (Scroll wheel)" })
hl.bind(MAIN_MOD .. " + CTRL + code:21", function()
	scale("+")
end, { description = "Scale monitor increase (Keyboard)" })
hl.bind(MAIN_MOD .. " + CTRL + mouse_down", function()
	scale("-")
end, { description = "Scale monitor decrease (Scroll wheel)" })
hl.bind(MAIN_MOD .. " + CTRL + code:20", function()
	scale("-")
end, { description = "Scale monitor decrease (Keyboard)" })

-- OBS
-- TODO: rewrite using global keybinds
--       https://wiki.hypr.land/configuring/core/binds/globals/
hl.bind("CTRL + SHIFT + R", hl.dsp.exec_cmd("obs-cmd recording toggle"), { description = "OBS toggle recording" })
hl.bind(
	"CTRL + SHIFT + P",
	hl.dsp.exec_cmd("obs-cmd recording toggle-pause"),
	{ description = "OBS toggle pause recording" }
)

-- Keybind Help
hl.bind(
	MAIN_MOD .. " + SHIFT + code:61",
	hl.dsp.exec_cmd([[
        hyprctl -j binds | 
        jq -r '.[] | 
        ([
            (if (.modmask % 128 / 64 | floor) == 1 then "SUPER" else empty end),
            (if (.modmask % 16 / 8) | floor == 1 then "ALT" else empty end),
            (if (.modmask % 8 / 4 | floor) == 1 then "CTRL" else empty end),
            (if (.modmask % 2 / 1 | floor) == 1 then "SHIFT" else empty end)
        ] | join("+")) as $mods |
        "\(if $mods != "" then $mods + "+" else "" end)\(.key)| \(.description)"' |
        column -t -s '|' |
        hyprlauncher --dmenu
        ]]),
	{ description = "Keybind help" }
)

--------------------------------------------------------------------------------
-- Window Rules
--------------------------------------------------------------------------------
hl.window_rule({
	match = { class = "org.kde.kdeconnect.*" },
	float = true,
})
hl.window_rule({
	match = { class = MAIL },
	workspace = "3 silent",
})
hl.window_rule({
	match = { class = ".*" .. DICT .. ".*" },
	float = true,
})
hl.window_rule({
	match = { class = "blueman-manager" },
	float = true,
})
hl.window_rule({
	match = { class = ".*" },
	suppress_event = "maximize",
})

--------------------------------------------------------------------------------
-- Events
--------------------------------------------------------------------------------
hl.on("config.reloaded", function()
	mon_status_notif()
	hl.notification.create({ text = "Reloaded Hyprland configuration", timeout = 5000, icon = "info" })
end)
