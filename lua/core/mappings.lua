-- n, v, i, t = mode names
local M = {}

M.general = {
  i = {
    -- go to  beginning and end
    ["<C-b>"] = { "<ESC>^i", "Beginning of line" },
    ["<C-e>"] = { "<End>", "End of line" },

    -- Setup Ctrl D and Ctrl U with center
    ["<C-d>"] = { "<C-d>zz", "Move down, centered" },
    ["<C-u>"] = { "<C-u>zz", "Move up, centered" },

    -- navigate within insert mode
    ["<C-h>"] = { "<Left>", "Move left" },
    ["<C-l>"] = { "<Right>", "Move right" },
    ["<C-j>"] = { "<Down>", "Move down" },
    ["<C-k>"] = { "<Up>", "Move up" },

    -- Insert ? for Right + Shift + /
    ["<S-Up>"] = { "?", "Insert ?" },

    -- Insert tab space at the beginning of the line
    ["<C-]>"] = { "<Home><Tab><End>", "Insert tab at beginning of line" },
  },

  n = {
    -- debugger
    -- ["<C-b>"] = {
    --   function()
    --     require("dap").toggle_breakpoint()
    --   end,
    --   "Toggle Breakpoint",
    -- },
    -- ["<leader>n"] = {
    --   function()
    --     require("dap").run_to_cursor()
    --   end,
    --   "Run to cursor in debugger",
    -- },
    -- ["<space>?"] = {
    --   function()
    --     require("dapui").eval(nil, { enter = true })
    --   end,
    --   "Eval expression",
    -- },
    -- ["<F1>"] = {
    --   function()
    --     require("dap").continue()
    --   end,
    --   "Continue",
    -- },
    -- ["<F2>"] = {
    --   function()
    --     require("dap").step_into()
    --   end,
    --   "Step into",
    -- },
    -- ["<F3>"] = {
    --   function()
    --     require("dap").step_over()
    --   end,
    --   "Step over",
    -- },
    -- ["<F4>"] = {
    --   function()
    --     require("dap").step_out()
    --   end,
    --   "Step out",
    -- },
    -- ["<F5>"] = {
    --   function()
    --     require("dap").step_back()
    --   end,
    --   "Step back",
    -- },
    -- ["<F12>"] = {
    --   function()
    --     require("dap").restart()
    --   end,
    --   "Restart",
    -- },

    -- navigation
    -- ["<M-->"] = {
    --   function()
    --     require("custom.navigation").back()
    --   end,
    -- },
    -- ["<M-=>"] = {
    --   function()
    --     require("custom.navigation").forward()
    --   end,
    -- },

    -- edit instances of word
    ["<leader>r"] = {
      function()
        local old_word = vim.fn.input "replace: "
        local new_word = vim.fn.input "with: "
        if old_word ~= "" and new_word ~= "" then
          vim.cmd(string.format(".,$s/%s/%s/gc", old_word, new_word))
        else
          print "replacement canceled."
        end
      end,
      "selective replace in file with confirmation",
    },
    ["<leader>rm"] = {
      function()
        local old_word = vim.fn.input "replace: "
        local new_word = vim.fn.input "with: "
        if old_word ~= "" and new_word ~= "" then
          vim.cmd(string.format("%%s/%s/%s/g", old_word, new_word))
        else
          print "replacement all canceled."
        end
      end,
      "selective replace in whole file (no confirmation)",
    },

    -- shortcut for system.out.println()
    ["<leader>p"] = {
      function()
        local current_line = vim.fn.getline "."
        local current_indent = current_line:match "^%s*" or ""

        if current_line:match "%s" then
          vim.api.nvim_put({ current_indent .. "system.out.println();" }, "l", true, true)
          vim.cmd "normal! k"
        else
          vim.api.nvim_set_current_line(current_indent .. "system.out.println();")
        end

        local current_row, _ = unpack(vim.api.nvim_win_get_cursor(0))
        vim.api.nvim_win_set_cursor(0, { current_row, #current_indent + 19 })
        vim.cmd "startinsert"
      end,
      "insert system.out.println() and enter insert mode",
    },

    -- window resize
    ["}"] = { ":vertical resize +5<CR>", "Increase current window width", silent = true },
    ["{"] = { ":vertical resize -5<CR>", "Decrease current window width", silent = true },

    -- backspace - back a word
    ["<bs>"] = { "b", "move one word back" },

    ["<esc>"] = { "<cmd> noh <cr>", "clear highlights" },
    -- switch between windows
    ["<c-h>"] = { "<c-w>h", "window left" },
    ["<c-l>"] = { "<c-w>l", "window right" },
    ["<c-j>"] = { "<c-w>j", "window down" },
    ["<c-k>"] = { "<c-w>k", "window up" },

    -- save
    ["<c-s>"] = { "<cmd> w <cr>", "save file" },

    -- Copy all
    ["<C-c>"] = { "<cmd> %y+ <CR>", "Copy whole file" },

    -- Select all
    ["<C-a>"] = { "ggVG", "Select all" },

    -- line numbers
    ["<leader>rn"] = { "<cmd> set rnu! <CR>", "Toggle relative number" },

    -- Visual Block mode
    ["<leader>z"] = { "<C-v>", "Visual Block mode" },

    -- Insert tab space at the beginning of the line
    ["<C-]>"] = { "^I<Tab><Esc>", "Insert tab at beginning of line" },

    -- Insert tab space at the beginning of the line
    ["<C-p>"] = { "<Home>d4l<Esc>w", "Insert tab at beginning of line" },

    -- Allow moving the cursor through wrapped lines with j, k, <Up> and <Down>
    -- http://www.reddit.com/r/vim/comments/2k4cbr/problem_with_gj_and_gk/
    -- empty mode is same as using <cmd> :map
    -- also don't use g[j|k] when in operator pending mode, so it doesn't alter d, y or c behaviour
    ["j"] = { 'v:count || mode(1)[0:1] == "no" ? "j" : "gj"', "Move down", opts = { expr = true } },
    ["k"] = { 'v:count || mode(1)[0:1] == "no" ? "k" : "gk"', "Move up", opts = { expr = true } },
    ["<Up>"] = { 'v:count || mode(1)[0:1] == "no" ? "k" : "gk"', "Move up", opts = { expr = true } },
    ["<Down>"] = { 'v:count || mode(1)[0:1] == "no" ? "j" : "gj"', "Move down", opts = { expr = true } },

    -- new buffer
    ["<leader>b"] = { "<cmd> enew <CR>", "New buffer" },
    ["<leader>ch"] = { "<cmd> NvCheatsheet <CR>", "Mapping cheatsheet" },

    ["<leader>fm"] = {
      function()
        vim.lsp.buf.format { async = true }
      end,
      "LSP formatting",
    },
  },

  t = {
    ["<C-x>"] = { vim.api.nvim_replace_termcodes("<C-\\><C-N>", true, true, true), "Escape terminal mode" },
  },

  v = {
    -- Selective Replacement
    ["<leader>r"] = {
      function()
        -- Get the selected text from the visual mode
        vim.cmd 'noautocmd normal! "vy' -- Yank selected text to register v
        local old_word = vim.fn.getreg "v"
        local new_word = vim.fn.input "Replace selection with: "

        -- Ensure the selected text and replacement are both valid
        if old_word ~= "" and new_word ~= "" then
          vim.cmd(string.format("'<,'>s/\\V%s/%s/gc", vim.fn.escape(old_word, "\\"), new_word))
        else
          print "Replacement canceled."
        end
      end,
      "Replace selected text with confirmation",
    },

    ["<leader>rm"] = {
      function()
        -- Get the selected text from the visual mode
        vim.cmd 'noautocmd normal! "vy' -- Yank selected text to register v
        local old_word = vim.fn.getreg "v"
        local new_word = vim.fn.input "Replace selection with: "

        -- Ensure the selected text and replacement are both valid
        if old_word ~= "" and new_word ~= "" then
          vim.cmd(string.format("'<,'>s/\\V%s/%s/g", vim.fn.escape(old_word, "\\"), new_word))
        else
          print "Replacement all canceled."
        end
      end,
      "Replace selected text without confirmation",
    },

    ["<Up>"] = { 'v:count || mode(1)[0:1] == "no" ? "k" : "gk"', "Move up", opts = { expr = true } },
    ["<Down>"] = { 'v:count || mode(1)[0:1] == "no" ? "j" : "gj"', "Move down", opts = { expr = true } },
    ["<"] = { "<gv", "Indent line" },
    [">"] = { ">gv", "Indent line" },
  },

  x = {
    ["j"] = { 'v:count || mode(1)[0:1] == "no" ? "j" : "gj"', "Move down", opts = { expr = true } },
    ["k"] = { 'v:count || mode(1)[0:1] == "no" ? "k" : "gk"', "Move up", opts = { expr = true } },
    -- Don't copy the replaced text after pasting in visual mode
    -- https://vim.fandom.com/wiki/Replace_a_word_with_yanked_text#Alternative_mapping_for_paste
    ["p"] = { 'p:let @+=@0<CR>:let @"=@0<CR>', "Dont copy replaced text", opts = { silent = true } },
  },
}

M.tabufline = {
  plugin = true,

  n = {
    -- cycle through buffers
    ["<tab>"] = {
      function()
        require("nvchad.tabufline").tabuflineNext()
      end,
      "Goto next buffer",
    },

    ["<S-tab>"] = {
      function()
        require("nvchad.tabufline").tabuflinePrev()
      end,
      "Goto prev buffer",
    },

    -- close buffer + hide terminal buffer
    ["<leader>x"] = {
      function()
        require("nvchad.tabufline").close_buffer()
      end,
      "Close buffer",
    },
  },
}

M.comment = {
  plugin = true,

  -- toggle comment in both modes
  n = {
    ["<leader>/"] = {
      function()
        require("Comment.api").toggle.linewise.current()
      end,
      "Toggle comment",
    },
  },

  v = {
    ["<leader>/"] = {
      "<ESC><cmd>lua require('Comment.api').toggle.linewise(vim.fn.visualmode())<CR>",
      "Toggle comment",
    },
  },
}

M.lspconfig = {
  plugin = true,

  -- See `<cmd> :help vim.lsp.*` for documentation on any of the below functions

  n = {
    -- ["gD"] = {
    --   function()
    --     require("custom.navigation").record()
    --     vim.lsp.buf.declaration()
    --   end,
    --   "LSP declaration",
    -- },
    --
    -- ["gd"] = {
    --   function()
    --     require("custom.navigation").record()
    --     vim.lsp.buf.definition()
    --   end,
    --   "LSP definition",
    -- },
    --
    -- ["gr"] = {
    --   function()
    --     require("custom.navigation").record()
    --     vim.lsp.buf.references()
    --   end,
    --   "LSP references",
    -- },
    --
    -- ["gi"] = {
    --   function()
    --     require("custom.navigation").record()
    --     vim.lsp.buf.implementation()
    --   end,
    --   "LSP implementation",
    -- },

    ["K"] = {
      function()
        vim.lsp.buf.hover()
      end,
      "LSP hover",
    },
    ["<leader>ls"] = {
      function()
        vim.lsp.buf.signature_help()
      end,
      "LSP signature help",
    },

    ["<leader>ld"] = {
      function()
        vim.lsp.buf.type_definition()
      end,
      "LSP definition type",
    },

    ["<leader>ra"] = {
      function()
        require("nvchad.renamer").open()
      end,
      "LSP rename",
    },

    ["<leader>ca"] = {
      function()
        vim.lsp.buf.code_action()
      end,
      "LSP code action",
    },

    ["<leader>lf"] = {
      function()
        vim.diagnostic.open_float { border = "rounded" }
      end,
      "Floating diagnostic",
    },

    ["[d"] = {
      function()
        vim.diagnostic.goto_prev { float = { border = "rounded" } }
      end,
      "Goto prev",
    },

    ["]d"] = {
      function()
        vim.diagnostic.goto_next { float = { border = "rounded" } }
      end,
      "Goto next",
    },

    ["<leader>q"] = {
      function()
        vim.diagnostic.setloclist()
      end,
      "Diagnostic setloclist",
    },

    ["<leader>wa"] = {
      function()
        vim.lsp.buf.add_workspace_folder()
      end,
      "Add workspace folder",
    },

    ["<leader>wr"] = {
      function()
        vim.lsp.buf.remove_workspace_folder()
      end,
      "Remove workspace folder",
    },

    ["<leader>wl"] = {
      function()
        print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
      end,
      "List workspace folders",
    },
  },

  v = {
    ["<leader>ca"] = {
      function()
        vim.lsp.buf.code_action()
      end,
      "LSP code action",
    },
  },
}

M.nvimtree = {
  plugin = true,

  n = {
    -- toggle
    ["<C-n>"] = { "<cmd> NvimTreeToggle <CR>", "Toggle nvimtree" },

    -- focus
    ["<leader>e"] = { "<cmd> NvimTreeFocus <CR>", "Focus nvimtree" },
  },
}

M.telescope = {
  plugin = true,

  n = {
    -- find
    ["<leader>ff"] = { "<cmd> Telescope find_files <CR>", "Find files" },
    ["<leader>fa"] = { "<cmd> Telescope find_files follow=true no_ignore=true hidden=true <CR>", "Find all" },
    ["<leader>fg"] = { "<cmd> Telescope live_grep <CR>", "Live grep" },
    ["<leader>fd"] = { "<cmd> Telescope lsp_dynamic_workspace_symbols <CR>", "Live grep" },
    ["<leader>fb"] = { "<cmd> Telescope buffers <CR>", "Find buffers" },
    ["<leader>fh"] = { "<cmd> Telescope help_tags <CR>", "Help page" },
    ["<leader>fo"] = { "<cmd> Telescope oldfiles <CR>", "Find oldfiles" },
    ["<leader>fz"] = { "<cmd> Telescope current_buffer_fuzzy_find <CR>", "Find in current buffer" },

    -- telescope git
    ["<leader>cm"] = { "<cmd> Telescope git_commits <CR>", "Git commits" },
    ["<leader>gt"] = { "<cmd> Telescope git_status <CR>", "Git status" },
    ["<leader>gc"] = { "<cmd> Telescope git_branches <CR>", "Git branches" },

    -- pick a hidden term
    ["<leader>pt"] = { "<cmd> Telescope terms <CR>", "Pick hidden term" },

    -- theme switcher
    ["<leader>th"] = { "<cmd> Telescope themes <CR>", "Nvchad themes" },

    ["<leader>ma"] = { "<cmd> Telescope marks <CR>", "telescope bookmarks" },
  },
}

M.nvterm = {
  plugin = true,

  t = {
    -- toggle in terminal mode
    ["<A-i>"] = {
      function()
        require("nvterm.terminal").toggle "float"
      end,
      "Toggle floating term",
    },

    ["<A-h>"] = {
      function()
        require("nvterm.terminal").toggle "horizontal"
      end,
      "Toggle horizontal term",
    },

    ["<A-v>"] = {
      function()
        require("nvterm.terminal").toggle "vertical"
      end,
      "Toggle vertical term",
    },
  },

  n = {
    -- toggle in normal mode
    ["<A-i>"] = {
      function()
        require("nvterm.terminal").toggle "float"
      end,
      "Toggle floating term",
    },

    ["<A-h>"] = {
      function()
        require("nvterm.terminal").toggle "horizontal"
      end,
      "Toggle horizontal term",
    },

    ["<A-v>"] = {
      function()
        require("nvterm.terminal").toggle "vertical"
      end,
      "Toggle vertical term",
    },

    -- new
    ["<leader>h"] = {
      function()
        require("nvterm.terminal").new "horizontal"
      end,
      "New horizontal term",
    },

    ["<leader>v"] = {
      function()
        require("nvterm.terminal").new "vertical"
      end,
      "New vertical term",
    },
  },
}

M.whichkey = {
  plugin = true,

  n = {
    ["<leader>wK"] = {
      function()
        vim.cmd "WhichKey"
      end,
      "Which-key all keymaps",
    },
    ["<leader>wk"] = {
      function()
        local input = vim.fn.input "WhichKey: "
        vim.cmd("WhichKey " .. input)
      end,
      "Which-key query lookup",
    },
  },
}

M.blankline = {
  plugin = true,

  n = {
    ["<leader>cc"] = {
      function()
        local ok, start =
          require("indent_blankline.utils").get_current_context(vim.g.indent_blankline_context_patterns, vim.g.indent_blankline_use_treesitter_scope)

        if ok then
          vim.api.nvim_win_set_cursor(vim.api.nvim_get_current_win(), { start, 0 })
          vim.cmd [[normal! _]]
        end
      end,

      "Jump to current context",
    },
  },
}

M.gitsigns = {
  plugin = true,

  n = {
    -- Navigation through hunks
    ["]c"] = {
      function()
        if vim.wo.diff then
          return "]c"
        end
        vim.schedule(function()
          require("gitsigns").next_hunk()
        end)
        return "<Ignore>"
      end,
      "Jump to next hunk",
      opts = { expr = true },
    },

    ["[c"] = {
      function()
        if vim.wo.diff then
          return "[c"
        end
        vim.schedule(function()
          require("gitsigns").prev_hunk()
        end)
        return "<Ignore>"
      end,
      "Jump to prev hunk",
      opts = { expr = true },
    },

    -- Actions
    ["<leader>gh"] = {
      function()
        require("gitsigns").stage_hunk()
      end,
      "Stage hunk",
    },

    ["<leader>ga"] = {
      function()
        require("gitsigns").stage_buffer()
      end,
      "Stage buffer",
    },

    ["<leader>rh"] = {
      function()
        require("gitsigns").reset_hunk()
      end,
      "Reset hunk",
    },

    ["<leader>ph"] = {
      function()
        require("gitsigns").preview_hunk()
      end,
      "Preview hunk",
    },

    ["<leader>gb"] = {
      function()
        package.loaded.gitsigns.blame_line()
      end,
      "Blame line",
    },

    ["<leader>td"] = {
      function()
        require("gitsigns").toggle_deleted()
      end,
      "Toggle deleted",
    },
  },
}

return M
