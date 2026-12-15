local notes = vim.fs.normalize("~/notes")

-- Open a note by name, wherever it is. A new one is created when you save it
local function open(name)
	local file = vim.fs.basename(name):lower() .. ".md"
	local found = vim.fs.find(function(f, dir)
		return f:lower() == file and not dir:find("/.trash", 1, true)
	end, { path = notes, type = "file" })[1]
	vim.cmd("edit " .. vim.fn.fnameescape(found or notes .. "/" .. name .. ".md"))
end

-- Enter on a [[link]]: open it
local function follow()
	local col = vim.fn.col(".")
	for s, name, e in vim.api.nvim_get_current_line():gmatch("()%[%[([^%]|#]+).-%]%]()") do
		if col >= s and col < e then
			return open(vim.trim(name))
		end
	end
end

-- Enter on highlighted text: turn it into a [[link]], save, and open it
local function link()
	vim.cmd('normal! "zy')
	local before, name, after = vim.fn.getreg("z"):match("^(%s*)([^\n]-)(%s*)$")
	if not name or name == "" then
		return
	end
	vim.cmd('normal! gv"zc' .. before .. "[[" .. name .. "]]" .. after)
	vim.cmd("update")
	open(name)
end

vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
	pattern = notes .. "/*.md",
	callback = function(ev)
		vim.keymap.set("n", "<CR>", follow, { buffer = ev.buf })
		vim.keymap.set("x", "<CR>", link, { buffer = ev.buf })
		vim.keymap.set("n", "<BS>", "<C-o>", { buffer = ev.buf })
	end,
})
