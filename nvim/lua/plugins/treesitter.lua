-- Treesitter configuration

return {
  {
    "nvim-treesitter/nvim-treesitter",
    lazy = false, -- does not support lazy-loading
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")

      ts.install({
        -- Shell
        "bash",
        "vim",
        "vimdoc",
        "regex",
        "diff",
        "fish",

        -- Git
        "git_config",
        "git_rebase",
        "gitattributes",
        "gitcommit",
        "gitignore",

        -- Web
        "html",
        "css",
        "javascript",
        "typescript",

        -- Data & Config
        "desktop",
        "json",
        "json5",
        "toml",
        "xml",
        "yaml",

        -- Programming languages
        "c",
        "cpp",
        "lua",
        "luau",
        "python",
        "go",
        "gomod",
        "gosum",
        "gowork",
        "rust",
        "jinja",

        -- Infrastructure
        "hcl",
        "terraform",
        "nix",
        "dockerfile",
        "make",
        "ssh_config",

        -- Other
        "markdown",
        "markdown_inline",
        "sql",
        "just",
      })

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("treesitter_start", { clear = true }),
        desc = "Start treesitter, install a missing parser first",
        callback = function(ev)
          local lang = vim.treesitter.language.get_lang(ev.match)
          if pcall(vim.treesitter.start, ev.buf, lang) then
            return
          end
          if vim.list_contains(ts.get_available(), lang) then
            ts.install(lang):await(function()
              pcall(vim.treesitter.start, ev.buf, lang)
            end)
          end
        end,
      })
    end,
  },

  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      require("nvim-treesitter-textobjects").setup({ select = { lookahead = true } })

      local map = vim.keymap.set
      local select = require("nvim-treesitter-textobjects.select")
      local move = require("nvim-treesitter-textobjects.move")
      local swap = require("nvim-treesitter-textobjects.swap")

      for key, obj in pairs({ f = "function", c = "class", a = "parameter", o = "block" }) do
        map({ "x", "o" }, "a" .. key, function()
          select.select_textobject("@" .. obj .. ".outer", "textobjects")
        end, { desc = "outer " .. obj })
        map({ "x", "o" }, "i" .. key, function()
          select.select_textobject("@" .. obj .. ".inner", "textobjects")
        end, { desc = "inner " .. obj })
      end

      for key, spec in pairs({
        ["]f"] = { move.goto_next_start, "Next function" },
        ["]F"] = { move.goto_next_end, "Next function end" },
        ["[f"] = { move.goto_previous_start, "Prev function" },
        ["[F"] = { move.goto_previous_end, "Prev function end" },
      }) do
        map({ "n", "x", "o" }, key, function()
          spec[1]("@function.outer", "textobjects")
        end, { desc = spec[2] })
      end

      map("n", "<leader>cs", function()
        swap.swap_next("@parameter.inner")
      end, { desc = "Swap next param" })
      map("n", "<leader>cS", function()
        swap.swap_previous("@parameter.inner")
      end, { desc = "Swap prev param" })
    end,
  },
}
