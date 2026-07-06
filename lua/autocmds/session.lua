-- Plain mksession-based session management, no plugin required

-- Session file path in cwd
local function session_path()
	return vim.fn.getcwd() .. "/.vim_session"
end

-- Check if session should be skipped
local function should_skip_sessions()
	return vim.g.no_session_restore == 1
end

-- Only restore when started bare (`nvim`), never over explicitly opened files
local function started_with_args()
	return vim.fn.argc(-1) > 0
end

-- Save session
local function save_session()
	-- Close buffers with opencode_output and opencode filetypes before saving session
	local bufs_to_close = {}
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if vim.api.nvim_buf_is_valid(buf) then
			local ft = vim.bo[buf].filetype
			if ft == "opencode_output" or ft == "opencode" then
				table.insert(bufs_to_close, buf)
			end
		end
	end

	for _, buf in ipairs(bufs_to_close) do
		pcall(vim.api.nvim_buf_delete, buf, { force = true })
	end

	pcall(vim.cmd, "silent! mksession! " .. vim.fn.fnameescape(session_path()))
end

if vim.uv.fs_stat(session_path()) then
	local group = vim.api.nvim_create_augroup("session", { clear = true })
	-- `nested = true` lets FileType/Syntax autocmds fire for restored buffers
	vim.api.nvim_create_autocmd("VimEnter", {
		callback = function()
			if not should_skip_sessions() and not started_with_args() then
				vim.cmd(string.format("source %s", vim.fn.fnameescape(session_path())))
			end
		end,
		group = group,
		once = true,
		desc = "Restores the session on starting vim if a .vim_session file exists in the current folder",
		nested = true,
	})
end

-- Save before exit
vim.api.nvim_create_autocmd("VimLeavePre", {
	callback = function()
		if not should_skip_sessions() then
			save_session()
		end
	end,
})
