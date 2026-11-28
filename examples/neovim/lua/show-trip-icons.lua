-- 旅行の練習ファイルを、mini.icons のアイコンと一緒に表示する。
local icons = assert(_G.MiniIcons, "Enable mini.icons before trying this exercise")
local entries = {
	{ "file", "itinerary.txt" },
	{ "directory", "notes" },
	{ "file", "notes/packing-list.txt" },
	{ "file", "lua/checklist.lua" },
}
local chunks = {}
for index, entry in ipairs(entries) do
	local category, path = unpack(entry)
	local icon, highlight = icons.get(category, path)
	if index > 1 then
		table.insert(chunks, { "\n" })
	end
	table.insert(chunks, { icon, highlight })
	table.insert(chunks, { "  " .. path .. (category == "directory" and "/" or "") })
end
vim.api.nvim_echo(chunks, false, {})
