-- VS Code-flavored Neovim. One file, native plugin manager (vim.pack, nvim 0.12+).
-- Update plugins: :lua vim.pack.update()   LSP servers: :Mason

vim.g.mapleader = " "

-- Neovide launched from Dock/Finder gets a bare PATH; avante needs claude + claude-agent-acp.
for _, d in ipairs({ vim.env.HOME .. "/.local/bin", "/opt/homebrew/bin", "/opt/homebrew/opt/rustup/bin" }) do
  if not vim.env.PATH:find(d, 1, true) then vim.env.PATH = d .. ":" .. vim.env.PATH end
end

-- Editor behavior (VS Code defaults)
local o = vim.opt
o.number = true
o.relativenumber = false
o.mouse = "a"
o.clipboard = "unnamedplus"
o.cursorline = true
o.signcolumn = "yes"
o.expandtab = true
o.tabstop = 4
o.shiftwidth = 4
o.smartindent = true
o.ignorecase = true
o.smartcase = true
o.undofile = true
o.scrolloff = 8
o.splitright = true
o.splitbelow = true
o.wrap = false
o.updatetime = 250
o.showmode = false
o.laststatus = 3
o.confirm = true

-- Plugins
-- avante ships Rust libs. `make` needs cargo (not installed); :AvanteBuild downloads prebuilt ones.
vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    if ev.data.spec.name == "avante.nvim" and (ev.data.kind == "install" or ev.data.kind == "update") then
      vim.notify("avante updated: restart nvim, then run :AvanteBuild", vim.log.levels.WARN)
    end
  end,
})
vim.pack.add({
  { src = "https://github.com/avante-corp/avante.nvim", version = "v0.5.0" }, -- Cursor-style AI chat/edit
  "https://github.com/nvim-lua/plenary.nvim", -- avante deps (missing from its vim.pack README)
  "https://github.com/MunifTanjim/nui.nvim",
  "https://github.com/ColinKennedy/mega.logging",
  "https://github.com/ColinKennedy/mega.cmdparse",
  "https://github.com/Mofiqul/vscode.nvim",
  "https://github.com/nvim-tree/nvim-web-devicons",
  "https://github.com/folke/snacks.nvim", -- terminal, lazygit, indent guides, notifier
  "https://github.com/nvim-telescope/telescope.nvim", -- Ctrl+P picker, grep, symbols
  { src = "https://github.com/nvim-neo-tree/neo-tree.nvim", version = "v3.x" }, -- side panel file tree
  "https://github.com/akinsho/bufferline.nvim", -- tabs
  "https://github.com/nvim-lualine/lualine.nvim", -- status bar
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/mason-org/mason.nvim",
  "https://github.com/mason-org/mason-lspconfig.nvim",
  { src = "https://github.com/saghen/blink.cmp", version = vim.version.range("1.*") }, -- IntelliSense popup
  { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
  "https://github.com/lewis6991/gitsigns.nvim",
  "https://github.com/windwp/nvim-autopairs",
  "https://github.com/folke/which-key.nvim",
  "https://github.com/MeanderingProgrammer/render-markdown.nvim", -- in-buffer Markdown preview
  -- Small-polish plugins (Sam Natale, "6 Tiny Neovim Plugins")
  "https://github.com/rachartier/tiny-cmdline.nvim", -- centered floating : prompt (needs cmdheight=0 + ui2)
  "https://github.com/mawkler/modicator.nvim", -- line-number colour follows mode
  "https://github.com/Wansmer/treesj", -- split/join blocks
  "https://github.com/kevinhwang91/nvim-hlslens", -- match count next to search hits
  "https://github.com/chrisgrieser/nvim-chainsaw", -- insert log statements
  "https://github.com/abecodes/tabout.nvim", -- Tab jumps out of ) ] } quotes
  -- Video: "11 Neovim plugins" picks not already covered
  "https://github.com/folke/flash.nvim", -- s + 2 letters jumps anywhere on screen
  { src = "https://github.com/nvim-treesitter/nvim-treesitter-textobjects", version = "main" }, -- af/if, ac/ic, aa/ia
  "https://github.com/echasnovski/mini.surround", -- gsa/gsd/gsr add/delete/replace surrounding
  -- Rust (video: "Ultimate Neovim setup for Rust development", Let's Get Rusty)
  { src = "https://github.com/mrcjkb/rustaceanvim", version = vim.version.range("^9") }, -- rust-analyzer + debug/test helpers
  "https://github.com/saecki/crates.nvim", -- Cargo.toml version hints
  "https://github.com/mfussenegger/nvim-dap", -- debugger
  "https://github.com/rcarriga/nvim-dap-ui",
  "https://github.com/nvim-neotest/nvim-nio",
  -- Cursor-like additions
  "https://github.com/coder/claudecode.nvim", -- Claude Code agent in a terminal panel, sees your file/selection, diffs to accept
  "https://github.com/sindrets/diffview.nvim", -- Source Control-style diff + file history
  "https://github.com/stevearc/conform.nvim", -- format on save (ruff, prettier, stylua)
  "https://github.com/folke/persistence.nvim", -- session restore
}, { confirm = false })

vim.o.cmdheight = 0 -- tiny-cmdline
require("vim._core.ui2").enable({}) -- experimental in 0.12; remove this line if the UI misbehaves

require("vscode").setup({ style = "dark" })
vim.cmd.colorscheme("vscode")

require("neo-tree").setup({
  filesystem = {
    hijack_netrw_behavior = "open_default",
    filtered_items = { visible = true, hide_dotfiles = false, hide_gitignored = false },
    follow_current_file = { enabled = true },
  },
  window = { width = 32 },
})

require("telescope").setup({
  defaults = { file_ignore_patterns = { "^.git/", "node_modules/", "target/" } },
  pickers = { find_files = { hidden = true } },
})

require("snacks").setup({
  terminal = {},
  lazygit = {},
  indent = {},
  notifier = {},
  input = {},
})

require("bufferline").setup({
  options = { diagnostics = "nvim_lsp", close_command = function(n) Snacks.bufdelete(n) end },
})
require("lualine").setup({ options = { theme = "vscode", globalstatus = true } })
require("gitsigns").setup()
require("nvim-autopairs").setup()
require("which-key").setup()
-- Renders headings, tables, code blocks, task lists and callouts in the buffer (CommonMark + GFM, like Obsidian)
-- "Avante" = the AI chat sidebar (video: Sam Natale, "AI & Code Suggestions", render-markdown on the chat buffer)
require("render-markdown").setup({ file_types = { "markdown", "Avante" }, render_modes = { "n", "c", "t" } })

-- AI chat/edit (<leader>aa). ponytail: Claude Code via ACP uses the `claude` login, no API key; needs `claude-agent-acp` on PATH.
require("avante").setup({
  provider = "claude-code",
  acp_providers = {
    ["claude-code"] = { env = { ACP_PERMISSION_MODE = "default" } }, -- plugin default is bypassPermissions
  },
})

-- Claude Code agent panel (<leader>cc). Separate from avante: this runs the real `claude` CLI and shares your open file/selection.
require("claudecode").setup({})
require("diffview").setup({})
require("persistence").setup({})

-- Format on save. Rust keeps its own autocmd below. Markdown is left alone on purpose (Obsidian notes).
-- ruff comes from mason (:MasonInstall prettier stylua); mason's bin dir is on PATH.
require("conform").setup({
  formatters_by_ft = {
    python = { "ruff_organize_imports", "ruff_format" },
    javascript = { "prettier" }, typescript = { "prettier" },
    javascriptreact = { "prettier" }, typescriptreact = { "prettier" },
    json = { "prettier" }, yaml = { "prettier" }, html = { "prettier" }, css = { "prettier" },
    lua = { "stylua" },
  },
  format_on_save = { timeout_ms = 1500, lsp_format = "fallback" },
})

-- Syntax highlighting
local parsers = { "python", "javascript", "typescript", "tsx", "json", "yaml", "toml", "html", "css",
  "bash", "lua", "markdown", "markdown_inline", "dockerfile", "go", "rust", "sql" }
require("nvim-treesitter").install(parsers)
vim.api.nvim_create_autocmd("FileType", {
  callback = function() pcall(vim.treesitter.start) end,
})

-- Small-polish plugins
require("tiny-cmdline").setup({ on_reposition = require("tiny-cmdline").adapters.blink })
require("modicator").setup() -- needs the colorscheme loaded first (it is)
require("treesj").setup({ use_default_keymaps = false }) -- defaults clash with <leader>m / <leader>s
require("chainsaw").setup()
require("hlslens").setup()
-- tabout before blink: blink's Tab falls back to the previous mapping when its menu is closed
require("tabout").setup({ completion = false })

-- Jump: s = flash jump, S = select a treesitter node
require("flash").setup()
vim.keymap.set({ "n", "x", "o" }, "s", function() require("flash").jump() end, { desc = "Flash jump" })
vim.keymap.set({ "n", "x", "o" }, "S", function() require("flash").treesitter() end, { desc = "Flash treesitter" })

-- Surround on gs* so it doesn't fight flash's s
require("mini.surround").setup({
  mappings = { add = "gsa", delete = "gsd", find = "gsf", find_left = "gsF",
    highlight = "gsh", replace = "gsr", update_n_lines = "gsn" },
})

-- Treesitter text objects: vaf / dif / cac etc.
require("nvim-treesitter-textobjects").setup({ select = { lookahead = true } })
for key, obj in pairs({ af = "@function.outer", ["if"] = "@function.inner", ac = "@class.outer",
  ic = "@class.inner", aa = "@parameter.outer", ia = "@parameter.inner" }) do
  vim.keymap.set({ "x", "o" }, key, function()
    require("nvim-treesitter-textobjects.select").select_textobject(obj, "textobjects")
  end, { desc = "TS " .. obj })
end

-- LSP progress ("indexing...") through the snacks notifier, like fidget.nvim
vim.api.nvim_create_autocmd("LspProgress", {
  callback = function(ev)
    local value = ev.data.params.value
    vim.notify(vim.lsp.status(), vim.log.levels.INFO, {
      id = "lsp_progress", title = "LSP",
      opts = function(n) n.icon = value.kind == "end" and " " or "󰔟 " end,
    })
  end,
})

-- Completion: Tab accepts, like VS Code
require("blink.cmp").setup({
  keymap = { preset = "super-tab" },
  completion = { documentation = { auto_show = true } },
  signature = { enabled = true },
})

-- Language servers (installed + enabled by mason)
vim.lsp.config("lua_ls", { settings = { Lua = { diagnostics = { globals = { "vim", "Snacks" } } } } })
require("mason").setup()
require("mason-lspconfig").setup({
  ensure_installed = { "pyright", "ruff", "ts_ls", "lua_ls", "jsonls", "yamlls", "taplo", "bashls", "marksman" },
})
-- Rust: rustaceanvim starts rust-analyzer itself (rustup's, matches toolchain); do not vim.lsp.enable it.
vim.diagnostic.config({ virtual_text = true, severity_sort = true })

-- Rust: debugger (codelldb from Mason: :MasonInstall codelldb), Cargo.toml hints, format on save
vim.g.rustaceanvim = {
  dap = (function()
    local ext = vim.fn.stdpath("data") .. "/mason/packages/codelldb/extension/"
    if vim.fn.isdirectory(ext) == 0 then return {} end -- ponytail: debugger off until codelldb is installed
    return { adapter = require("rustaceanvim.config").get_codelldb_adapter(ext .. "adapter/codelldb", ext .. "lldb/lib/liblldb.dylib") }
  end)(),
}
require("crates").setup({ lsp = { enabled = true, actions = true, completion = true, hover = true } })
local dap, dapui = require("dap"), require("dapui")
dapui.setup()
dap.listeners.before.attach.dapui = dapui.open
dap.listeners.before.launch.dapui = dapui.open
dap.listeners.before.event_terminated.dapui = dapui.close
dap.listeners.before.event_exited.dapui = dapui.close
vim.api.nvim_create_autocmd("BufWritePre", { pattern = "*.rs", callback = function() vim.lsp.buf.format({ async = false }) end })

-- Keymaps: VS Code shortcuts. Cmd works in Neovide; Ctrl versions work in any terminal.
local map = function(modes, lhs, rhs, desc) vim.keymap.set(modes, lhs, rhs, { desc = desc, silent = true }) end
local tele = { files = "find_files", commands = "commands", grep = "live_grep", lines = "current_buffer_fuzzy_find",
  lsp_symbols = "lsp_document_symbols", diagnostics = "diagnostics", lsp_references = "lsp_references" }
local P = function(name, opts) return function() require("telescope.builtin")[tele[name]](opts) end end
local nvi = { "n", "v", "i" }

for _, m in ipairs({ "D", "C" }) do
  local k = function(key) return "<" .. m .. "-" .. key .. ">" end
  map(nvi, k("s"), "<Cmd>write<CR>", "Save")
  map({ "n", "i" }, k("p"), P("files"), "Go to file")
  map({ "n", "i" }, k("b"), function()
    if vim.bo.filetype == "neo-tree" then vim.cmd("wincmd p")
    else vim.cmd("Neotree focus") end
  end, "Explorer: open / focus / back to editor") -- ponytail: <leader>e still toggles show/hide
  map({ "n", "i", "t" }, k("`"), function() Snacks.terminal.toggle() end, "Toggle terminal")
  map({ "n", "i", "t" }, k("j"), function() Snacks.terminal.toggle() end, "Toggle terminal")
  map("n", k("/"), "gcc", "Toggle comment")
  map("v", k("/"), "gc", "Toggle comment")
  map({ "n", "i" }, k("."), vim.lsp.buf.code_action, "Quick fix")
end
map("n", "<C-_>", "gcc", "Toggle comment") -- terminals send Ctrl+/ as Ctrl+_
map("v", "<C-_>", "gc", "Toggle comment")
map({ "n", "i" }, "<C-S-p>", P("commands"), "Command palette")
map({ "n", "i" }, "<D-S-p>", P("commands"), "Command palette")
map("n", "<leader>m", "<cmd>RenderMarkdown buf_toggle<cr>", "Toggle Markdown preview")
map({ "n", "i" }, "<D-S-v>", "<cmd>RenderMarkdown buf_toggle<cr>", "Toggle Markdown preview") -- Neovide
map({ "n", "i" }, "<D-S-f>", P("grep"), "Search in files")
map({ "n", "i" }, "<D-f>", P("lines"), "Find in file")
map({ "n", "i" }, "<D-S-o>", P("lsp_symbols"), "Go to symbol")
map({ "n", "i" }, "<D-S-m>", P("diagnostics"), "Problems")
map({ "n", "i" }, "<D-w>", function() Snacks.bufdelete() end, "Close tab")
map({ "n", "i" }, "<D-z>", "<Cmd>undo<CR>", "Undo")
map({ "n", "i" }, "<D-S-z>", "<Cmd>redo<CR>", "Redo")
map({ "n", "i" }, "<D-a>", "<Esc>ggVG", "Select all")
map("v", "<D-c>", '"+y', "Copy")
map("v", "<D-x>", '"+d', "Cut")
map({ "n", "v" }, "<D-v>", '"+p', "Paste")
map({ "i", "c" }, "<D-v>", "<C-r>+", "Paste")
map("t", "<D-v>", '<C-\\><C-n>"+pi', "Paste")
map("n", "<C-Tab>", "<Cmd>BufferLineCycleNext<CR>", "Next tab")
map("n", "<C-S-Tab>", "<Cmd>BufferLineCyclePrev<CR>", "Previous tab")
map("n", "<D-S-]>", "<Cmd>BufferLineCycleNext<CR>", "Next tab")
map("n", "<D-S-[>", "<Cmd>BufferLineCyclePrev<CR>", "Previous tab")
map("n", "gt", "<Cmd>BufferLineCycleNext<CR>", "Next tab")
map("n", "gT", "<Cmd>BufferLineCyclePrev<CR>", "Previous tab")
map("n", "<A-Up>", "<Cmd>move .-2<CR>==", "Move line up")
map("n", "<A-Down>", "<Cmd>move .+1<CR>==", "Move line down")
map("v", "<A-Up>", ":move '<-2<CR>gv=gv", "Move lines up")
map("v", "<A-Down>", ":move '>+1<CR>gv=gv", "Move lines down")
map("n", "<F12>", vim.lsp.buf.definition, "Go to definition")
map("n", "<S-F12>", P("lsp_references"), "Find references")
map("n", "<F2>", vim.lsp.buf.rename, "Rename symbol")
map("n", "<S-A-f>", function() vim.lsp.buf.format() end, "Format document")
map("n", "<Esc>", "<Cmd>nohlsearch<CR>")

-- Debugger: VS Code keys (F-keys need fn on a Mac keyboard)
map("n", "<F5>", function() dap.continue() end, "Debug: start / continue")
map("n", "<S-F5>", function() dap.terminate() end, "Debug: stop")
map("n", "<F9>", function() dap.toggle_breakpoint() end, "Debug: toggle breakpoint")
map("n", "<F10>", function() dap.step_over() end, "Debug: step over")
map("n", "<F11>", function() dap.step_into() end, "Debug: step into")
map("n", "<S-F11>", function() dap.step_out() end, "Debug: step out")
map("n", "<leader>rt", "<Cmd>RustLsp testables<CR>", "Rust: run tests")
map("n", "<leader>rr", "<Cmd>RustLsp runnables<CR>", "Rust: run")

-- Small-polish plugin keys
map("n", "<leader>j", "<Cmd>TSJToggle<CR>", "Split/join block")
for _, k in ipairs({ "n", "N", "*", "#", "g*", "g#" }) do
  local pre = (k == "n" or k == "N") and ("<Cmd>execute('normal! ' . v:count1 . '" .. k .. "')<CR>") or k
  map("n", k, pre .. "<Cmd>lua require('hlslens').start()<CR>", "Search + match count")
end
map("n", "<leader>ll", function() require("chainsaw").variableLog() end, "Log variable")
map("n", "<leader>lo", function() require("chainsaw").objectLog() end, "Log object")
map("n", "<leader>lr", function() require("chainsaw").removeLogs() end, "Remove logs")

-- Claude Code agent (<leader>c*; avante keeps <leader>a*)
map("n", "<leader>cc", "<Cmd>ClaudeCode<CR>", "Claude Code: toggle")
map("n", "<leader>cf", "<Cmd>ClaudeCodeFocus<CR>", "Claude Code: focus")
map("n", "<leader>cr", "<Cmd>ClaudeCode --resume<CR>", "Claude Code: resume")
map("n", "<leader>cb", "<Cmd>ClaudeCodeAdd %<CR>", "Claude Code: add this file")
map("v", "<leader>cs", "<Cmd>ClaudeCodeSend<CR>", "Claude Code: send selection")
map("n", "<leader>cy", "<Cmd>ClaudeCodeDiffAccept<CR>", "Claude Code: accept diff")
map("n", "<leader>cn", "<Cmd>ClaudeCodeDiffDeny<CR>", "Claude Code: reject diff")
-- Git review and sessions (<leader>v* = version control)
map("n", "<leader>vd", "<Cmd>DiffviewOpen<CR>", "Git: diff view")
map("n", "<leader>vh", "<Cmd>DiffviewFileHistory %<CR>", "Git: file history")
map("n", "<leader>vc", "<Cmd>DiffviewClose<CR>", "Git: close diff view")
map("n", "<leader>vg", function() Snacks.lazygit() end, "Git: lazygit")
map("n", "<leader>qs", function() require("persistence").load() end, "Session: restore for this folder")
map("n", "<leader>ql", function() require("persistence").load({ last = true }) end, "Session: restore last")

-- Same actions under Space for terminals that swallow Cmd/Ctrl combos
map("n", "<leader>f", P("files"), "Find file")
map("n", "<leader>g", P("grep"), "Search in files")
map("n", "<leader>e", "<Cmd>Neotree toggle<CR>", "Explorer")
map("n", "<leader>p", P("commands"), "Command palette")
map("n", "<leader>x", P("diagnostics"), "Problems")
map("n", "<leader>s", P("lsp_symbols"), "Symbols")

-- Neovide (GUI app: real Cmd keys, smooth scroll)
if vim.g.neovide then
  vim.o.guifont = "Dank Mono,Symbols Nerd Font Mono:h15" -- text font, icon fallback
  vim.g.neovide_input_macos_option_key_is_meta = "only_left"
  vim.g.neovide_cursor_animation_length = 0.05
  vim.g.neovide_scroll_animation_length = 0.15
end
