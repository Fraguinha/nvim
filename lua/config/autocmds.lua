vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI" }, {
  command = "checktime",
})

local format_group = vim.api.nvim_create_augroup("format_group", { clear = true })

vim.api.nvim_create_autocmd({ "BufEnter" }, {
  group = format_group,
  pattern = "*",
  command = "set formatoptions-=o",
})

vim.api.nvim_create_autocmd({ "BufWritePre" }, {
  group = format_group,
  pattern = "*",
  command = [[%s/\s\+$//e]],
})

vim.api.nvim_create_autocmd({ "BufWritePre" }, {
  group = format_group,
  pattern = "*",
  command = [[%s/\(\n\)\+\%$//e]],
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "snacks_picker_list",
  callback = function(event)
    vim.keymap.set("n", "<leader>as", Fraguinha.omp.add_picked, { buffer = event.buf, desc = "Add file" })
  end,
})
