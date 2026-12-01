vim.g.mapleader = ' '
vim.o.timeoutlen = 500

vim.opt.title = true
vim.opt.titlestring = 'nvim %t%m'
vim.opt.number = true		--show line numbers
vim.opt.relativenumber = true 	--show relative line numbers
--vim.opt.mouse = 'a' 		--enable mouse support
vim.opt.clipboard = 'unnamedplus'	--use system clipboard
vim.opt.ignorecase = true	--case insensitive searching
vim.opt.smartcase = true	--case sensitive if uppercase used
vim.opt.hlsearch = true		--highlight search results
vim.opt.incsearch = true	--show search results as you type
vim.opt.wrap = false		--don't wrap lines
vim.opt.expandtab = true	--use spaces instead of tab
vim.opt.shiftwidth = 4		--indentation spaces
vim.opt.tabstop = 4		    --number of spaces tab equals
vim.opt.autoindent = true	--copy indent from previous line
vim.opt.termguicolors = true	--24-bit RGB
vim.opt.guifont = 'JetBrains Mono:h16'	--JetBrains Mono font
vim.opt.scrolloff = 10      --keep 8 lines above / below the cursor
vim.opt.sidescrolloff = 8   --keep 8 colunms left / right of the cursor
vim.opt.undofile = true     --pesistent undo
vim.opt.cursorline = true   --highlight current line
vim.opt.signcolumn = 'yes'  --always show sign column
vim.opt.inccommand = 'split' --

vim.keymap.set('n', 'x', '"_x', { desc = 'Delete character without yanking' })
vim.keymap.set('n', '<leader>d', '"_d', { desc = 'Delete without yanking' })
vim.keymap.set('v', '<leader>d', '"_d', { desc = 'Delete without yanking' })

vim.keymap.set('n', '<ESC>', '<cmd>nohlsearch<CR>', { desc = 'Exit highlight search' })

-- diagnostic keymaps
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })
vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, { desc = 'Show floating diagnostic window'})

-- disable arrow keys in normal mode
vim.keymap.set('n', '<left>', '<cmd>echo "Arrow key disabled"<CR>')
vim.keymap.set('n', '<right>', '<cmd>echo "Arrow key disabled"<CR>')
vim.keymap.set('n', '<up>', '<cmd>echo "Arrow key disabled"<CR>')
vim.keymap.set('n', '<down>', '<cmd>echo "Arrow key disabled"<CR>')


vim.cmd('syntax enable')
vim.cmd('colorscheme catppuccin-mocha')

-- setup Comment.nvim
require('Comment').setup()

-- setup Telescope
require('telescope').setup({
    defaults = {
        mappings = {
            i = {
                ['<C-u>'] = false,
                ['<C-d>'] = false,
            },
        },
    },
})

local builtin = require('telescope.builtin')
vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Telescope: find files' })
vim.keymap.set('n', '<leader>fg', builtin.live_grep,  { desc = 'Telescope: live grep' })
vim.keymap.set('n', '<leader>fb', builtin.buffers,    { desc = 'Telescope: buffers' })
vim.keymap.set('n', '<leader>fh', builtin.help_tags,  { desc = 'Telescope: help tags' })

-- "Show all" file search - includes hidden and gitignored files
-- Use this when you specifically need something like .env
vim.keymap.set('n', '<leader>hh', function()
  builtin.find_files({
    hidden = true,      -- show dotfiles (.env, .gitignore, etc)
    no_ignore = true,   -- also show files listed in .gitignore
  })
end, { desc = 'Find all files (hidden + ignored)' })

-- configure in-line diagnostics
vim.diagnostic.config({
    virtual_text = true,
    signs = true,
    underline = true,
    update_in_insert = false,
    severity_sort = true,
})

-- configure Ruff LSP for Python linting and formatting
local ruff_config = {
    name = 'ruff',
    cmd = { 'ruff', 'server' },
    init_options = {
        settings = {
            args = {},
        },
    },
}

-- configure basedpyright for navigation (no type checking noise)
local basedpyright_config = {
    name = 'basedpyright',
    cmd = { 'basedpyright-langserver', '--stdio' },
    settings = {
        basedpyright = {
            typeCheckingMode = 'basic',
            analysis = {
                autoSearchPaths = true,
                useLibraryCodeForTypes = true,
            },
        },
    },
    filetypes = { 'python' },
}

-- enable Ruff and basedpyright for Python files
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'python',
  callback = function(args)
    -- vim.lsp.start needs root_dir as a string; a function is silently ignored,
    -- which leaves the server with no workspace and confines rename to one file
    local root = vim.fs.root(args.buf, { 'pyproject.toml', 'setup.py', 'ruff.toml', '.git' })

    vim.lsp.start(vim.tbl_extend('force', ruff_config, { root_dir = root }), { bufnr = args.buf })
    vim.lsp.start(vim.tbl_extend('force', basedpyright_config, { root_dir = root }), { bufnr = args.buf })

    local opts = { noremap = true, silent = true, buffer = args.buf }
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)           -- jump to definition
    vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts)                 -- show docs for symbol under cursor
    vim.keymap.set('n', 'gr', vim.lsp.buf.references, opts)           -- list all usages of symbol
    vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, opts)  -- show code actions (fixes, imports)
    vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, opts)       -- rename symbol under cursor
    vim.keymap.set('n', '<leader>cf', function()                      -- not <leader>f: that races the Telescope <leader>f* prefix
        vim.lsp.buf.format({ async = true })
    end, opts)                                                        -- format current file
  end
})

-- auto-format Python files on save
vim.api.nvim_create_autocmd('BufWritePre', {
    pattern = '*.py',
    callback = function()
        vim.lsp.buf.format({ async = false })
    end,
})


