--[[

=====================================================================
==================== READ THIS BEFORE CONTINUING ====================
=====================================================================
========                                    .-----.          ========
========         .----------------------.   | === |          ========
========         |.-""""""""""""""""""-.|   |-----|          ========
========         ||                    ||   | === |          ========
========         ||   KICKSTART.NVIM   ||   |-----|          ========
========         ||                    ||   | === |          ========
========         ||                    ||   |-----|          ========
========         ||:Tutor              ||   |:::::|          ========
========         |'-..................-'|   |____o|          ========
========         `"")----------------(""`   ___________      ========
========        /::::::::::|  |::::::::::\  \ no mouse \     ========
========       /:::========|  |==hjkl==:::\  \ required \    ========
========      '""""""""""""'  '""""""""""""'  '""""""""""'   ========
========                                                     ========
=====================================================================
=====================================================================

What is Kickstart?

  Kickstart.nvim is *not* a distribution.

  Kickstart.nvim is a starting point for your own configuration.
    The goal is that you can read every line of code, top-to-bottom, understand
    what your configuration is doing, and modify it to suit your needs.

    Once you've done that, you can start exploring, configuring and tinkering to
    make Neovim your own! That might mean leaving Kickstart just the way it is for a while
    or immediately breaking it into modular pieces. It's up to you!

    If you don't know anything about Lua, I recommend taking some time to read through
    a guide. One possible example which will only take 10-15 minutes:
      - https://learnxinyminutes.com/docs/lua/

    After understanding a bit more about Lua, you can use `:help lua-guide` as a
    reference for how Neovim integrates Lua.
    - :help lua-guide
    - (or HTML version): https://neovim.io/doc/user/lua-guide.html

Kickstart Guide:

  TODO: The very first thing you should do is to run the command `:Tutor` in Neovim.

    If you don't know what this means, type the following:
      - <escape key>
      - :
      - Tutor
      - <enter key>

    (If you already know the Neovim basics, you can skip this step.)

  Once you've completed that, you can continue working through **AND READING** the rest
  of the kickstart init.lua.

  Next, run AND READ `:help`.
    This will open up a help window with some basic information
    about reading, navigating and searching the builtin help documentation.

    This should be the first place you go to look when you're stuck or confused
    with something. It's one of my favorite Neovim features.

    MOST IMPORTANTLY, we provide a keymap "<space>sh" to [s]earch the [h]elp documentation,
    which is very useful when you're not exactly sure of what you're looking for.

  I have left several `:help X` comments throughout the init.lua
    These are hints about where to find more information about the relevant settings,
    plugins or Neovim features used in Kickstart.

   NOTE: Look for lines like this

    Throughout the file. These are for you, the reader, to help you understand what is happening.
    Feel free to delete them once you know what you're doing, but they should serve as a guide
    for when you are first encountering a few different constructs in your Neovim config.

If you experience any errors while trying to install kickstart, run `:checkhealth` for more info.

I hope you enjoy your Neovim journey,
- TJ

P.S. You can delete this when you're done too. It's your config now! :)
--]]

-- ============================================================
-- SECTION 1: OPTIONS
-- Core Neovim settings, leaders, options
-- ============================================================
do
  -- Enable faster startup by caching compiled Lua modules
  vim.loader.enable()

  -- Set <space> as the leader key
  -- See `:help mapleader`
  --  NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
  vim.g.mapleader = ' '
  vim.g.maplocalleader = ' '

  -- Set to true if you have a Nerd Font installed and selected in the terminal
  vim.g.have_nerd_font = true

  -- [[ Setting options ]]
  --  See `:help vim.o`
  -- NOTE: You can change these options as you wish!
  --  For more options, you can see `:help option-list`

  -- Make line numbers default
  vim.o.number = true
  -- You can also add relative line numbers, to help with jumping.
  --  Experiment for yourself to see if you like it!
  vim.o.relativenumber = true

  -- Enable mouse mode, can be useful for resizing splits for example!
  vim.o.mouse = 'a'

  -- Don't show the mode, since it's already in the status line
  vim.o.showmode = false

  -- Sync clipboard between OS and Neovim.
  --  Schedule the setting after `UiEnter` because it can increase startup-time.
  --  Remove this option if you want your OS clipboard to remain independent.
  --  See `:help 'clipboard'`
  -- Over SSH or headless non-macOS sessions (e.g. multiplexers stripping SSH_*),
  -- there is no local clipboard; use OSC 52 so Ghostty/Herdr writes to the real local clipboard.
  if vim.env.SSH_TTY or vim.env.SSH_CONNECTION then
    vim.g.clipboard = 'osc52'
  elseif vim.fn.has('wsl') == 1 and vim.fn.executable('clip.exe') == 1 and vim.fn.executable('powershell.exe') == 1 then
    -- Bypass WSLg wl-copy; it fails to sync reliably to Windows clipboard from Command Prompt.
    local paste_cmd = {
      'powershell.exe',
      '-NoLogo',
      '-NoProfile',
      '-NonInteractive',
      '-Command',
      '$c = Get-Clipboard -Raw; if ($c) { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8; [Console]::Out.Write($c.Replace("`r", "")) }',
    }
    vim.g.clipboard = {
      name = 'WslClipboard',
      copy = { ['+'] = { 'clip.exe' }, ['*'] = { 'clip.exe' } },
      paste = { ['+'] = paste_cmd, ['*'] = paste_cmd },
      cache_enabled = 0,
    }
  elseif vim.fn.has('mac') == 0 and not vim.env.DISPLAY and not vim.env.WAYLAND_DISPLAY then
    vim.g.clipboard = 'osc52'
  end
  vim.schedule(function() vim.o.clipboard = 'unnamedplus' end)

  -- Enable break indent
  vim.o.breakindent = true

  -- Enable undo/redo changes even after closing and reopening a file
  vim.o.undofile = true

  -- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
  vim.o.ignorecase = true
  vim.o.smartcase = true

  -- Keep signcolumn on by default
  vim.o.signcolumn = 'yes'

  -- Decrease update time
  vim.o.updatetime = 250

  -- Decrease mapped sequence wait time
  vim.o.timeoutlen = 300

  -- Configure how new splits should be opened
  vim.o.splitright = true
  vim.o.splitbelow = true

  -- Sets how neovim will display certain whitespace characters in the editor.
  --  See `:help 'list'`
  --  and `:help 'listchars'`
  --
  --  Notice listchars is set using `vim.opt` instead of `vim.o`.
  --  It is very similar to `vim.o` but offers an interface for conveniently interacting with tables.
  --   See `:help lua-options`
  --   and `:help lua-guide-options`
  vim.o.list = true
  vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

  -- Preview substitutions live, as you type!
  vim.o.inccommand = 'split'

  -- Show which line your cursor is on
  vim.o.cursorline = true

  -- Minimal number of screen lines to keep above and below the cursor.
  vim.o.scrolloff = 10

  -- if performing an operation that would fail due to unsaved changes in the buffer (like `:q`),
  -- instead raise a dialog asking if you wish to save the current file(s)
  -- See `:help 'confirm'`
  vim.o.confirm = true
end

-- ============================================================
-- SECTION 2: KEYMAPS & AUTOCMDS
-- basic keymaps, basic autocmds
-- ============================================================
do
  -- [[ Basic Keymaps ]]
  --  See `:help vim.keymap.set()`

  -- Clear highlights on search when pressing <Esc> in normal mode
  --  See `:help hlsearch`
  vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

  -- Diagnostic Config & Keymaps
  --  See `:help vim.diagnostic.Opts`
  vim.diagnostic.config {
    update_in_insert = false,
    severity_sort = true,
    float = { border = 'rounded', source = 'if_many' },
    underline = { severity = { min = vim.diagnostic.severity.WARN } },

    -- Can switch between these as you prefer
    virtual_text = true, -- Text shows up at the end of the line
    virtual_lines = false, -- Text shows up underneath the line, with virtual lines

    -- Auto open the float, so you can easily read the errors when jumping with `[d` and `]d`
    jump = {
      on_jump = function(_, bufnr)
        vim.diagnostic.open_float {
          bufnr = bufnr,
          scope = 'cursor',
          focus = false,
        }
      end,
    },
  }

  -- Fill Neovim's built-in lists from diagnostics. Unlike <leader>sd (snacks
  -- picker), these work without any plugin and render the real quickfix/loclist.
  vim.keymap.set('n', '<leader>xq', function() vim.diagnostic.setqflist() end, { desc = 'Diagnostics → quickfix list' })
  vim.keymap.set('n', '<leader>xl', function() vim.diagnostic.setloclist() end, { desc = 'Diagnostics → location list' })

  -- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
  -- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
  -- is not what someone will guess without a bit more experience.
  --
  -- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
  -- or just use <C-\><C-n> to exit terminal mode
  vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

  -- TIP: Disable arrow keys in normal mode
  -- vim.keymap.set('n', '<left>', '<cmd>echo "Use h to move!!"<CR>')
  -- vim.keymap.set('n', '<right>', '<cmd>echo "Use l to move!!"<CR>')
  -- vim.keymap.set('n', '<up>', '<cmd>echo "Use k to move!!"<CR>')
  -- vim.keymap.set('n', '<down>', '<cmd>echo "Use j to move!!"<CR>')

  -- Keybinds to make split navigation easier.
  --  Use CTRL+<hjkl> to switch between windows
  --
  --  See `:help wincmd` for a list of all window commands
  vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
  vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
  vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
  vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

  -- NOTE: Some terminals have colliding keymaps or are not able to send distinct keycodes
  -- vim.keymap.set("n", "<C-S-h>", "<C-w>H", { desc = "Move window to the left" })
  -- vim.keymap.set("n", "<C-S-l>", "<C-w>L", { desc = "Move window to the right" })
  -- vim.keymap.set("n", "<C-S-j>", "<C-w>J", { desc = "Move window to the lower" })
  -- vim.keymap.set("n", "<C-S-k>", "<C-w>K", { desc = "Move window to the upper" })

  -- [[ Basic Autocommands ]]
  --  See `:help lua-guide-autocommands`

  -- Highlight when yanking (copying) text
  --  Try it with `yap` in normal mode
  --  See `:help vim.hl.on_yank()`
  vim.api.nvim_create_autocmd('TextYankPost', {
    desc = 'Highlight when yanking (copying) text',
    group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
    callback = function() vim.hl.on_yank() end,
  })

  -- Neovim core hanya mengenali yaml untuk compose file; LSP compose butuh ft ini.
  vim.filetype.add {
    filename = {
      ['compose.yaml'] = 'yaml.docker-compose',
      ['compose.yml'] = 'yaml.docker-compose',
      ['docker-compose.yaml'] = 'yaml.docker-compose',
      ['docker-compose.yml'] = 'yaml.docker-compose',
    },
  }
end

-- ============================================================
-- SECTION 3: PLUGIN MANAGER INTRO
-- vim.pack intro, build hooks
-- ============================================================
do
  -- [[ Intro to `vim.pack` ]]
  -- `vim.pack` is a new plugin manager built into Neovim,
  --  which provides a Lua interface for installing and managing plugins.
  --
  --  See `:help vim.pack`, `:help vim.pack-examples` or the
  --  excellent blog post from the creator of vim.pack and mini.nvim:
  --  https://echasnovski.com/blog/2026-03-13-a-guide-to-vim-pack
  --
  --  To inspect plugin state and pending updates, run
  --    :lua vim.pack.update(nil, { offline = true })
  --
  --  To update plugins, run
  --    :lua vim.pack.update()
  --
  --
  --  Throughout the rest of the config there will be examples
  --  of how to install and configure plugins using `vim.pack`.
  --
  --  In this section we set up some autocommands to run build
  --  steps for certain plugins after they are installed or updated.

  local function run_build(name, cmd, cwd)
    local result = vim.system(cmd, { cwd = cwd }):wait()
    if result.code ~= 0 then
      local stderr = result.stderr or ''
      local stdout = result.stdout or ''
      local output = stderr ~= '' and stderr or stdout
      if output == '' then output = 'No output from build command.' end
      vim.notify(('Build failed for %s:\n%s'):format(name, output), vim.log.levels.ERROR)
    end
  end

  -- This autocommand runs after a plugin is installed or updated and
  --  runs the appropriate build command for that plugin if necessary.
  --
  -- See `:help vim.pack-events`
  vim.api.nvim_create_autocmd('PackChanged', {
    callback = function(ev)
      local name = ev.data.spec.name
      local kind = ev.data.kind
      if kind ~= 'install' and kind ~= 'update' then return end

      if name == 'LuaSnip' then
        if vim.fn.has 'win32' ~= 1 and vim.fn.executable 'make' == 1 then run_build(name, { 'make', 'install_jsregexp' }, ev.data.path) end
        return
      end

      if name == 'nvim-treesitter' then
        if not ev.data.active then vim.cmd.packadd 'nvim-treesitter' end
        vim.cmd 'TSUpdate'
        return
      end
    end,
  })
end

--- Because most plugins are hosted on GitHub, you can use the helper
--- function to have less repetition in the following sections.
---@param repo string
---@return string
local function gh(repo) return 'https://github.com/' .. repo end

-- ============================================================
-- ROOT DETECTION (LazyVim-style)
-- LazyVim resolves the project root as: LSP root, then a pattern match
-- (.git / lua), then cwd. Used to root the picker, explorer and lazygit.
-- ============================================================
local function root(opts)
  opts = opts or {}
  local buf = opts.buf or vim.api.nvim_get_current_buf()
  local bufpath = vim.api.nvim_buf_get_name(buf)
  bufpath = bufpath ~= '' and vim.uv.fs_realpath(bufpath) or nil

  if not opts.git_only then
    -- 1. LSP workspace root
    if bufpath then
      for _, client in ipairs(vim.lsp.get_clients { bufnr = buf }) do
        for _, folder in ipairs(client.config.workspace_folders or {}) do
          local ws = vim.uri_to_fname(folder.uri)
          if bufpath:find(ws, 1, true) == 1 then return ws end
        end
        if client.root_dir and bufpath:find(client.root_dir, 1, true) == 1 then return client.root_dir end
      end
    end
    -- 2. Pattern match upward (.git, lua)
    local pattern = vim.fs.find({ '.git', 'lua' }, { path = bufpath or vim.uv.cwd(), upward = true })[1]
    if pattern then return vim.fs.dirname(pattern) end
  else
    -- lazygit wants a real git root even when LSP has a broader root.
    local git = vim.fs.find('.git', { path = bufpath or vim.uv.cwd(), upward = true })[1]
    if git then return vim.fs.dirname(git) end
  end

  -- 3. cwd
  return vim.uv.cwd()
end

-- ============================================================
-- SECTION 4: UI / CORE UX PLUGINS
-- guess-indent, gitsigns, which-key, colorscheme, todo-comments, mini modules
-- ============================================================
do
  -- [[ Installing and Configuring Plugins ]]
  --
  -- To install a plugin simply call `vim.pack.add` with its git url.
  -- This will download the default branch of the plugin, which will usually be `main` or `master`
  -- You can also have more advanced specs, which we will talk about later.
  --
  -- For most plugins its not enough to install them, you also need to call their `.setup()` to start them.
  --
  -- For example, lets say we want to install `guess-indent.nvim` - a plugin for
  -- automatically detecting and setting the indentation.
  --
  -- We first install it from https://github.com/NMAC427/guess-indent.nvim
  -- and then call its `setup()` function to start it with default settings.
  vim.pack.add { gh 'NMAC427/guess-indent.nvim' }
  require('guess-indent').setup {}

  -- Here is a more advanced configuration example that passes options to `gitsigns.nvim`
  --
  -- See `:help gitsigns` to understand what each configuration key does.
  -- Adds git related signs to the gutter, as well as utilities for managing changes
  vim.pack.add { gh 'lewis6991/gitsigns.nvim' }
  local gitsigns = require 'gitsigns'
  -- Signs and hunk keymaps follow LazyVim: <leader>gh* for hunk actions and
  -- ]h/[h for hunk navigation. See lua/lazyvim/plugins/editor.lua upstream.
  gitsigns.setup {
    signs = {
      add = { text = '▎' },
      change = { text = '▎' },
      delete = { text = '' },
      topdelete = { text = '' },
      changedelete = { text = '▎' },
      untracked = { text = '▎' },
    },
    signs_staged = {
      add = { text = '▎' },
      change = { text = '▎' },
      delete = { text = '' },
      topdelete = { text = '' },
      changedelete = { text = '▎' },
    },
    on_attach = function(bufnr)
      local function map(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc, silent = true })
      end

      map('n', ']h', function()
        if vim.wo.diff then
          vim.cmd.normal { ']c', bang = true }
        else
          gitsigns.nav_hunk 'next'
        end
      end, 'Next Hunk')
      map('n', '[h', function()
        if vim.wo.diff then
          vim.cmd.normal { '[c', bang = true }
        else
          gitsigns.nav_hunk 'prev'
        end
      end, 'Prev Hunk')
      map('n', ']H', function() gitsigns.nav_hunk 'last' end, 'Last Hunk')
      map('n', '[H', function() gitsigns.nav_hunk 'first' end, 'First Hunk')
      map({ 'n', 'x' }, '<leader>ghs', ':Gitsigns stage_hunk<CR>', 'Stage Hunk')
      map({ 'n', 'x' }, '<leader>ghr', ':Gitsigns reset_hunk<CR>', 'Reset Hunk')
      map('n', '<leader>ghS', gitsigns.stage_buffer, 'Stage Buffer')
      map('n', '<leader>ghu', gitsigns.undo_stage_hunk, 'Undo Stage Hunk')
      map('n', '<leader>ghR', gitsigns.reset_buffer, 'Reset Buffer')
      map('n', '<leader>ghp', gitsigns.preview_hunk_inline, 'Preview Hunk Inline')
      map('n', '<leader>ghb', function() gitsigns.blame_line { full = true } end, 'Blame Line')
      map('n', '<leader>ghB', function() gitsigns.blame() end, 'Blame Buffer')
      map('n', '<leader>ghd', gitsigns.diffthis, 'Diff This')
      map('n', '<leader>ghD', function() gitsigns.diffthis '~' end, 'Diff This ~')
      map({ 'o', 'x' }, 'ih', ':<C-U>Gitsigns select_hunk<CR>', 'GitSigns Select Hunk')
    end,
  }

  -- Lazygit, mirroring LazyVim's <leader>gg / <leader>gG (root dir / cwd).
  if vim.fn.executable 'lazygit' == 1 then
    vim.keymap.set('n', '<leader>gg', function() Snacks.lazygit { cwd = root { git_only = true } } end, { desc = 'Lazygit (root dir)' })
    vim.keymap.set('n', '<leader>gG', function() Snacks.lazygit { cwd = vim.uv.cwd() } end, { desc = 'Lazygit (cwd)' })
  end

  -- Rest of LazyVim's <leader>g group (git.lua / config/keymaps.lua upstream).
  -- All of these shell out to `git`; only <leader>gi/gI/gp/gP need the `gh` CLI.
  for _, k in ipairs {
    { '<leader>gL', function() Snacks.picker.git_log() end, 'Git Log (cwd)' },
    { '<leader>gb', function() Snacks.picker.git_log_line() end, 'Git Blame Line' },
    { '<leader>gf', function() Snacks.picker.git_log_file() end, 'Git Current File History' },
    { '<leader>gl', function() Snacks.picker.git_log { cwd = root { git_only = true } } end, 'Git Log' },
    { '<leader>gB', function() Snacks.gitbrowse() end, 'Git Browse (open)', { 'n', 'x' } },
    { '<leader>gY', function() Snacks.gitbrowse { open = function(url) vim.fn.setreg('+', url) end, notify = false } end, 'Git Browse (copy)', { 'n', 'x' } },
    { '<leader>gi', function() Snacks.picker.gh_issue() end, 'GitHub Issues (open)' },
    { '<leader>gI', function() Snacks.picker.gh_issue { state = 'all' } end, 'GitHub Issues (all)' },
    { '<leader>gp', function() Snacks.picker.gh_pr() end, 'GitHub Pull Requests (open)' },
    { '<leader>gP', function() Snacks.picker.gh_pr { state = 'all' } end, 'GitHub Pull Requests (all)' },
  } do
    vim.keymap.set(k[4] or 'n', k[1], k[2], { desc = k[3] })
  end

  -- Useful plugin to show you pending keybinds.
  vim.pack.add { gh 'folke/which-key.nvim' }
  require('which-key').setup {
    -- Delay between pressing a key and opening which-key (milliseconds)
    delay = 0,
    icons = { mappings = vim.g.have_nerd_font },
    -- Document existing key chains
    spec = {
      -- Icons are explicit: the built-in which-key rules match on the desc,
      -- and labels like "[C]ode" no longer match the "code" pattern.
      { '<leader>t', group = '[T]oggle', icon = { icon = ' ', color = 'yellow' } },
      { '<leader>f', group = '[F]ind', icon = { icon = ' ', color = 'green' } },
      { '<leader>s', group = '[S]earch', icon = { icon = '󰍉 ', color = 'green' } },
      { '<leader>c', group = '[C]ode', icon = { icon = ' ', color = 'orange' } },
      { '<leader>g', group = 'Git', icon = { icon = '󰊢 ', color = 'orange' }, mode = { 'n', 'x' } },
      { '<leader>gh', group = 'Git Hunks', icon = { icon = '󰊢 ', color = 'orange' }, mode = { 'n', 'x' } },
      { '<leader>u', group = '[U]I', icon = { icon = '󰙵 ', color = 'cyan' } },
      { '<leader>v', group = 'Venv', icon = { icon = '󰌠 ', color = 'yellow' } },
      { '<leader>x', group = 'Diagnostics/Quickfix', icon = { icon = '󱖫 ', color = 'green' } },
      -- Single mappings that the built-in rules don't cover.
      { '<leader>e', icon = { icon = '󰙅 ', color = 'azure' } },
      { '<leader>E', icon = { icon = '󰙅 ', color = 'azure' } },
      { '<leader>/', icon = { icon = '󰍉 ', color = 'green' } },
      { '<leader>:', icon = { icon = '󰋚 ', color = 'azure' } },
      { 'g', group = 'Goto', mode = { 'n', 'x' } },
      { '[', group = 'Prev', mode = { 'n' } },
      { ']', group = 'Next', mode = { 'n' } },
    },
  }

  -- [[ Colorscheme ]]
  -- You can easily change to a different colorscheme.
  -- Change the name of the colorscheme plugin below, and then
  -- change the command under that to load whatever the name of that colorscheme is.
  --
  -- If you want to see what colorschemes are already installed, use `<leader>uC`.
  vim.pack.add { gh 'folke/tokyonight.nvim' }
  ---@diagnostic disable-next-line: missing-fields
  require('tokyonight').setup {
    transparent = true,
    styles = {
      comments = { italic = false }, -- Disable italics in comments
      sidebars = 'transparent',
      floats = 'transparent',
    },
  }

  -- Load the colorscheme here.
  -- Like many other themes, this one has different styles, and you could load
  -- any other, such as 'tokyonight-storm', 'tokyonight-moon', or 'tokyonight-day'.
  vim.cmd.colorscheme 'tokyonight-night'

  -- Highlight todo, notes, etc in comments
  vim.pack.add { gh 'folke/todo-comments.nvim' }
  require('todo-comments').setup { signs = false }

  -- [[ mini.nvim ]]
  --  A collection of various small independent plugins/modules
  vim.pack.add { gh 'nvim-mini/mini.nvim' }

  -- If a nerd font is available, load the icons module for pretty icons in various plugins.
  if vim.g.have_nerd_font then
    require('mini.icons').setup()
    -- Used for backwards compatibility with plugins that require `nvim-web-devicons` (e.g. snacks.picker)
    MiniIcons.mock_nvim_web_devicons()
  end

  -- Better Around/Inside textobjects
  --
  -- Examples:
  --  - va)  - [V]isually select [A]round [)]paren
  --  - yiiq - [Y]ank [I]nside [I]+1 [Q]uote
  --  - ci'  - [C]hange [I]nside [']quote
  require('mini.ai').setup {
    -- NOTE: Avoid conflicts with the built-in incremental selection mappings on Neovim>=0.12 (see `:help treesitter-incremental-selection`)
    mappings = {
      around_next = 'aa',
      inside_next = 'ii',
    },
    n_lines = 500,
  }

  -- Add/delete/replace surroundings (brackets, quotes, etc.)
  --
  -- - saiw) - [S]urround [A]dd [I]nner [W]ord [)]Paren
  -- - sd'   - [S]urround [D]elete [']quotes
  -- - sr)'  - [S]urround [R]eplace [)] [']
  require('mini.surround').setup()

  -- Move lines/selection naik-turun (dan kiri-kanan) dengan Shift+Arrow:
  --   normal mode  <S-Up>/<S-Down> pindah baris, visual mode pindah blok.
  -- Reindent otomatis saat pindah vertikal, mengikuti indent language.
  require('mini.move').setup {
    mappings = {
      up = '<S-Up>',
      down = '<S-Down>',
      left = '<S-Left>',
      right = '<S-Right>',
      line_up = '<S-Up>',
      line_down = '<S-Down>',
      line_left = '<S-Left>',
      line_right = '<S-Right>',
    },
  }

  -- Simple and easy statusline.
  --  You could remove this setup call if you don't like it,
  --  and try some other statusline plugin
  local statusline = require 'mini.statusline'
  -- Set `use_icons` to true if you have a Nerd Font
  statusline.setup { use_icons = vim.g.have_nerd_font }

  -- You can configure sections in the statusline by overriding their
  -- default behavior. For example, here we set the section for
  -- cursor location to LINE:COLUMN
  ---@diagnostic disable-next-line: duplicate-set-field
  statusline.section_location = function() return '%2l:%-2v' end

  -- ... and there is more!
  --  Check out: https://github.com/nvim-mini/mini.nvim
end

-- ============================================================
-- ============================================================
-- SECTION 5: SEARCH & NAVIGATION (snacks.picker, as in LazyVim)
-- Keymaps mirror LazyVim's editor.snacks_picker extra:
--   <leader><space> files(root)  <leader>/ grep(root)  <leader>, buffers
--   <leader>ff/fg/fr ...         <leader>sg/sd/sw ...  <leader>ss symbols
-- ============================================================
do
  -- plenary is still needed by harpoon (it used to come in via telescope).
  vim.pack.add { gh 'nvim-lua/plenary.nvim', gh 'folke/snacks.nvim' }

  -- Snacks finder berjalan di fast event context, jadi item transform tidak
  -- boleh memanggil API buffer. Cache buffer yang belum disimpan lewat
  -- autocmd (konteks normal); transform cukup membaca tabel.
  local unsaved = {}
  local function refresh_unsaved()
    unsaved = {}
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.api.nvim_buf_is_loaded(buf) and vim.api.nvim_get_option_value('modified', { buf = buf }) then
        unsaved[vim.api.nvim_buf_get_name(buf)] = true
      end
    end
  end
  refresh_unsaved()
  vim.api.nvim_create_autocmd({ 'BufModifiedSet', 'BufWritePost', 'BufDelete', 'BufUnload' }, {
    group = vim.api.nvim_create_augroup('snacks-explorer-unsaved', { clear = true }),
    callback = refresh_unsaved,
  })

  -- WSL + terminal Windows (mis. herdr-app): Windows tidak bisa baca path Linux (t=f),
  -- jadi paksa mode remote (t=d) agar snacks.image kirim byte gambar langsung.
  if vim.env.SNACKS_SSH == nil and (vim.env.WSL_DISTRO_NAME or vim.env.HC_TERMINAL_ID or vim.fn.has 'wsl' == 1) then
    vim.env.SNACKS_SSH = '1'
  end

  require('snacks').setup {
    -- Only the modules we asked for; everything else stays as it was.
    picker = {
      -- Pakai <Tab> untuk pindah fokus antar window picker (input <-> preview <-> list).
      win = {
        input = { keys = { ['<Tab>'] = { 'cycle_win', mode = { 'i', 'n' } } } },
        list = { keys = { ['<Tab>'] = 'cycle_win' } },
        preview = { keys = { ['<Tab>'] = 'cycle_win' } },
      },
      sources = {
        explorer = {
          -- Refresh cache saat picker tampil (konteks normal, API boleh).
          on_show = refresh_unsaved,
          -- Snacks explorer hanya menampilkan status git (isi disk); buffer
          -- yang belum disimpan ditandai ●.
          transform = function(item)
            if not item.dir and unsaved[item.file] then
              item.comment = (item.comment or '') .. ' ●'
            end
            return item
          end,
        },
      },
    },
    explorer = {},
    notifier = {},
    -- Enables LazyVim's ]] / [[ / <a-n> / <a-p> reference jumps.
    words = {},
    -- Inline image preview via Kitty graphics protocol (herdr forwards it).
    image = { enabled = true },
  }

  -- herdr reports xpixel/ypixel = 0 via TIOCGWINSZ, causing division by zero in snacks.image.util.
  local img_term = require 'snacks.image.terminal'
  local orig_img_size = img_term.size
  img_term.size = function()
    local s = orig_img_size()
    if s.cell_width == 0 or s.cell_height == 0 then
      local dw, dh = 9, 18
      return {
        width = s.columns * dw,
        height = s.rows * dh,
        columns = s.columns,
        rows = s.rows,
        cell_width = dw,
        cell_height = dh,
        scale = 1,
      }
    end
    return s
  end

  -- LazyVim.pick("files") semantics: root the picker at the project root.
  -- `files` (fd/rg) lists tracked AND untracked files; it only skips paths
  -- matched by .gitignore. Inside the picker: <a-h> toggles hidden,
  -- <a-i> toggles ignored. `<leader>fg` stays tracked-only on purpose.
  local function pick(source, opts)
    opts = vim.tbl_extend('force', { cwd = root() }, opts or {})
    return Snacks.picker.pick(source, opts)
  end

  -- stylua: ignore
  local keys = {
    { '<leader>,', function() Snacks.picker.buffers() end, desc = 'Buffers' },
    { '<leader>/', function() pick 'grep' end, desc = 'Grep (root dir)' },
    { '<leader>:', function() Snacks.picker.command_history() end, desc = 'Command History' },
    { '<leader><space>', function() pick 'files' end, desc = 'Find Files (root dir)' },
    { '<leader>n', function() Snacks.picker.notifications() end, desc = 'Notification History' },
    -- find
    { '<leader>fb', function() Snacks.picker.buffers() end, desc = 'Buffers' },
    { '<leader>fB', function() Snacks.picker.buffers { hidden = true, nofile = true } end, desc = 'Buffers (all)' },
    { '<leader>fc', function() pick('files', { cwd = vim.fn.stdpath 'config' }) end, desc = 'Find Config File' },
    { '<leader>ff', function() pick 'files' end, desc = 'Find Files (root dir)' },
    { '<leader>fF', function() Snacks.picker.files { cwd = vim.uv.cwd() } end, desc = 'Find Files (cwd)' },
    { '<leader>fg', function() Snacks.picker.git_files() end, desc = 'Find Files (git-files)' },
    { '<leader>fr', function() Snacks.picker.recent() end, desc = 'Recent' },
    { '<leader>fR', function() Snacks.picker.recent { filter = { cwd = true } } end, desc = 'Recent (cwd)' },
    { '<leader>fp', function() Snacks.picker.projects() end, desc = 'Projects' },
    -- git
    { '<leader>gd', function() Snacks.picker.git_diff() end, desc = 'Git Diff (hunks)' },
    { '<leader>gD', function() Snacks.picker.git_diff { base = 'origin', group = true } end, desc = 'Git Diff (origin)' },
    { '<leader>gs', function() Snacks.picker.git_status() end, desc = 'Git Status' },
    { '<leader>gS', function() Snacks.picker.git_stash() end, desc = 'Git Stash' },
    -- grep
    { '<leader>sb', function() Snacks.picker.grep_buffers() end, desc = 'Grep Open Buffers' },
    { '<leader>sg', function() pick 'grep' end, desc = 'Grep (root dir)' },
    { '<leader>sG', function() Snacks.picker.grep { cwd = vim.uv.cwd() } end, desc = 'Grep (cwd)' },
    { '<leader>sw', function() pick 'grep_word' end, desc = 'Visual selection or word (root dir)', mode = { 'n', 'x' } },
    { '<leader>sW', function() Snacks.picker.grep_word { cwd = vim.uv.cwd() } end, desc = 'Visual selection or word (cwd)', mode = { 'n', 'x' } },
    -- search
    { '<leader>s"', function() Snacks.picker.registers() end, desc = 'Registers' },
    { '<leader>s/', function() Snacks.picker.search_history() end, desc = 'Search History' },
    { '<leader>sa', function() Snacks.picker.autocmds() end, desc = 'Autocmds' },
    { '<leader>sc', function() Snacks.picker.command_history() end, desc = 'Command History' },
    { '<leader>sC', function() Snacks.picker.commands() end, desc = 'Commands' },
    { '<leader>sd', function() Snacks.picker.diagnostics() end, desc = 'Diagnostics' },
    { '<leader>sD', function() Snacks.picker.diagnostics_buffer() end, desc = 'Buffer Diagnostics' },
    { '<leader>sh', function() Snacks.picker.help() end, desc = 'Help Pages' },
    { '<leader>sH', function() Snacks.picker.highlights() end, desc = 'Highlights' },
    { '<leader>si', function() Snacks.picker.icons() end, desc = 'Icons' },
    { '<leader>sj', function() Snacks.picker.jumps() end, desc = 'Jumps' },
    { '<leader>sk', function() Snacks.picker.keymaps() end, desc = 'Keymaps' },
    { '<leader>sl', function() Snacks.picker.loclist() end, desc = 'Location List' },
    { '<leader>sM', function() Snacks.picker.man() end, desc = 'Man Pages' },
    { '<leader>sm', function() Snacks.picker.marks() end, desc = 'Marks' },
    { '<leader>sR', function() Snacks.picker.resume() end, desc = 'Resume' },
    { '<leader>sq', function() Snacks.picker.qflist() end, desc = 'Quickfix List' },
    { '<leader>su', function() Snacks.picker.undo() end, desc = 'Undotree' },
    -- ui
    { '<leader>uC', function() Snacks.picker.colorschemes() end, desc = 'Colorschemes' },
  }
  for _, k in ipairs(keys) do
    vim.keymap.set(k.mode or 'n', k[1], k[2], { desc = k.desc })
  end

  -- Snacks-based LSP pickers when an LSP attaches to a buffer.
  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('snacks-lsp-attach', { clear = true }),
    callback = function(event)
      local buf = event.buf
      local function map(lhs, rhs, desc, opts)
        vim.keymap.set('n', lhs, rhs, vim.tbl_extend('force', { buffer = buf, desc = desc }, opts or {}))
      end

      -- LazyVim's editor.snacks_picker extra: goto keys open a picker.
      -- `gr` is mapped directly (nowait), which shadows Neovim's grn/gra defaults;
      -- rename and code action live in the <leader>c group instead.
      map('gd', function() Snacks.picker.lsp_definitions() end, 'Goto Definition')
      map('gr', function() Snacks.picker.lsp_references() end, 'References', { nowait = true })
      map('gI', function() Snacks.picker.lsp_implementations() end, 'Goto Implementation')
      map('gy', function() Snacks.picker.lsp_type_definitions() end, 'Goto T[y]pe Definition')
      map('gai', function() Snacks.picker.lsp_incoming_calls() end, 'C[a]lls Incoming')
      map('gao', function() Snacks.picker.lsp_outgoing_calls() end, 'C[a]lls Outgoing')
      map('<leader>ss', function() Snacks.picker.lsp_symbols() end, 'LSP Symbols')
      map('<leader>sS', function() Snacks.picker.lsp_workspace_symbols() end, 'LSP Workspace Symbols')
    end,
  })
end

-- ============================================================
-- SECTION 5b: CMDLINE / MESSAGES (noice.nvim, as in LazyVim)
-- ============================================================
do
  -- Noice menggantikan UI cmdline, message, dan popupmenu. Preset
  -- `command_palette` yang bikin cmdline + completion muncul di tengah
  -- seperti LazyVim. Setup harus setelah snacks: noice mengambil alih
  -- `vim.notify`, lalu notifikasinya dirender nvim-notify.
  vim.pack.add {
    gh 'folke/noice.nvim',
    gh 'MunifTanjim/nui.nvim',
    gh 'rcarriga/nvim-notify',
  }
  require('noice').setup {
    presets = {
      bottom_search = true, -- `/` dan `?` tetap di baris bawah
      command_palette = true,
      long_message_to_split = true,
    },
    lsp = {
      -- Progress LSP sudah dirender fidget.nvim (setup di SECTION 7); default
      -- noice juga aktif dan membuat tiap progress tampil dua kali.
      progress = { enabled = false },
      -- LazyVim: hover dan signature help dirender noice (border + markdown).
      override = {
        ['vim.lsp.util.convert_input_to_markdown_lines'] = true,
        ['vim.lsp.util.stylize_markdown'] = true,
      },
    },
    views = {
      -- Default noice: { 'snacks', 'notify' }. snacks.notifier aktif di config
      -- ini, jadi tanpa override ini nvim-notify tidak pernah dipakai.
      notify = { backend = { 'notify' } },
    },
  }
end

-- ============================================================
-- SECTION 6: FILE EXPLORER (snacks.explorer, as in LazyVim)
-- ============================================================
do
  -- LazyVim's <leader>e / <leader>E: snacks explorer at root dir / cwd.
  vim.keymap.set('n', '<leader>e', function() Snacks.explorer { cwd = root() } end, { desc = 'Explorer (root dir)' })
  vim.keymap.set('n', '<leader>E', function() Snacks.explorer() end, { desc = 'Explorer (cwd)' })
end
-- ============================================================
-- SECTION 7: LSP
-- LSP keymaps, server configuration, Mason tools installations
-- ============================================================
do
  -- [[ LSP Configuration ]]
  -- Brief aside: **What is LSP?**
  --
  -- LSP is an initialism you've probably heard, but might not understand what it is.
  --
  -- LSP stands for Language Server Protocol. It's a protocol that helps editors
  -- and language tooling communicate in a standardized fashion.
  --
  -- In general, you have a "server" which is some tool built to understand a particular
  -- language (such as `gopls`, `lua_ls`, `rust_analyzer`, etc.). These Language Servers
  -- (sometimes called LSP servers, but that's kind of like ATM Machine) are standalone
  -- processes that communicate with some "client" - in this case, Neovim!
  --
  -- LSP provides Neovim with features like:
  --  - Go to definition
  --  - Find references
  --  - Autocompletion
  --  - Symbol Search
  --  - and more!
  --
  -- Thus, Language Servers are external tools that must be installed separately from
  -- Neovim. This is where `mason` and related plugins come into play.
  --
  -- If you're wondering about lsp vs treesitter, you can check out the wonderfully
  -- and elegantly composed help section, `:help lsp-vs-treesitter`

  -- Useful status updates for LSP.
  vim.pack.add { gh 'j-hui/fidget.nvim' }
  require('fidget').setup {}

  --  This function gets run when an LSP attaches to a particular buffer.
  --    That is to say, every time a new file is opened that is associated with
  --    an lsp (for example, opening `main.rs` is associated with `rust_analyzer`) this
  --    function will be executed to configure the current buffer
  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
    callback = function(event)
      -- NOTE: Remember that Lua is a real programming language, and as such it is possible
      -- to define small helper and utility functions so you don't have to repeat yourself.
      --
      -- In this case, we create a function that lets us more easily define mappings specific
      -- for LSP related items. It sets the mode, buffer and description for us each time.
      local map = function(keys, func, desc, mode)
        mode = mode or 'n'
        vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
      end

      -- Rename the variable under your cursor.
      --  Most Language Servers support renaming across files, etc.
      --  LazyVim puts these in the <leader>c (code) group; gr itself is References.
      map('<leader>cr', vim.lsp.buf.rename, '[C]ode [R]ename')
      map('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction', { 'n', 'x' })
      map('<leader>cR', function() Snacks.rename.rename_file() end, '[C]ode Rename [F]ile')
      map('<leader>cl', function() Snacks.picker.lsp_config() end, '[C]ode [L]sp Info')
      map('<leader>cd', vim.diagnostic.open_float, '[C]ode Line [D]iagnostics')
      map('<leader>cm', '<cmd>Mason<cr>', '[C]ode [M]ason')

      -- Hover and signature help, as in LazyVim.
      map('K', vim.lsp.buf.hover, 'Hover')
      map('gK', vim.lsp.buf.signature_help, 'Signature Help')
      -- Jangan map <c-k> di insert: mapping buffer-local ini mengalahkan
      -- select_prev milik blink, jadi menu completion tidak bisa naik dan yang
      -- muncul malah "No signature help available". Signature tetap tampil
      -- otomatis (blink signature.enabled) dan manual lewat gK.

      -- Jump between references of the word under the cursor.
      map(']]', function() Snacks.words.jump(vim.v.count1) end, 'Next Reference')
      map('[[', function() Snacks.words.jump(-vim.v.count1) end, 'Prev Reference')

      -- WARN: This is not Goto Definition, this is Goto Declaration.
      --  For example, in C this would take you to the header.
      map('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

      -- The following two autocommands are used to highlight references of the
      -- word under your cursor when your cursor rests there for a little while.
      --    See `:help CursorHold` for information about when this is executed
      --
      -- When you move your cursor, the highlights will be cleared (the second autocommand).
      local client = vim.lsp.get_client_by_id(event.data.client_id)
      if client and client:supports_method('textDocument/documentHighlight', event.buf) then
        local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
        vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
          buffer = event.buf,
          group = highlight_augroup,
          callback = vim.lsp.buf.document_highlight,
        })

        vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
          buffer = event.buf,
          group = highlight_augroup,
          callback = vim.lsp.buf.clear_references,
        })

        vim.api.nvim_create_autocmd('LspDetach', {
          group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
          callback = function(event2)
            vim.lsp.buf.clear_references()
            vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buffer = event2.buf }
          end,
        })
      end

      -- The following code creates a keymap to toggle inlay hints in your
      -- code, if the language server you are using supports them
      --
      -- This may be unwanted, since they displace some of your code
      if client and client:supports_method('textDocument/inlayHint', event.buf) then
        map('<leader>th', function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf }) end, '[T]oggle Inlay [H]ints')
      end
    end,
  })

  -- Enable the following language servers
  --  Feel free to add/remove any LSPs that you want here. They will automatically be installed.
  --  See `:help lsp-config` for information about keys and how to configure
  ---@type table<string, vim.lsp.Config>
  local servers = {
    -- clangd = {},
    gopls = {},
    dockerls = {},
    docker_compose_language_service = {},
    postgres_lsp = {
      -- Default upstream: hanya aktif kalau ada postgres-language-server.jsonc.
      -- Di sini `.sql` dianggap Postgres, jadi syntax check + format jalan di
      -- project mana pun. File mirror MySQL (mis. *_mysql.sql) dikecualikan
      -- supaya tidak muncul syntax error palsu dari dialect yang salah.
      root_dir = function(bufnr, on_dir)
        if vim.api.nvim_buf_get_name(bufnr):lower():match 'mysql' then return end
        on_dir(vim.fs.root(bufnr, { '.git', 'postgres-language-server.jsonc' }))
      end,
      workspace_required = false,
    },
    pyright = {
      -- Default pyright tidak mencari venv sendiri: editable install uv/pip
      -- hanya terlihat lewat .venv, tanpa ini import src-layout jadi
      -- "could not be resolved from source". venv-selector tetap bisa menimpa.
      before_init = function(_, config)
        local root = config.root_dir
        local python = root and (root .. '/.venv/bin/python')
        if not python or not vim.uv.fs_stat(python) then return end
        config.settings.python = vim.tbl_deep_extend('force', config.settings.python or {}, {
          pythonPath = python,
          venvPath = root,
          venv = '.venv',
        })
      end,
    },
    -- tsc = {},
    --
    -- Some languages (like rust) have entire language plugins that can be useful:
    --    https://github.com/mrcjkb/rustaceanvim
    --
    -- But for many setups, the LSP (`rust_analyzer`) will work just fine
    -- rust_analyzer = {},

    stylua = {}, -- Used to format Lua code

    -- Special Lua Config, as recommended by neovim help docs
    lua_ls = {
      --- lua_ls selalu membuat dua scope: workspace dan <fallback> (file di luar
      --- workspace). Neovim membalas `workspace/configuration` tanpa melihat
      --- `scopeUri`, jadi <fallback> ikut memuat `workspace.library` dan
      --- memunculkan progress bar "Loading workspace" kedua. Balas vim.NIL
      --- untuk request tanpa scopeUri (<fallback> memakai default).
      --- Ref: LuaLS/lua-language-server#1596
      handlers = {
        ['workspace/configuration'] = function(err, result, ctx)
          local client = vim.lsp.get_client_by_id(ctx.client_id)
          if
            client
            and client.workspace_folders
            and #client.workspace_folders > 0
            and result
            and result.items
            and result.items[1]
            and not result.items[1].scopeUri
          then
            local nil_settings = {}
            for i = 1, #result.items do
              nil_settings[i] = vim.NIL
            end
            return nil_settings
          end
          return vim.lsp.handlers['workspace/configuration'](err, result, ctx)
        end,
      },
      on_init = function(client)
        client.server_capabilities.documentFormattingProvider = false -- Disable formatting (formatting is done by stylua)

        if client.workspace_folders then
          local path = client.workspace_folders[1].name
          if path ~= vim.fn.stdpath 'config' and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc')) then return end
        end

        local current_settings = client.config.settings --[[@as lspconfig.settings.lua_ls]]
        client.config.settings.Lua = vim.tbl_deep_extend('force', current_settings.Lua, {
          runtime = {
            version = 'LuaJIT',
            path = { 'lua/?.lua', 'lua/?/init.lua' },
          },
          workspace = {
            checkThirdParty = false,
            -- NOTE: this is a lot slower and will cause issues when working on your own configuration.
            --  See https://github.com/neovim/nvim-lspconfig/issues/3189
            library = vim.api.nvim_get_runtime_file('', true),
          },
        })
      end,
      ---@type lspconfig.settings.lua_ls
      settings = {
        Lua = {
          format = { enable = false }, -- Disable formatting (formatting is done by stylua)
        },
      },
    },
  }

  vim.pack.add {
    gh 'neovim/nvim-lspconfig',
    gh 'mason-org/mason.nvim',
    gh 'mason-org/mason-lspconfig.nvim',
    gh 'WhoIsSethDaniel/mason-tool-installer.nvim',
  }

  -- Automatically install LSPs and related tools to stdpath for Neovim
  require('mason').setup {}

  -- Translates between nvim-lspconfig server names and mason.nvim package names (e.g. lua_ls <-> lua-language-server)
  require('mason-lspconfig').setup {
    -- false = hanya server di tabel `servers` yang di-enable. Dengan true, SETIAP server
    -- yang terpasang di Mason ikut aktif — kalau pyright dan basedpyright dua-duanya
    -- terpasang, keduanya menempel ke buffer Python dan hasil picker jadi dobel.
    automatic_enable = false,
  }

  -- Ensure the servers and tools above are installed
  --
  -- To check the current status of installed tools and/or manually install
  -- other tools, you can run
  --    :Mason
  --
  -- You can press `g?` for help in this menu.
  local ensure_installed = vim.tbl_keys(servers or {})
  vim.list_extend(ensure_installed, {
    'ruff', -- Python linter for nvim-lint
    'golangci-lint', -- Go linter for nvim-lint
    'hadolint', -- Dockerfile linter for nvim-lint
    'sql-formatter', -- SQL formatter for conform
    'markdownlint', -- Markdown linter for nvim-lint
  })

  -- pyright disediakan paket nix (pkgs.pyright), bukan Mason: mason/bin ada di
  -- depan PATH sehingga instalasi Mason yang rusak/terpisah akan menutupi binary
  -- yang berfungsi. Kalau kamu pindah mesin tanpa pyright dari nix, hapus baris ini
  -- supaya Mason yang memasangnya.
  ensure_installed = vim.tbl_filter(function(name) return name ~= 'pyright' end, ensure_installed)

  require('mason-tool-installer').setup { ensure_installed = ensure_installed }

  for name, server in pairs(servers) do
    vim.lsp.config(name, server)
    vim.lsp.enable(name)
  end
end

-- ============================================================
-- SECTION 8: FORMATTING
-- conform.nvim setup and keymap
-- ============================================================
do
  -- [[ Formatting ]]
  vim.pack.add { gh 'stevearc/conform.nvim' }
  require('conform').setup {
    notify_on_error = false,
    format_on_save = function(bufnr)
      -- You can specify filetypes to autoformat on save here:
      local enabled_filetypes = {
        -- lua = true,
        -- python = true,
      }
      if enabled_filetypes[vim.bo[bufnr].filetype] then
        return { timeout_ms = 500 }
      else
        return nil
      end
    end,
    default_format_opts = {
      lsp_format = 'fallback', -- Use external formatters if configured below, otherwise use LSP formatting. Set to `false` to disable LSP formatting entirely.
    },
    -- You can also specify external formatters in here.
    formatters = {
      -- Dialect per file: file MySQL (mis. alter_ocr_debug_mysql.sql) tidak
      -- bisa di-parse sebagai postgresql; dulu format-nya no-op tanpa pesan.
      sql_formatter = {
        args = function(_, ctx)
          return { '--language', ctx.filename:lower():match('mysql') and 'mysql' or 'postgresql' }
        end,
      },
    },
    formatters_by_ft = {
      go = { 'goimports', 'gofumpt' },
      -- sql-formatter menyisipkan spasi di parameter sqlc (`@id` -> `@ id`),
      -- yang merusak `sqlc generate`. Lewati format untuk project sqlc.
      sql = function(bufnr)
        if vim.fs.root(bufnr, { 'sqlc.yaml', 'sqlc.yml', 'sqlc.json' }) then return {} end
        return { 'sql_formatter' }
      end,
      -- rust = { 'rustfmt' },
      -- Run sequentially: fix import order (I001) lalu format.
      python = { 'ruff_organize_imports', 'ruff_format' },
      --
      -- You can use 'stop_after_first' to run the first available formatter from the list
      -- javascript = { "prettierd", "prettier", stop_after_first = true },
    },
  }

  -- LazyVim's format key (was <leader>f, which LazyVim uses for the Find group)
  vim.keymap.set({ 'n', 'v' }, '<leader>cf', function() require('conform').format { async = true } end, { desc = '[C]ode [F]ormat buffer' })
end

-- ============================================================
-- SECTION 9: AUTOCOMPLETE & SNIPPETS
-- blink.cmp and luasnip setup
-- ============================================================
do
  -- [[ Snippet Engine ]]

  -- NOTE: You can also specify plugin using a version range for its git tag.
  --  See `:help vim.version.range()` for more info
  vim.pack.add { { src = gh 'L3MON4D3/LuaSnip', version = vim.version.range '2.*' } }
  require('luasnip').setup {}

  -- `friendly-snippets` contains a variety of premade snippets.
  --    See the README about individual language/framework/plugin snippets:
  --    https://github.com/rafamadriz/friendly-snippets
  --
  vim.pack.add { gh 'rafamadriz/friendly-snippets' }
  require('luasnip.loaders.from_vscode').lazy_load()

  -- [[ Autocomplete Engine ]]
  vim.pack.add { { src = gh 'saghen/blink.cmp', version = vim.version.range '1.*' } }
  require('blink.cmp').setup {
    keymap = {
      -- 'default' (recommended) for mappings similar to built-in completions
      --   <c-y> to accept ([y]es) the completion.
      --    This will auto-import if your LSP supports it.
      --    This will expand snippets if the LSP sent a snippet.
      -- 'super-tab' for tab to accept
      -- 'enter' for enter to accept
      -- 'none' for no mappings
      --
      -- For an understanding of why the 'default' preset is recommended,
      -- you will need to read `:help ins-completion`
      --
      -- No, but seriously. Please read `:help ins-completion`, it is really good!
      --
      -- All presets have the following mappings:
      -- <tab>/<s-tab>: move to right/left of your snippet expansion
      -- <c-space>: Open menu or open docs if already open
      -- <c-n>/<c-p> or <up>/<down>: Select next/previous item
      -- <c-e>: Hide menu
      -- <c-y>: Accept
      --
      -- See `:help blink-cmp-config-keymap` for defining your own keymap
      preset = 'super-tab', -- <Tab> accept; fallback ke indent saat menu tutup

      -- Menu navigation on <c-j>/<c-k>. Both are safe to take over in insert
      -- mode: <c-j> is just another newline (Vim: "i_CTRL-J", <CR> still works)
      -- and <c-k> only starts a digraph. `fallback` keeps that built-in
      -- behaviour when the menu is closed.
      -- This intentionally gives up blink's <c-k> signature help; `gK` still
      -- opens it in normal mode, and signature.enabled auto-shows while typing.
      ['<c-j>'] = { 'select_next', 'fallback' },
      ['<c-k>'] = { 'select_prev', 'fallback' },

      -- For more advanced Luasnip keymaps (e.g. selecting choice nodes, expansion) see:
      --    https://github.com/L3MON4D3/LuaSnip?tab=readme-ov-file#keymaps
    },

    appearance = {
      -- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
      -- Adjusts spacing to ensure icons are aligned
      nerd_font_variant = 'mono',
    },

    completion = {
      -- By default, you may press `<c-space>` to show the documentation.
      -- Optionally, set `auto_show = true` to show the documentation after a delay.
      documentation = { auto_show = false, auto_show_delay_ms = 500 },
    },

    -- LazyVim: menu command-line muncul otomatis saat mengetik `:` (tidak
    -- untuk `/`/`?`), tanpa preselect item pertama. Default blink hanya
    -- auto-show di cmdwin, jadi tanpa ini harus <Tab> dulu.
    cmdline = {
      completion = {
        list = { selection = { preselect = false } },
        menu = {
          auto_show = function() return vim.fn.getcmdtype() == ':' end,
        },
      },
    },

    sources = {
      default = { 'lsp', 'path', 'snippets' },
    },

    snippets = { preset = 'luasnip' },

    -- Blink.cmp includes an optional, recommended rust fuzzy matcher,
    -- which automatically downloads a prebuilt binary when enabled.
    --
    -- See `:help blink-cmp-config-fuzzy` for more information
    fuzzy = { implementation = 'prefer_rust_with_warning' },

    -- Shows a signature help window while you type arguments for a function
    signature = { enabled = true },
  }
end

-- ============================================================
-- SECTION 10: TREESITTER
-- Parser installation, syntax highlighting, folds, indentation
-- ============================================================
do
  -- [[ Configure Treesitter ]]
  --  Used to highlight, edit, and navigate code
  --
  --  See `:help nvim-treesitter-intro`

  -- NOTE: You can also specify a branch or a specific commit
  vim.pack.add { { src = gh 'nvim-treesitter/nvim-treesitter', version = 'main' } }

  -- Sticky scroll: keeps enclosing function/class visible at top of window
  vim.pack.add { gh 'nvim-treesitter/nvim-treesitter-context' }
  require('treesitter-context').setup {}

  -- Ensure basic parsers are installed
  local parsers = { 'bash', 'c', 'diff', 'dockerfile', 'go', 'gomod', 'gosum', 'gowork', 'html', 'lua', 'luadoc', 'markdown', 'markdown_inline', 'query', 'sql', 'vim', 'vimdoc' }
  require('nvim-treesitter').install(parsers)

  ---@param buf integer
  ---@param language string
  local function treesitter_try_attach(buf, language)
    -- Check if the buffer is valid (might not be after install completes)
    if not vim.api.nvim_buf_is_valid(buf) then return end

    -- Check if a parser exists and load it
    if not vim.treesitter.language.add(language) then return end

    -- Enable syntax highlighting and other treesitter features
    vim.treesitter.start(buf, language)

    -- Enable treesitter based folds
    -- For more info on folds see `:help folds`
    -- vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
    -- vim.wo.foldmethod = 'expr'

    -- Check if treesitter indentation is available for this language, and if so enable it
    -- in case there is no indent query, the indentexpr will fallback to the vim's built in one
    local has_indent_query = vim.treesitter.query.get(language, 'indents') ~= nil

    -- Enable treesitter based indentation
    if has_indent_query then vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()" end
  end

  local available_parsers = require('nvim-treesitter').get_available()
  vim.api.nvim_create_autocmd('FileType', {
    callback = function(args)
      local buf, filetype = args.buf, args.match

      local language = vim.treesitter.language.get_lang(filetype)
      if not language then return end

      local installed_parsers = require('nvim-treesitter').get_installed 'parsers'

      if vim.tbl_contains(installed_parsers, language) then
        -- Enable the parser if it is already installed
        treesitter_try_attach(buf, language)
      elseif vim.tbl_contains(available_parsers, language) then
        -- If a parser is available in `nvim-treesitter`, auto-install it and enable it after the installation is done
        require('nvim-treesitter').install(language):await(function() treesitter_try_attach(buf, language) end)
      else
        -- Try to enable treesitter features in case the parser exists but is not available from `nvim-treesitter`
        treesitter_try_attach(buf, language)
      end
    end,
  })
end

-- ============================================================
-- SECTION 11: OPTIONAL EXAMPLES / NEXT STEPS
-- kickstart.plugins.* examples
-- ============================================================
do
  -- The following comments only work if you have downloaded the kickstart repo, not just copy pasted the
  -- init.lua. If you want these files, they are in the repository, so you can just download them and
  -- place them in the correct locations.

  -- NOTE: Next step on your Neovim journey: Add/Configure additional plugins for Kickstart
  --
  --  Here are some example plugins that I've included in the Kickstart repository.
  --  Uncomment any of the lines below to enable them (you will need to restart nvim).
  --
  -- require 'kickstart.plugins.debug'
  require 'kickstart.plugins.indent_line'
  require 'kickstart.plugins.lint'
  require 'kickstart.plugins.autopairs'
  -- require 'kickstart.plugins.neo-tree'

  -- NOTE: You can add your own plugins, configuration, etc. in `lua/custom/plugins/*.lua`.
  --
  -- For independent modules, use the convenience loader:
  require 'custom.plugins'
  --
  -- `custom.plugins` automatically loads files from that directory, but their
  -- order is unspecified. If plugins depend on each other, keep them in the same
  -- file and put their `vim.pack.add()` and `setup()` calls in the required order.
  --
  -- If separate modules need a specific order, require them explicitly instead:
  -- require 'custom.plugins.colorscheme'
  -- require 'custom.plugins.ui'
  -- require 'custom.plugins.git'
end

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
