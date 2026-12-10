---------------------------------------
-- LAZY.NVIM BOOTSTRAP
---------------------------------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable",
        lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

-- Set before lazy.setup() so <leader> in plugin `keys` specs resolves
vim.g.mapleader = ","

---------------------------------------
-- PLUGINS
---------------------------------------
require("lazy").setup({

    -- Fuzzy finder: search files, buffers, grep content
    -- https://github.com/junegunn/fzf
    -- https://github.com/junegunn/fzf.vim
    -- Usage: :Files, :Rg, :Buffers, :GFiles
    {
        "junegunn/fzf",
        build = ":call fzf#install()",
    },
    { "junegunn/fzf.vim" },

    -- Surround text with quotes, brackets, tags: cs'" (change), ds" (delete), ysiw] (add)
    -- https://github.com/tpope/vim-surround
    { "tpope/vim-surround" },
    -- Make surround commands repeatable with .
    -- https://github.com/tpope/vim-repeat
    { "tpope/vim-repeat" },

    -- Git commands in vim: :Git blame, :Git diff, :Git log
    -- https://github.com/tpope/vim-fugitive
    { "tpope/vim-fugitive" },

    -- Side-by-side git diffs and file history
    -- https://github.com/sindrets/diffview.nvim
    {
        "sindrets/diffview.nvim",
        dependencies = { "kyazdani42/nvim-web-devicons" },
        cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory", "DiffviewToggleFiles", "DiffviewFocusFiles", "DiffviewRefresh" },
        opts = {
            default_args = {
                -- Working-tree file on the right, so LSP works while reviewing
                DiffviewOpen = { "--imply-local" },
            },
        },
    },

    -- LSP configurations for various languages
    -- https://github.com/neovim/nvim-lspconfig
    { "neovim/nvim-lspconfig" },
    -- LSP server manager: installs servers into an nvim-managed dir
    -- (replaces the deprecated nvim-lsp-installer). Run :Mason to browse.
    -- https://github.com/mason-org/mason.nvim
    {
        "mason-org/mason.nvim",
        config = function()
            require("mason").setup()
        end,
    },
    -- Bridges mason with lspconfig and auto-installs the servers below on
    -- any machine. ensure_installed uses lspconfig names, which mason-lspconfig
    -- maps to mason packages (ts_ls->typescript-language-server, ty->ty, ...).
    -- https://github.com/mason-org/mason-lspconfig.nvim
    {
        "mason-org/mason-lspconfig.nvim",
        dependencies = {
            "mason-org/mason.nvim",
            "neovim/nvim-lspconfig",
        },
        config = function()
            require("mason-lspconfig").setup({
                ensure_installed = { "ts_ls", "ty", "ruff" },
                -- Servers are enabled explicitly further down (with custom
                -- root_markers), so don't let mason-lspconfig enable them too.
                automatic_enable = false,
            })
        end,
    },

    -- Autocompletion engine
    -- https://github.com/hrsh7th/nvim-cmp
    {
        "hrsh7th/nvim-cmp",
        dependencies = {
            "hrsh7th/cmp-buffer",      -- Complete from buffer words
            "hrsh7th/cmp-nvim-lsp",    -- Complete from LSP
            "hrsh7th/cmp-nvim-lua",    -- Complete Neovim Lua API
            "hrsh7th/cmp-path",        -- Complete file paths
            "hrsh7th/cmp-calc",        -- Math calculations
            "f3fora/cmp-spell",        -- Spelling suggestions
            "hrsh7th/cmp-emoji",       -- Emoji completion :emoji:
            "onsails/lspkind-nvim",    -- VSCode-like icons in completion menu
        },
    },

    -- File type icons (used by lualine, nvim-tree, etc)
    -- https://github.com/kyazdani42/nvim-web-devicons
    {
        "kyazdani42/nvim-web-devicons",
        config = function()
            require("nvim-web-devicons").setup()
            require("nvim-web-devicons").get_icons()
        end,
    },

    -- Status line at bottom of screen
    -- https://github.com/nvim-lualine/lualine.nvim
    {
        "hoob3rt/lualine.nvim",
        dependencies = { "kyazdani42/nvim-web-devicons" },
        config = function()
            require("lualine").setup({
                options = {
                    theme = "kanagawa",
                },
                sections = {
                    lualine_c = {
                        {
                            "filename",
                            file_status = true,
                            path = 1,  -- 0=filename, 1=relative, 2=absolute
                        },
                    },
                },
                tabline = {
                    lualine_a = {
                        {
                            "tabs",
                            mode = 2,  -- Number and name
                            path = 0,  -- Filename only
                            max_length = function() return vim.o.columns end,
                            symbols = { modified = " ●" },
                            use_mode_colors = true,
                            fmt = function(name)
                                local icon = require("nvim-web-devicons").get_icon(
                                    name, vim.fn.fnamemodify(name, ":e"), { default = true }
                                )
                                return icon .. " " .. name
                            end,
                        },
                    },
                },
                extensions = {
                    "fugitive",
                },
            })
            vim.o.showtabline = 2
        end,
    },

    -- File tree sidebar, toggle with <leader>e
    -- https://github.com/kyazdani42/nvim-tree.lua
    {
        "kyazdani42/nvim-tree.lua",
        dependencies = { "kyazdani42/nvim-web-devicons" },
        config = function()
            require("nvim-tree").setup({
                sync_root_with_cwd = true,  -- Re-root the tree on :cd / :tcd / :lcd
                view = {
                    -- Adaptive width: grows to fit the longest filename, clamped 30-60 cols.
                    width = {
                        min = 30,
                        max = 60,
                        padding = 1,
                    },
                },
                diagnostics = {
                    enable = true,
                    show_on_dirs = true,
                },
                update_focused_file = {
                    enable = true,       -- Auto-highlight current file in tree
                    update_root = false, -- Don't change root dir when switching files
                },
            })
        end,
    },

    -- Colorscheme: warm, painterly dark theme
    -- https://github.com/rebelot/kanagawa.nvim
    {
        "rebelot/kanagawa.nvim",
        lazy = false,
        priority = 1000,
    },

    -- Pretty diagnostics list, toggle with <leader>t
    -- https://github.com/folke/trouble.nvim
    {
        "folke/trouble.nvim",
        dependencies = { "kyazdani42/nvim-web-devicons" },
        config = function()
            require("trouble").setup()
        end,
    },

    -- Language syntax support
    { "keith/swift.vim" },       -- https://github.com/keith/swift.vim
    { "udalov/kotlin-vim" },     -- https://github.com/udalov/kotlin-vim
    { "towolf/vim-helm" },       -- https://github.com/towolf/vim-helm
    { "sebdah/vim-delve" },      -- https://github.com/sebdah/vim-delve (Go debugger)
    {
        -- Go development: :GoBuild, :GoTest, :GoRun, :GoDebugStart
        -- https://github.com/fatih/vim-go
        "fatih/vim-go",
        build = ":GoUpdateBinaries",
    },

    -- Treesitter: better syntax highlighting, code understanding
    -- https://github.com/nvim-treesitter/nvim-treesitter
    {
        "nvim-treesitter/nvim-treesitter",
        build = ":TSUpdate",
        config = function()
            local ts = require("nvim-treesitter")
            ts.setup({
                ensure_installed = "all",
            })
            vim.opt.foldmethod = "expr"
            vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
            vim.opt.foldenable = false
        end,
    },

    -- Render markdown with formatting in buffer
    -- https://github.com/MeanderingProgrammer/render-markdown.nvim
    {
        "MeanderingProgrammer/render-markdown.nvim",
        dependencies = {
            "nvim-treesitter/nvim-treesitter",
            "nvim-tree/nvim-web-devicons",
        },
        config = function()
            require("render-markdown").setup({})
        end,
    },

    -- Auto-detect indent settings (tabs vs spaces, width) from file content
    -- https://github.com/tpope/vim-sleuth
    { "tpope/vim-sleuth" },

    -- LSP progress indicator in bottom right corner
    -- https://github.com/j-hui/fidget.nvim
    {
        "j-hui/fidget.nvim",
        config = function()
            require("fidget").setup({})
        end,
    },

    -- Format on save with external formatters (prettier, ruff, gofmt, etc)
    -- https://github.com/stevearc/conform.nvim
    {
        "stevearc/conform.nvim",
        event = { "BufWritePre" },
        cmd = { "ConformInfo" },
        config = function()
            require("conform").setup({
                formatters_by_ft = {
                    python = { "ruff_format" },
                    javascript = { "prettier" },
                    typescript = { "prettier" },
                    javascriptreact = { "prettier" },
                    typescriptreact = { "prettier" },
                    json = { "prettier" },
                    html = { "prettier" },
                    css = { "prettier" },
                    yaml = { "prettier" },
                    markdown = { "prettier" },
                    go = { "gofmt" },
                    kotlin = { "ktlint" },  -- brew install ktlint
                },
                format_on_save = {
                    timeout_ms = 500,
                    lsp_fallback = true,
                },
            })
        end,
    },

    -- Claude Code IDE integration
    -- https://github.com/coder/claudecode.nvim
    {
        "coder/claudecode.nvim",
        dependencies = { "folke/snacks.nvim" },
        lazy = false,  -- Start the IDE server at launch so an external `claude` can /ide connect
        -- Claude runs in Neovim's terminal, not tmux; otherwise its clipboard escapes print as garbage
        opts = { env = { TMUX = "" } },
        keys = {
            { "<leader>cc", "<cmd>ClaudeCode<cr>", desc = "Toggle Claude" },
            { "<leader>cf", "<cmd>ClaudeCodeFocus<cr>", desc = "Focus Claude" },
            { "<leader>cr", "<cmd>ClaudeCode --resume<cr>", desc = "Resume Claude" },
            { "<leader>cC", "<cmd>ClaudeCode --continue<cr>", desc = "Continue Claude" },
            { "<leader>cm", "<cmd>ClaudeCodeSelectModel<cr>", desc = "Select Claude model" },
            { "<leader>cb", "<cmd>ClaudeCodeAdd %<cr>", desc = "Add current buffer" },
            { "<leader>cs", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "Send selection to Claude" },
            { "<leader>cs", "<cmd>ClaudeCodeTreeAdd<cr>", desc = "Add file", ft = { "NvimTree" } },
            { "<leader>ca", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Accept diff" },
            { "<leader>cd", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Deny diff" },
        },
    },

})

---------------------------------------
-- Setup LSP
---------------------------------------
vim.lsp.config("*", {
    flags = {
        debounce_text_changes = 150,
    },
})

-- uv workspaces keep ONE shared .venv at the workspace root (next to uv.lock),
-- not per-package. Putting uv.lock first anchors these servers at the workspace
-- root so ty/ruff resolve against that venv; the remaining markers keep normal
-- single-package projects working.
vim.lsp.config("ty", {
    root_markers = { "uv.lock", "ty.toml", "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt", ".git" },
})
vim.lsp.config("ruff", {
    root_markers = { "uv.lock", "ruff.toml", "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt", ".git" },
})

local nvim_lsp = require("lspconfig")

-- LSP servers to enable. Installation is handled automatically by
-- mason-lspconfig's ensure_installed (see the plugin spec above) -- keep
-- these two lists in sync.
-- ts_ls: JavaScript/TypeScript   ty: Python type checker   ruff: Python lint/format
local servers = {
    "ts_ls",
    "ty",
    "ruff",
}
vim.lsp.enable(servers)

-- Kotlin LSP (brew install JetBrains/utils/kotlin-lsp)
-- https://github.com/Kotlin/kotlin-lsp
-- Note: Experimental, JVM-only Gradle projects
vim.api.nvim_create_autocmd("FileType", {
    pattern = "kotlin",
    callback = function(args)
        local bufpath = vim.api.nvim_buf_get_name(args.buf)
        -- Skip empty buffers and special URIs (fugitive://, gitsigns://, etc.)
        if bufpath == "" or bufpath:match("^%w+://") then return end
        local root_files = { "settings.gradle", "settings.gradle.kts", "build.gradle", "build.gradle.kts" }
        local root_dir = vim.fs.dirname(vim.fs.find(root_files, {
            upward = true,
            path = vim.fs.dirname(bufpath),
        })[1])
        if root_dir then
            vim.lsp.start({
                name = "kotlin-lsp",
                cmd = { "kotlin-lsp", "--stdio" },
                root_dir = root_dir,
                init_options = {},
                settings = {},
            }, { bufnr = args.buf })
        end
    end,
})

function execute(cmd)
    local file = io.popen(cmd, "r")
    local output = file:read("*all")
    file:close()
    return output
end

local cmp = require("cmp")
cmp.setup({
    formatting = {
        snippet = {
            expand = function(args)
                vim.fn["UltiSnips#Anon"](args.body)
            end,
        },
        format = function(entry, vim_item)
            vim_item.kind = require("lspkind").presets.default[vim_item.kind] .. " " .. vim_item.kind
            vim_item.menu = ({
                buffer = "[Buffer]",
                nvim_lsp = "[LSP]",
                ultisnips = "[UltiSnips]",
                nvim_lua = "[Lua]",
                cmp_tabnine = "[TabNine]",
                look = "[Look]",
                path = "[Path]",
                spell = "[Spell]",
                calc = "[Calc]",
                emoji = "[Emoji]",
            })[entry.source.name]
            return vim_item
        end,
    },
    mapping = {
        ["<C-p>"] = cmp.mapping.select_prev_item(),
        ["<C-n>"] = cmp.mapping.select_next_item(),
        ["<C-d>"] = cmp.mapping.scroll_docs(-4),
        ["<C-f>"] = cmp.mapping.scroll_docs(4),
        ["<C-Space>"] = cmp.mapping.complete(),
        ["<C-e>"] = cmp.mapping.close(),
        ["<CR>"] = cmp.mapping.confirm({
            behavior = cmp.ConfirmBehavior.Insert,
            select = true,
        }),
    },
    sources = {
        { name = "buffer" },
        { name = "nvim_lsp" },
        { name = "nvim_lua" },
        { name = "path" },
        { name = "calc" },
        { name = "spell" },
        { name = "emoji" },
    },
})

---------------------------------------
-- Configure
---------------------------------------
vim.opt.termguicolors = true       -- Enable 24-bit RGB colors
vim.opt.mouse = "a"                -- Enable mouse in all modes
vim.opt.ruler = true               -- Show cursor position in status line
vim.opt.clipboard = "unnamedplus"  -- Use system clipboard (yank/paste)
vim.opt.inccommand = "nosplit"     -- Live preview of :substitute

vim.opt.tabstop = 4                -- Tab = 4 spaces visually
vim.opt.shiftwidth = 4             -- Indent = 4 spaces
vim.opt.expandtab = true           -- Convert tabs to spaces

vim.opt.hlsearch = true            -- Highlight search matches
vim.opt.incsearch = true           -- Show matches while typing search

-- Swap and undo files stored in config dir (not in working directory)
vim.opt.backupdir = vim.fn.stdpath("config") .. "/swpfiles"
vim.opt.directory = vim.fn.stdpath("config") .. "/swpfiles"
vim.opt.undodir = vim.fn.stdpath("config") .. "/undodir"
vim.opt.undofile = true            -- Persist undo history to file
vim.opt.undolevels = 1000          -- Max undo steps
vim.opt.undoreload = 10000         -- Max lines to save for undo on reload

-- Show invisible characters
vim.opt.list = true
vim.opt.listchars = {
    tab = "» ",       -- Tab characters
    trail = "·",      -- Trailing spaces
    nbsp = "⎵",       -- Non-breaking spaces
    precedes = "<",   -- Content extends left of screen
    extends = ">",    -- Content extends right of screen
}

-- Diff mode (also used by diffview)
vim.opt.fillchars:append({ diff = "╱" })  -- Diagonal hatching for deleted lines
vim.opt.diffopt:append({
    "algorithm:histogram",  -- Cleaner hunks than the default myers algorithm
    "indent-heuristic",     -- Align hunk boundaries with indentation
})

-- Colors
require("kanagawa").setup({
    transparent = false,
    commentStyle = { italic = true },
    functionStyle = { italic = true },
})
vim.cmd([[colorscheme kanagawa-wave]])

-- Spellcheck (]s next, [s prev, z= suggestions, zg add to dict)
vim.opt.spell = true               -- Enable spell checking
vim.opt.spelllang = "en"           -- English dictionary
vim.opt.spelloptions = "camel"     -- Treat camelCase as separate words
vim.opt.spellcapcheck = ""         -- Don't flag uncapitalized sentences

---------------------------------------
-- Mappings (leader = ,)
---------------------------------------
-- Swedish keyboard: ö and ä as [ for easier navigation
-- noremap=false allows plugin mappings like [c (git hunk) to work
vim.api.nvim_set_keymap("n", "ö", "[", { noremap = false, silent = false })
vim.api.nvim_set_keymap("n", "ä", "[", { noremap = false, silent = false })
vim.api.nvim_set_keymap("o", "ö", "[", { noremap = false, silent = false })
vim.api.nvim_set_keymap("o", "ä", "[", { noremap = false, silent = false })
vim.api.nvim_set_keymap("x", "ö", "[", { noremap = false, silent = false })
vim.api.nvim_set_keymap("x", "ä", "[", { noremap = false, silent = false })

-- Navigation improvements
vim.api.nvim_set_keymap("n", ".", ".`[", { noremap = true, silent = false })  -- Stay at insert position after repeat
vim.api.nvim_set_keymap("n", "j", "gj", { noremap = true, silent = false })   -- Move by visual line (wrapped)
vim.api.nvim_set_keymap("n", "k", "gk", { noremap = true, silent = false })   -- Move by visual line (wrapped)

-- Window navigation with Ctrl+h/j/k/l (instead of Ctrl+W h/j/k/l)
vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Window left" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Window down" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Window up" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Window right" })

-- Buffer navigation
vim.api.nvim_set_keymap("n", "<leader>a", ":bnext", { noremap = true, silent = true })      -- Next buffer
vim.api.nvim_set_keymap("n", "<leader>s", ":bprevious", { noremap = true, silent = true })  -- Prev buffer

-- jk to escape; in terminals this avoids Esc, which interrupts Claude Code
vim.keymap.set({ "i", "c" }, "jk", "<Esc>", { desc = "Escape" })
vim.keymap.set("t", "jk", [[<C-\><C-n>]], { desc = "Leave terminal mode" })

-- Clear search highlight on Enter
vim.api.nvim_set_keymap("n", "<CR>", ":nohlsearch<CR><CR>", { noremap = true, silent = true })

-- Tools
vim.api.nvim_set_keymap("n", "<leader>p", ":%!python3 -m json.tool<CR>", { noremap = true, silent = true })  -- Format JSON
vim.api.nvim_set_keymap("n", "<leader>t", ":Trouble diagnostics toggle<CR>", { noremap = true, silent = true })  -- Toggle diagnostics
vim.api.nvim_set_keymap("n", "<leader>e", ":NvimTreeToggle<CR>", { noremap = true, silent = true })          -- Toggle file tree
vim.api.nvim_set_keymap("n", "<leader>m", ":make<CR>:cw<CR>", { noremap = true, silent = true })             -- Run make

-- Fuzzy finder (fzf)
vim.api.nvim_set_keymap("n", "<leader>f", ":Files<CR>", { noremap = true, silent = true })    -- Find files
vim.api.nvim_set_keymap("n", "<leader>r", ":Rg<CR>", { noremap = true, silent = true })       -- Ripgrep search
vim.api.nvim_set_keymap("n", "<leader>b", ":Buffers<CR>", { noremap = true, silent = true })  -- List buffers
vim.api.nvim_set_keymap("n", "<leader>g", ":GFiles<CR>", { noremap = true, silent = true })   -- Git files
vim.api.nvim_set_keymap("n", "<leader>G", ":GFiles?<CR>", { noremap = true, silent = true })  -- Git changed files (git status)

-- LSP
vim.api.nvim_set_keymap("n", "gd", "<cmd>lua vim.lsp.buf.definition()<CR>", { noremap = true, silent = true })   -- Go to definition
vim.api.nvim_set_keymap("n", "ga", "<cmd>lua vim.lsp.buf.code_action()<CR>", { noremap = true, silent = true })  -- Code actions
vim.api.nvim_set_keymap("n", "gl", "<cmd>lua vim.diagnostic.open_float()<CR>", { noremap = true, silent = true }) -- Show diagnostic

-- Completion behavior
vim.opt.completeopt = "menuone,noinsert,noselect"  -- Show menu, don't auto-insert/select
vim.opt.shortmess:append("c")                       -- Don't show completion messages
vim.g.completion_matching_strategy_list = { "exact", "substring", "fuzzy" }
vim.g.completion_matching_ignore_case = false
vim.g.completion_trigger_keyword_length = 2
vim.g.enable_auto_popup = true

-- Ruby
vim.cmd([[autocmd BufNewFile,BufRead Podfile,*.podspec set filetype=ruby]])

-- Go
vim.g.go_term_enabled = true
vim.g.go_term_mode = "split"

vim.cmd([[autocmd Filetype go setlocal list listchars=tab:\ \ ,trail:·,nbsp:⎵,precedes:<,extends:>]])

vim.cmd([[autocmd Filetype go nnoremap <F1> :GoBuild<CR>]])
vim.cmd([[autocmd Filetype go nnoremap <F2> :GoTest<CR>]])
vim.cmd([[autocmd Filetype go nnoremap <F3> :GoRun<CR>]])
vim.cmd([[autocmd Filetype go nnoremap <F4> :GoDebugStart<CR>]])
vim.cmd([[autocmd Filetype go nnoremap <F9> :GoDebugBreakpoint<CR>]])
vim.cmd([[autocmd Filetype go nnoremap <F12> :GoDebugStop<CR>]])

-- Pretty diagnostics (replaces deprecated vim.lsp.with + on_publish_diagnostics)
vim.diagnostic.config({
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = "",
            [vim.diagnostic.severity.WARN] = "",
            [vim.diagnostic.severity.INFO] = "",
            [vim.diagnostic.severity.HINT] = "󰌵",
        },
    },
    underline = true,
    virtual_text = {
        spacing = 4,
        prefix = "●",
    },
})
