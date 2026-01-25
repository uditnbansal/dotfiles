-- Optional: keep lsp-zero just for default keymaps + cmp actions
local lsp_zero = require("lsp-zero")

-- Global on_attach for keymaps (applies to every server)
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    -- args.buf is the buffer number
    lsp_zero.default_keymaps({ buffer = args.buf })
  end,
})

-- Mason: installs LSP servers
require("mason").setup({})

-- mason-lspconfig: bridge between mason packages and lsp server names
require("mason-lspconfig").setup({
  -- you can uncomment to ensure these are installed
  -- ensure_installed = { "lua_ls", "bashls", "pylsp" },
})

-- Server-specific settings (merge with defaults shipped by nvim-lspconfig)
vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      completion = {
        callSnippet = "Replace",
      },
      diagnostics = {
        disable = { "missing-fields" },
      },
    },
  },
})

vim.lsp.config("bashls", {})

vim.lsp.config("pylsp", {
  settings = {
    pylsp = {
      plugins = {
        pycodestyle = {
          ignore = { "W391", "W503" },
          maxLineLength = 100,
        },
      },
    },
  },
})

-- Enable (auto-start) these servers when their filetypes open
vim.lsp.enable({ "lua_ls", "bashls", "pylsp" })

-- CMP (completion)
local cmp = require("cmp")
local cmp_action = lsp_zero.cmp_action()

cmp.setup({
  mapping = cmp.mapping.preset.insert({
    ["<CR>"] = cmp.mapping.confirm({ select = false }),
    ["<C-Space>"] = cmp.mapping.complete(),
    ["<C-f>"] = cmp_action.luasnip_jump_forward(),
    ["<C-b>"] = cmp_action.luasnip_jump_backward(),
    ["<C-u>"] = cmp.mapping.scroll_docs(-4),
    ["<C-d>"] = cmp.mapping.scroll_docs(4),
  }),
})

