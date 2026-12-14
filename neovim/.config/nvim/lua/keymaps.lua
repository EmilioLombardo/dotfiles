-- [[ NAVIGATION ]] {{{

-- Space in normal/visual mode doesn't move cursor
vim.keymap.set({ 'n', 'v' }, '<Space>', '<Nop>', { silent = true })

-- j and k move one *visual* line (for dealing with word wrap)
vim.keymap.set({ 'n', 'v' }, 'k', "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
vim.keymap.set({ 'n', 'v' }, 'j', "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })

local function do_norm_cmd_and_set_dotrepeat(normal_command)
  return function()
    for _=1,vim.v.count1 do vim.cmd("normal! "..normal_command) end
    -- vim.api.nvim_call_function("repeat#set", {"\\<Cmd>normal! 1Qj\\<CR>", vim.v.count})
    vim.cmd([[silent! call repeat#set("\<Cmd>normal! ]]
      .. normal_command ..
      [[\<CR>", v:count)]])
  end
end

-- multi-cursor stuff
vim.keymap.set({ 'n', 'x' }, '<c-q>', "Q")      -- add/remove cursor
vim.keymap.set({ 'n', 'x' }, '<c-n>', "]C")     -- next cursor
vim.keymap.set({ 'n', 'x' }, '<c-p>', "[C")     -- previous cursor
vim.keymap.set({ 'n', 'x' }, '<leader>f', "q=") -- toggle follow mode
vim.keymap.set("n", "<leader>a", require("multicursor_utils").align_cursors)
vim.keymap.set('n', '<leader>j', do_norm_cmd_and_set_dotrepeat("1Qj"))
vim.keymap.set('n', '<leader>k', do_norm_cmd_and_set_dotrepeat("1Qk"))
vim.keymap.set('n', '<leader>n', do_norm_cmd_and_set_dotrepeat("*N1Qn"))
vim.keymap.set('n', '<leader>N', do_norm_cmd_and_set_dotrepeat("#n1QN"))
-- Place multicursor and search forwards for selected text
vim.keymap.set('x', '<leader>n', function()
  -- {{{
  vim.bo.follow = false
  local mc_ns = vim.api.nvim_create_namespace("nvim.multicursor")
  local multicursors = vim.api.nvim_buf_get_extmarks(0, mc_ns, 0, -1)
  local old_reg = vim.fn.getreginfo("9")
  if multicursors then
    -- Clear all multicursors
		vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
  end
  vim.api.nvim_feedkeys(
    vim.api.nvim_replace_termcodes("\"9y/\\V<C-R>9<CR>N1Qn", true, true, true), "ni", false)
  vim.cmd([[silent! call repeat#set("\<Cmd>normal! 1Qn\<CR>", v:count)]])
  vim.fn.setreg('9', old_reg)
  -- }}}
end)
-- Place multicursor and search backwards for selected text 
vim.keymap.set('x', '<leader>N', function()
  -- {{{
  vim.bo.follow = false
  local mc_ns = vim.api.nvim_create_namespace("nvim.multicursor")
  local multicursors = vim.api.nvim_buf_get_extmarks(0, mc_ns, 0, -1)
  local old_reg = vim.fn.getreginfo("9")
  if multicursors then
    -- Clear all multicursors
		vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
  end
  vim.api.nvim_feedkeys(
    vim.api.nvim_replace_termcodes("\"9y/\\V<C-R>9<CR>n1QN", true, true, true), "ni", false)
  vim.cmd([[silent! call repeat#set("\<Cmd>normal! 1QN\<CR>", v:count)]])
  vim.fn.setreg("9", old_reg)
  -- }}}
end)

-- ctrl-u/d and n/N centre the cursor
vim.keymap.set('n', '<c-d>', '<c-d>zz')
vim.keymap.set('n', '<c-u>', '<c-u>zz')
vim.keymap.set('n', 'n', '<cmd>norm! nzvzz<cr>', { noremap = true })
vim.keymap.set('n', 'N', '<cmd>norm! Nzvzz<cr>', { noremap = true })

-- ctrl-e and ctrl-y move two rows at a time instead of one
vim.keymap.set('n', '<c-e>', "v:count == 0 ? '2<c-e>' : '<c-e>'", { expr = true, silent = true })
vim.keymap.set('n', '<c-y>', "v:count == 0 ? '2<c-y>' : '<c-y>'", { expr = true, silent = true })

-- -- Open file explorer
-- vim.keymap.set('n', '<leader>e', "<cmd>Explore<cr>", { desc = "Open file explorer (netrw)" })
-- vim.keymap.set('n', '<leader>E', "<cmd>Rexplore<cr>", { desc = "Toggle between last edited file and last netrw location" })

-- When in file explorer: use the same keymap to close file explorer
vim.api.nvim_create_autocmd("FileType", {
  pattern = "netrw",
  callback = function(event)
    vim.keymap.set('n', '<leader>e', "<cmd>Rexplore<cr>",
      { desc = "Return to last edited file", buffer = event.buf, })
  end,
})

-- Go to mark with same ergonomics as US keyboard
vim.keymap.set({"n", "o", "x"}, "æ", "'")

-- }}}

-- [[ YANK & PASTE ]] {{{
-- x cuts to black hole register
vim.keymap.set({ 'n', 'x' }, 'x', '"_x')
-- Paste over selection without overriding text in register
vim.keymap.set('x', '<leader>p', '"_xP')
-- }}}

-- [[ MODE STUFF ]] {{{
-- jj to quickly exit insert mode
vim.keymap.set('i', 'jj', '<esc>')
vim.keymap.set('i', 'Jj', '<esc>')
vim.keymap.set('i', 'JJ', '<esc>')
-- ESC in a terminal buffer exits insert mode
vim.keymap.set('t', '<Esc>', '<C-\\><C-n>')
vim.keymap.set('t', '<c-æ>', '<C-\\><C-n>')
-- }}}

-- [[ TEXT EDITING ]] {{{

-- shortcut for adding semicolon to end of line
vim.keymap.set('n', '<leader>;', 'A;<esc>')

-- <leader>o is like o, but adds an additional blank line below
vim.keymap.set('n', '<leader>o', 'o<esc>0"_Dk_o<esc>0"_cc')
-- <leader>O is like O, but adds an additional blank line above
vim.keymap.set('n', '<leader>O', 'O<esc>0"_Dj_O<esc>0"_cc')
-- Main use case: when cursor is on a blank line, <leader>o will add a blank
-- line above and below and enter insert mode.

-- ctrl-k/j adds empty line above/below current line
vim.keymap.set('n', '<c-k>', 'O<esc>0"_Dj_')
vim.keymap.set('n', '<c-j>', 'o<esc>0"_Dk_')

-- Toggle markdown checkboxes (buffer-local)
local md = require("md_utils")
local custom_md_keymaps_augroup = vim.api.nvim_create_augroup("CustomMarkdownKeymaps", {})
vim.api.nvim_create_autocmd("FileType", {
  group = custom_md_keymaps_augroup,
  pattern = { "markdown", "rmd" },
  callback = function(event)
    -- Toggle the checkbox of the todo item under the cursor
    vim.keymap.set('n', '<leader>x', md.toggle_checkbox,
      { desc = "Mark todo item as done", buffer = event.buf, })
    -- Toggle all checkboxes in visual selection
    vim.keymap.set('x', '<leader>x',
      md.toggle_selected_checkboxes,
      { desc = "Toggle the selected range of checkboxes", buffer = event.buf, })
  end,
})

-- }}}

-- [[ DIAGNOSTICS ]] {{{

-- jump to next/previous diagnostic
vim.keymap.set('n', '[d', function()
  vim.diagnostic.jump({count = -1, float = true}) end)
vim.keymap.set('n', ']d', function()
  vim.diagnostic.jump({count = 1, float = true}) end)

-- -- Show float menu with diagnostics
-- vim.keymap.set('n', '<leader>d', vim.diagnostic.open_float, { desc = "Open diagnostic float menu" })
-- -- Removed in favor of the default mapping for this: <c-w> d

-- vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist)

-- }}}

-- [[ LSP ]] {{{

-- Autocommand for setting up LSP stuff whenever an LSP starts up
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
  callback = function(event)
    local nmap = function(keys, func, desc)
      if desc then
        desc = 'LSP: ' .. desc
      end

      vim.keymap.set('n', keys, func, { buffer = event.buf, desc = desc })
    end

    nmap('gd', vim.lsp.buf.definition, '[G]oto [D]efinition')
    nmap('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

    nmap('ø', vim.lsp.buf.signature_help, 'Signature Documentation')

    -- Create a command `:Format` local to the LSP buffer
    vim.api.nvim_buf_create_user_command(event.buf, 'Format', function(_)
      vim.lsp.buf.format()
    end, { desc = 'Format current buffer with LSP' })
  end
})

-- }}}

-- [[ OTHER ]] {{{

-- Resize windows by three units at a time
vim.keymap.set('n', '<M-<>', '<c-w>3<')
vim.keymap.set('n', '<M->>', '<c-w>3>')
vim.keymap.set('n', '<M-+>', '<c-w>3+')
vim.keymap.set('n', '<M-->', '<c-w>3-')
-- To achieve same effect on a Norwegian Mac keyboard:
vim.keymap.set('n', '≤', '<c-w>3<')
vim.keymap.set('n', '≥', '<c-w>3>')
vim.keymap.set('n', '±', '<c-w>3+')
vim.keymap.set('n', '–', '<c-w>3-')

-- Refresh LuaSnip snippets
vim.keymap.set('n', '<leader>rl',
  '<Cmd>lua require("luasnip.loaders.from_lua").load({paths = "~/.config/nvim/LuaSnip/"}); '
  ..'print("(LuaSnip) Snippets reloaded!")<CR>')

local latex_scratchpad_keymap = '<leader>L'
local latex_scratchpad = require("latex_scratchpad")

-- Open LaTeX scratchpad
vim.keymap.set('n',
  latex_scratchpad_keymap,
  function() latex_scratchpad(false, latex_scratchpad_keymap) end,
  { desc = "Open LaTeX scratchpad" })

-- Edit visual selection in LaTeX scratchpad
vim.keymap.set('x',
  latex_scratchpad_keymap,
  function() latex_scratchpad(true, latex_scratchpad_keymap) end,
  { desc = "Edit visual selection in LaTeX scratchpad" })

--[[
-- Show treesitter capture group for textobject under cursor.
vim.keymap.set('n', "˛",--"<M-h>",
  function()
    local result = vim.treesitter.get_captures_at_cursor(0)
    print(vim.inspect(result))
  end,
  { silent = false }
)
]]

-- }}}


-- vim: foldmethod=marker nowrap ts=2 sts=2 sw=2 et
