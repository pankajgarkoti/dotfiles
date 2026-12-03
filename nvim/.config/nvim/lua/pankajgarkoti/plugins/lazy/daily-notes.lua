return {
	"pankajgarkoti/daily-notes.nvim",
	config = function()
		require("daily-notes").setup({
			base_dir = "~/Desktop/notes", -- Your notes directory
			journal_path = "Journal", -- Subdirectory for daily notes
			template_path = "~/Desktop/notes/templates/daily.md", -- Optional template
			ignored_headers = { "Notes", "Logs" },
		})
	end,
	keys = {
		{
			"<leader>dn",
			function()
				require("daily-notes").open_daily_note()
			end,
			desc = "Open daily note",
		},
		{
			"<leader>dk",
			function()
				require("daily-notes").open_adjacent_note(-1)
			end,
			desc = "Previous daily note",
		},
		{
			"<leader>dj",
			function()
				require("daily-notes").open_adjacent_note(1)
			end,
			desc = "Next daily note",
		},
		{
			"<leader>dm",
			function()
				require("daily-notes").create_tomorrow_note()
			end,
			desc = "Create tomorrow's note",
		},
		{
			"<leader>dc",
			function()
				require("daily-notes").configure_interactive()
			end,
			desc = "Configure daily notes",
		},
		{
			"<leader>ll",
			function()
				require("daily-notes").insert_timestamp()
			end,
			desc = "Insert timestamp",
		},
		{
			"<leader>ln",
			function()
				local text = vim.fn.input("Log: ")
				if text == "" then
					return
				end
				local bin = vim.fn.exepath("daily-note")
				if bin == "" then
					bin = vim.fn.expand("~/.local/bin/daily-note")
				end
				local day = vim.fn.expand("%:t"):match("(%d%d%d%d%-%d%d%-%d%d)")
				local cmd = { bin, "--log", text }
				if day then
					vim.list_extend(cmd, { "--day", day })
				end
				local out = vim.fn.system(cmd)
				if vim.v.shell_error ~= 0 then
					vim.notify("daily-note --log failed: " .. out, vim.log.levels.ERROR)
					return
				end
				vim.cmd("edit!")
				local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
				local head, last = 0, 0
				for i, line in ipairs(lines) do
					if line:match("^#%s+Logs%s*$") then
						head = i
						last = i
					end
				end
				if head > 0 then
					for i = head + 1, #lines do
						if lines[i]:match("^#+%s") then
							break
						end
						if lines[i]:match("%S") then
							last = i
						end
					end
					vim.api.nvim_win_set_cursor(0, { last, 0 })
				end
			end,
			desc = "Append a log line to # Logs",
		},
	},
	cmd = {
		"DailyNote",
		"DailyNotePrev",
		"DailyNoteNext",
		"DailyNoteTomorrow",
		"DailyNoteConfig",
		"DailyNoteTimestamp",
	},
}
