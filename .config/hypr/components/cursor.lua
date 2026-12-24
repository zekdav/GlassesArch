hl.on("hyprland.start", function()
	hl.exec_cmd("hyprctl setcursor Colloid-hyprcursor 24")
end)

hl.config({
	cursor = {
		no_hardware_cursors = true,
		no_break_fs_vrr = false,
		enable_hyprcursor = true,
	},
})
