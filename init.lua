-- ~/.config/nvim/init.lua

-- Opções básicas
vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.clipboard = "unnamedplus"
vim.opt.termguicolors = true
vim.opt.signcolumn = "yes"

-- Bootstrap do lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      vim.cmd.colorscheme("tokyonight")
    end,
  },

  { "williamboman/mason.nvim", config = true },

  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason-lspconfig.nvim",
      "hrsh7th/nvim-cmp",
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
    },
    config = function()
      require("mason-lspconfig").setup({
        ensure_installed = { "pyright", "ruff" },
      })

      local capabilities = require("cmp_nvim_lsp").default_capabilities()

      vim.lsp.config("pyright", { capabilities = capabilities })

      vim.lsp.config("ruff", {
        capabilities = capabilities,
        on_attach = function(client)
          client.server_capabilities.hoverProvider = false
        end,
      })

      vim.lsp.enable({ "pyright", "ruff" })

      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(ev)
          local map = function(keys, fn, desc)
            vim.keymap.set("n", keys, fn, { buffer = ev.buf, desc = desc })
          end
          map("gd", vim.lsp.buf.definition, "Ir para definição")
          map("gr", vim.lsp.buf.references, "Referências")
          map("K", vim.lsp.buf.hover, "Documentação")
          map("<leader>rn", vim.lsp.buf.rename, "Renomear")
          map("<leader>ca", vim.lsp.buf.code_action, "Ações de código")
          map("<leader>f", function()
            vim.lsp.buf.format({ async = true })
          end, "Formatar")
        end,
      })

      local cmp = require("cmp")
      cmp.setup({
        snippet = {
          expand = function(args)
            require("luasnip").lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
          ["<Tab>"] = cmp.mapping.select_next_item(),
          ["<S-Tab>"] = cmp.mapping.select_prev_item(),
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "luasnip" },
          { name = "buffer" },
          { name = "path" },
        }),
      })
    end,
  },

  {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").install({ "python", "lua", "vim", "markdown" })

      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "python", "lua", "vim", "markdown" },
        callback = function()
          pcall(vim.treesitter.start)
          vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end,
      })
    end,
  },

  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      local builtin = require("telescope.builtin")
      vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Buscar arquivos" })
      vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Buscar texto" })
    end,
  },

  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("nvim-tree").setup()
      vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "Árvore" })
    end,
  },

  { "nvim-lualine/lualine.nvim", config = true },
  { "lewis6991/gitsigns.nvim", config = true },
})

-- F5: executa o arquivo Python atual
vim.keymap.set("n", "<F5>", function()
  if vim.bo.filetype ~= "python" then
    vim.notify("F5 só está configurado para Python", vim.log.levels.WARN)
    return
  end
  vim.cmd("write")
  local file = vim.fn.shellescape(vim.fn.expand("%:p"))
  vim.cmd("botright 12split | terminal python3 " .. file)
end, { desc = "Executar arquivo Python" })

vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, { desc = "Diagnóstico anterior" })
vim.keymap.set("n", "]d", vim.diagnostic.goto_next, { desc = "Próximo diagnóstico" })

-- VizzyPy: LSP, F6 (enviar) e F7 (salvar XML)
require("vizzy")
vim.lsp.config('csharp_ls', {
  cmd = { 'csharp-ls' },
  filetypes = { 'cs' },
  root_markers = { '*.sln', '*.csproj', '.git' },
})
vim.lsp.enable('csharp_ls')
vim.lsp.enable('matlab_ls')
require('vizzy')
require("nvim-web-devicons").set_icon({
  vizzypy = {
    icon = "\u{f135}",
    color = "#ff9e64",
    cterm_color = "209",
    name = "Vizzypy",
  },
})
