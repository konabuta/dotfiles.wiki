-- 練習セッションで、表示していない未変更のファイルをまとめて閉じる。
if vim.fn.maparg("<Leader>bd", "n") ~= "" then
	return
end

vim.keymap.set("n", "<Leader>bd", function()
	for _, buffer in ipairs(vim.fn.getbufinfo({ buflisted = 1, bufloaded = 1 })) do
		if buffer.changed == 0 and #buffer.windows == 0 and vim.bo[buffer.bufnr].buftype == "" then
			vim.cmd.bdelete(buffer.bufnr)
		end
	end
end, { desc = "Close hidden buffers without unsaved changes" })
