require("config.lazy")
require("config.remap")
require("config.set")

vim.g.netrw_browse_split = 0
vim.g.netrw_banner = 0
vim.g.netrw_winsize = 25

vim.opt.cursorcolumn = false
vim.opt.colorcolumn = ""

vim.api.nvim_create_autocmd('LspAttach', {
    callback = function(e)
        local opts = { buffer = e.buf }
        vim.keymap.set("n", "gd", function() vim.lsp.buf.definition() end, opts)
        vim.keymap.set("n", "K", function() vim.lsp.buf.hover() end, opts)
    end
})

-- state flag
local transparent = false

-- function to flip transparency
local function toggle_transparency()
  if transparent then
    -- restore opaque by reapplying your colorscheme
    transparent = false
    vim.cmd("colorscheme lackluster-hack")
  else
    -- strip all backgrounds
    transparent = true
    vim.cmd([[
      hi Normal       guibg=none ctermbg=none
      hi NormalNC     guibg=none ctermbg=none
      hi EndOfBuffer  guibg=none ctermbg=none
      hi SignColumn   guibg=none ctermbg=none
      hi FoldColumn   guibg=none ctermbg=none
      hi CursorLine   guibg=none ctermbg=none
      hi CursorLineNr guibg=none ctermbg=none
      hi VertSplit    guibg=none ctermbg=none
      hi WinSeparator guibg=none ctermbg=none
      hi StatusLine   guibg=none ctermbg=none
      hi StatusLineNC guibg=none ctermbg=none
    ]])
  end
end

-- register user command
vim.api.nvim_create_user_command(
  'ToggleTransparency',
  toggle_transparency,
  {}
)

vim.keymap.set('n', '<leader>tt', ':ToggleTransparency<CR>', { desc = "Toggle background transparency" })
