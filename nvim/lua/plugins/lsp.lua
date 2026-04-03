return {
  "neovim/nvim-lspconfig",
  dependencies = {
    "williamboman/mason.nvim",
    "hrsh7th/cmp-nvim-lsp",
    "hrsh7th/nvim-cmp",
    "L3MON4D3/LuaSnip",
    "j-hui/fidget.nvim",
  },

  config = function()
    local cmp     = require("cmp")
    local lspcmp  = require("cmp_nvim_lsp")
    local caps    = vim.tbl_deep_extend(
      "force",
      {},
      vim.lsp.protocol.make_client_capabilities(),
      lspcmp.default_capabilities()
    )

    -- UI for LSP startup/progress
    require("fidget").setup{}

    -- Mason installer UI
    require("mason").setup()

    -- === manual LSP config ===
    local servers = { "rust_analyzer", "hls", "pylsp"}
    for _, srv in ipairs(servers) do
      require("lspconfig")[srv].setup {
        capabilities = caps,
      }
    end

    require('lspconfig').clangd.setup {
        capabilities = caps,
        cmd = {
            "clangd",
            "--offset-encoding=utf-16", -- To fix the "multiple encoding" warning
            "--header-insertion=never", -- Optional: Stops clangd from adding extra includes
        },
    }

    require("lspconfig")["tinymist"].setup {
        capabilities = caps,
        settings = {
            formatterMode = "typstyle",
            exportPdf = "onType",
            semanticTokens = "disable",

            lint = {
                enabled = true,
                when = "onType",
            },
        },

        on_attach = function(client, bufnr)
            vim.keymap.set("n", "<leader>tp", function()
                client:exec_cmd({
                    title = "pin",
                    command = "tinymist.pinMain",
                    arguments = { vim.api.nvim_buf_get_name(0) },
                }, { bufnr = bufnr })
            end, { desc = "[T]inymist [P]in", noremap = true })

            vim.keymap.set("n", "<leader>tu", function()
                client:exec_cmd({
                    title = "unpin",
                    command = "tinymist.pinMain",
                    arguments = { vim.v.null },
                }, { bufnr = bufnr })
            end, { desc = "[T]inymist [U]npin", noremap = true })
        end,
    }

    -- Show diagnostic in a floating window (cleaner than virtual text)
    vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, { desc = "Line Diagnostic" })
    -- (optional) your cmp setup…
    cmp.setup({
      snippet = {
        expand = function(args)
          require("luasnip").lsp_expand(args.body)
        end,
      },
      mapping = cmp.mapping.preset.insert({
        ["<C-n>"] = cmp.mapping.select_next_item(),
        ["<C-p>"] = cmp.mapping.select_prev_item(),
        ["<C-y>"] = cmp.mapping.confirm{ select = true },
      }),
      sources = {
        { name = "nvim_lsp" },
        { name = "buffer" },
      },
    })

    -- nicer diagnostics floats
    vim.diagnostic.config({
      float = { border = "rounded", source = "always" },
    })

    -- (optional) LSP keymaps on attach
    vim.api.nvim_create_autocmd("LspAttach", {
      callback = function(e)
        local opts = { buffer = e.buf }
        vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
        vim.keymap.set("n", "K",  vim.lsp.buf.hover,      opts)
      end,
    })
  end,
}
