vim.g.neovide_position_animation_length = 0.2
vim.g.neovide_scroll_animation_length = 0.1

vim.g.neovide_hide_mouse_when_typing = true

vim.g.neovide_cursor_trail_size = 0.1
vim.g.neovide_cursor_animation_length = 0.02
vim.g.neovide_cursor_short_animation_length = 0.02
vim.g.neovide_cursor_animate_command_line = false

vim.g.neovide_floating_corner_radius = 0.5
vim.g.neovide_floating_z_height = 10

local function paste() vim.api.nvim_paste(vim.fn.getreg("+"), true, -1) end
vim.keymap.set({ "n", "i", "v", "c", "t" }, "<S-C-v>", paste, { silent = true, desc = "Paste" })
