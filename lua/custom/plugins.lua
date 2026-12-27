local plugins = {
  --======== LUA =========--
  {
    "nvim-lua/plenary.nvim",
  },
  {
    "nvim-tree/nvim-web-devicons",
  },
  {
    "wbthomason/packer.nvim",
  },
  {
    "Shresth72/navigation.nvim",
    lazy = false,
  },
  {
    "echasnovski/mini.icons",
    version = false,
  },
  {
    "neovim/nvim-lspconfig",
    config = function()
      require "plugins.configs.lspconfig"
      require "custom.configs.lspconfig"
    end,
  },
  --======== IMAGE RENDERING =========
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
      image = {
        force = true,
        doc = {
          enabled = true,
          inline = true,
        },
      },
    },
  },
  --======== MASON PACKAGES =========
  {
    "williamboman/mason.nvim",
    opts = {
      ensure_installed = {
        "rust-analyzer",
        "typescript-language-server",
        "gradle-language-server",
        "eslint-lsp",
        "glsl_analyzer",
        "prettier",
        "tailwindcss-language-server",
        "yaml-language-server",
        "clangd",
        "lua-language-server",
        "clang-format",
        "python-lsp-server",
        "codelldb",
        "gopls",
        "gofumpt",
        "golines",
        "asm-lsp",
        "terraform-ls",
        "shfmt",
      },
    },
  },
  --=========== TMUX ============
  {
    "christoomey/vim-tmux-navigator",
    lazy = false,
  },
  --=========== SESSIONS ============
  {
    "rmagatti/auto-session",
    lazy = false,
    keys = {
      { "<leader>fs", "<cmd>AutoSession search<CR>", desc = "Session Search" },
    },
    config = function()
      require("auto-session").setup()
    end,
  },
  --========= CODE FORMATTERS ===========
  {
    "stevearc/conform.nvim",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      require "custom.configs.conform"
    end,
  },
  --========== UTILS ============
  -- {
  --   "j-hui/fidget.nvim",
  --   tag = "legacy",
  --   event = "VeryLazy",
  --   opts = {
  --     window = {
  --       blend = 0,
  --     },
  --   },
  -- },
  {
    "esmuellert/codediff.nvim",
    cmd = "CodeDiff",
    opts = {},
    config = function(_, opts)
      require("codediff").setup(opts)

      local sentinel
      local redirecting = false
      local last_buf = {}

      local function find_codediff_tab()
        for _, tabpage in ipairs(vim.api.nvim_list_tabpages()) do
          if require("codediff").get_session(tabpage) then
            return tabpage
          end
        end
      end

      local function ensure_sentinel()
        if sentinel and vim.api.nvim_buf_is_valid(sentinel) then
          return sentinel
        end
        sentinel = vim.api.nvim_create_buf(true, true)
        pcall(vim.api.nvim_buf_set_name, sentinel, "CodeDiff")
        vim.bo[sentinel].buflisted = true
        vim.bo[sentinel].bufhidden = "hide"
        vim.bo[sentinel].filetype = "codediff-tab"
        return sentinel
      end

      local function sync_sentinel_to_tabs()
        local s = ensure_sentinel()
        for _, tabpage in ipairs(vim.api.nvim_list_tabpages()) do
          local ok, bufs = pcall(function()
            return vim.t[tabpage].bufs
          end)
          if ok and type(bufs) == "table" then
            for i = #bufs, 1, -1 do
              if bufs[i] == s then
                table.remove(bufs, i)
              end
            end
            bufs[#bufs + 1] = s
            vim.t[tabpage].bufs = bufs
          end
        end
      end

      local function remove_sentinel()
        local s = sentinel
        if not s then
          return
        end
        for _, tabpage in ipairs(vim.api.nvim_list_tabpages()) do
          local ok, bufs = pcall(function()
            return vim.t[tabpage].bufs
          end)
          if ok and type(bufs) == "table" then
            for i = #bufs, 1, -1 do
              if bufs[i] == s then
                table.remove(bufs, i)
              end
            end
            vim.t[tabpage].bufs = bufs
          end
        end
        sentinel = nil
        if vim.api.nvim_buf_is_valid(s) then
          pcall(vim.api.nvim_buf_delete, s, { force = true })
        end
      end

      local function redirect_from_sentinel()
        if redirecting or vim.api.nvim_get_current_buf() ~= sentinel then
          return
        end
        local source_win = vim.api.nvim_get_current_win()
        local source_tab = vim.api.nvim_get_current_tabpage()
        local prev = last_buf[source_win]
        if not prev or prev == sentinel or not vim.api.nvim_buf_is_valid(prev) then
          local alt = vim.fn.bufnr("#")
          if alt > 0 and alt ~= sentinel and vim.api.nvim_buf_is_valid(alt) then
            prev = alt
          end
        end
        if not prev or prev == sentinel or not vim.api.nvim_buf_is_valid(prev) then
          for _, b in ipairs(vim.api.nvim_list_bufs()) do
            if b ~= sentinel and vim.api.nvim_buf_is_valid(b) and vim.bo[b].buflisted then
              prev = b
              break
            end
          end
        end
        redirecting = true
        vim.schedule(function()
          if
            vim.api.nvim_win_is_valid(source_win)
            and prev
            and vim.api.nvim_buf_is_valid(prev)
            and vim.api.nvim_win_get_buf(source_win) == sentinel
          then
            pcall(vim.api.nvim_win_set_buf, source_win, prev)
          end
          local cd_tab = find_codediff_tab()
          if cd_tab and cd_tab ~= source_tab then
            vim.api.nvim_set_current_tabpage(cd_tab)
          end
          redirecting = false
        end)
      end

      local function nvchad_tabufline(direction)
        local ok, tabufline = pcall(require, "nvchad.tabufline")
        if not ok then
          vim.cmd(direction > 0 and "bnext" or "bprevious")
          return
        end
        if direction > 0 then
          tabufline.tabuflineNext()
        else
          tabufline.tabuflinePrev()
        end
      end

      local function cycle_buffers(direction)
        local s = sentinel
        local raw = vim.t.bufs
        if not s or not vim.api.nvim_buf_is_valid(s) or type(raw) ~= "table" then
          return nvchad_tabufline(direction)
        end

        local bufs = {}
        local sentinel_index
        for _, nr in ipairs(raw) do
          if vim.api.nvim_buf_is_valid(nr) then
            bufs[#bufs + 1] = nr
            if nr == s then
              sentinel_index = #bufs
            end
          end
        end
        vim.t.bufs = bufs

        if not sentinel_index then
          return nvchad_tabufline(direction)
        end

        local current_tab = vim.api.nvim_get_current_tabpage()
        local current_buf = vim.api.nvim_get_current_buf()
        local current_index
        for i, nr in ipairs(bufs) do
          if nr == current_buf then
            current_index = i
            break
          end
        end

        local step = direction > 0 and 1 or -1
        local target_index
        if current_index then
          target_index = ((current_index - 1 + step) % #bufs) + 1
        else
          target_index = 1
        end

        if bufs[target_index] == s then
          local continuation_index = target_index
          for _ = 1, #bufs do
            continuation_index = ((continuation_index - 1 + step) % #bufs) + 1
            if bufs[continuation_index] ~= s then
              break
            end
          end
          local continuation = bufs[continuation_index]
          if continuation and vim.api.nvim_buf_is_valid(continuation) then
            pcall(vim.api.nvim_win_set_buf, vim.api.nvim_get_current_win(), continuation)
          end
          local cd_tab = find_codediff_tab()
          if cd_tab and cd_tab ~= current_tab then
            vim.api.nvim_set_current_tabpage(cd_tab)
          end
          return
        end

        local target = bufs[target_index]
        if target and vim.api.nvim_buf_is_valid(target) then
          vim.cmd("buffer " .. target)
        end
      end

      vim.keymap.set("n", "<Tab>", function()
        cycle_buffers(1)
      end, { desc = "Goto next buffer", silent = true, noremap = true })

      vim.keymap.set("n", "<S-Tab>", function()
        cycle_buffers(-1)
      end, { desc = "Goto previous buffer", silent = true, noremap = true })

      vim.api.nvim_create_autocmd("BufEnter", {
        callback = function(event)
          if sentinel and event.buf == sentinel then
            redirect_from_sentinel()
          else
            last_buf[vim.api.nvim_get_current_win()] = event.buf
          end
        end,
      })

      vim.api.nvim_create_autocmd("TabEnter", {
        callback = function()
          if find_codediff_tab() then
            sync_sentinel_to_tabs()
          end
        end,
      })

      vim.api.nvim_create_autocmd("User", {
        pattern = "CodeDiffRender",
        callback = function(event)
          local tabpage = event.data and event.data.tabpage
          if not tabpage then
            return
          end
          sync_sentinel_to_tabs()
          local codediff = require("codediff")
          codediff.set_keymap(tabpage, "n", "<Tab>", "<cmd>tabnext<CR>", {
            desc = "Next Neovim tab",
          })
          codediff.set_keymap(tabpage, "n", "<S-Tab>", "<cmd>tabprevious<CR>", {
            desc = "Previous Neovim tab",
          })
        end,
      })

      vim.api.nvim_create_autocmd("User", {
        pattern = "CodeDiffClose",
        callback = function()
          vim.schedule(function()
            if not find_codediff_tab() then
              remove_sentinel()
            end
          end)
        end,
      })
    end,
  },
  {
    "OXY2DEV/markview.nvim",
    lazy = false,
    opts = {
      preview = {
        -- Keep the render active in visual modes too, but yanks still copy
        -- the original markdown since rendering only uses extmarks.
        modes = { "n", "no", "c", "v", "V", "\22" },
      },
    },
  },
  {
    "Wansmer/treesj",
    keys = {
      "<space>m",
      "<space>j",
      "<space>sp",
    },
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    config = function()
      require("treesj").setup {}
    end,
  },
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {},
    keys = {
      {
        "mm",
        mode = { "n", "x", "o" },
        function()
          require("flash").jump()
        end,
        desc = "Flash",
      },
      {
        "<leader>v",
        mode = { "n" },
        function()
          require("flash").treesitter()
        end,
        desc = "Flash Treesitter",
      },
    },
  },
  {
    "folke/todo-comments.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-lua/plenary.nvim", "nvim-telescope/telescope.nvim" },
    opts = {
      signs = true, -- show icons in the sign column
      keywords = {
        TODO = { icon = " ", color = "info" },
        FIX = { icon = " ", color = "error" },
        HACK = { icon = " ", color = "warning" },
        NOTE = { icon = " ", color = "hint" },
      },
    },
    config = function(_, opts)
      require("todo-comments").setup(opts)

      -- telescope integration
      vim.keymap.set("n", "<leader>tt", "<cmd>TodoTelescope<CR>", { desc = "List TODOs in Telescope" })
      vim.keymap.set("n", "<leader>tq", "<cmd>TodoQuickFix<CR>", { desc = "QuickFix TODOs" })
    end,
  },
  --========== RUST ============
  {
    "rust-lang/rust.vim",
    ft = "rust",
    init = function()
      vim.g.rustfmt_autosave = 1
    end,
  },
  {
    "simrat39/rust-tools.nvim",
    ft = "rust",
    dependencies = "neovim/nvim-lspconfig",
    opts = function()
      return require "custom.configs.rust"
    end,
    config = function(_, opts)
      require("rust-tools").setup(opts)
    end,
  },
  {
    "windwp/nvim-ts-autotag",
    ft = {
      "javascript",
      "javascriptreact",
      "typescript",
      "typescriptreact",
    },
    config = function()
      require("nvim-ts-autotag").setup()
    end,
  },
  --============= Python ==============
  {
    "luk400/vim-jukit",
    lazy = true,
  },
  --============= Kubernetes ==============
  {
    "arjunmahishi/k8s.nvim",
    ft = {
      "yaml",
      "yml",
    },
    config = function()
      require("k8s").setup {
        kube_config_dir = "/tmp/kubeconfig",
      }
    end,
  },
  --======== AutoTag Completion ===========
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function()
      local opts = require "plugins.configs.treesitter"
      opts.ensure_installed = {
        "lua",
        "javascript",
        "typescript",
        "tsx",
        "go",
        "css",
        "rust",
      }
      return opts
    end,
  },
  {
    "folke/todo-comments.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = function()
      return require "custom.configs.todoconfig"
    end,
  },
  --======== GITHUB COPILOT =========
  -- {
  --   "github/copilot.vim",
  --   lazy = false,
  --   config = function() end,
  -- },
  -- {
  --   "CopilotC-Nvim/CopilotChat.nvim",
  --   lazy = false,
  --   dependencies = {
  --     { "github/copilot.vim" },
  --     { "nvim-lua/plenary.nvim", branch = "master" },
  --   },
  --   build = "make tiktoken",
  --   opts = {
  --     window = {
  --       layout = "vertical",
  --       width = 40,
  --     },
  --   },
  --   keys = {
  --     { "<leader>c", "<cmd>CopilotChatToggle<CR>", mode = "n", desc = "Open Copilot Chat" },
  --     { "<leader>ze", "<cmd>CopilotChatExplain<CR>", mode = "v", desc = "Explain Selected Code" },
  --     { "<leader>zr", "<cmd>CopilotChatReview<CR>", mode = "v", desc = "Review Selected Code" },
  --     { "<leader>zf", "<cmd>CopilotChatFix<CR>", mode = "v", desc = "Fix Code Issues" },
  --     { "<leader>zo", "<cmd>CopilotChatOptimize<CR>", mode = "v", desc = "Optimize Code" },
  --     { "<leader>zd", "<cmd>CopilotChatDocs<CR>", mode = "v", desc = "Generate Docs" },
  --     { "<leader>zt", "<cmd>CopilotChatTests<CR>", mode = "v", desc = "Generate Tests" },
  --     { "<leader>zm", "<cmd>CopilotChatCommit<CR>", mode = "n", desc = "Generate Commit Message" },
  --     { "<leader>zs", "<cmd>CopilotChatCommit<CR>", mode = "v", desc = "Generate Commit for Selection" },
  --   },
  -- },
  --=========== Debugger ===============
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "leoluz/nvim-dap-go",
      "mfussenegger/nvim-dap-python",
      "rcarriga/nvim-dap-ui",
      "theHamsta/nvim-dap-virtual-text",
      "nvim-neotest/nvim-nio",
      "williamboman/mason.nvim",
    },
    config = function()
      local dap = require "dap"
      local ui = require "dapui"

      require("dapui").setup()
      require("dap-go").setup()
      require("dap-python").setup("/usr/bin/python3", {
        adapter = "debugpy",
      })

      require("nvim-dap-virtual-text").setup {
        display_callback = function(variable)
          local name = string.lower(variable.name)
          local value = string.lower(variable.value)
          if name:match "secret" or name:match "api" or value:match "secret" or value:match "api" then
            return "*****"
          end

          if #variable.value > 25 then
            return " " .. string.sub(variable.value, 1, 15) .. "... "
          end

          return " " .. variable.value
        end,
      }

      dap.configurations.python = {
        {
          type = "python",
          request = "launch",
          name = "Launch file",
          program = "${file}",
          pythonPath = vim.fn.getcwd() .. "/.venv/bin/python",
          stopOnEntry = true,
          console = "integratedTerminal",
        },
      }

      dap.configurations.go = {
        {
          type = "go",
          name = "Debug",
          request = "launch",
          program = "${file}",
        },
      }

      dap.listeners.before.attach.dapui_config = function()
        ui.open()
      end
      dap.listeners.before.launch.dapui_config = function()
        ui.open()
      end
      dap.listeners.before.event_terminated.dapui_config = function()
        ui.close()
      end
      dap.listeners.before.event_exited.dapui_config = function()
        ui.close()
      end

      vim.fn.sign_define("DapBreakpoint", { text = "🔴", texthl = "DiagnosticError", linehl = "", numhl = "" })
      -- vim.fn.sign_define("DapLogPoint", { text = "◆", texthl = "DiagnosticInfo", linehl = "", numhl = "" })
      -- vim.fn.sign_define("DapStopped", { text = "→", texthl = "DiagnosticWarn", linehl = "", numhl = "" })
    end,
  },
}
return plugins
