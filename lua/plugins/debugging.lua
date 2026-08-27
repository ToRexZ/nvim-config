return {
  "mfussenegger/nvim-dap",
  dependencies = {
    "rcarriga/nvim-dap-ui",
    "nvim-neotest/nvim-nio",
    "stevearc/overseer.nvim",
    "theHamsta/nvim-dap-virtual-text",
  },
  keys = {
    { "<leader>dc", function() require("dap").continue() end, desc = "Continue" },

    -- Brekapoints
    { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle breakpoint" },
    { "<leader>dB", function() require("dap").set_breakpoint(vim.fn.input("Condition: ")) end, desc = "Conditional breakpoint" },
    { "<leader>dL", function() require("dap").set_breakpoint(nil, nil, vim.fn.input("Log: ")) end, desc = "Logpoint" },

    { "<leader>du", function() require("dapui").toggle() end, desc = "DAP UI toggle" },
    { "<leader>ds", function() require("dap").run_last() end, desc = "Start / run last" },
    { "<leader>dq", function() require("config.remote-dap").stop_session() end, desc = "Stop session" },
    { "<leader>dr", function() require("config.remote-dap").start_remote_robot_debug() end, desc = "DAP remote robot debug" },
    { "<leader>dR", function() require("config.remote-dap").restart_last_remote_robot_debug() end, desc = "Restart remote debug" },
    { "<leader>dt", function() require("dap").terminate() vim.defer_fn(function() require("config.remote-dap").build_package() end, 300) end, desc = "Build package" },

    -- { "<leader>dh", function() require("dap.ui.widgets").hover() end, desc = "Hover inspect" },
    -- { "<leader>dp", function() require("dap.ui.widgets").preview() end, desc = "Preview" },

    { "<leader>de", function() require("dapui").eval() end, desc = "Evaluate under cursor" },
    { "<leader>de", function() require("dapui").eval() end, mode = "v", desc = "Evaluate selection" },
    { "<leader>dE", function() require("dapui").eval() require("dapui").eval() end, desc = "Evaluate under cursor and focus float" },

    { "<leader>dC", function() require("dap").run_to_cursor() end, desc = "Run to cursor" },
    { "<leader>di", function() require("dap").repl.open() end, desc = "Open DAP REPL" },
    { "<leader>dx", function() require("dap").close() end, desc = "Close session" },
    { "<leader>dS", function() require("config.remote-dap").select_session() end, desc = "Select session" },

    -- Widgets
    { "<leader>dw", function() local widgets = require("dap.ui.widgets") widgets.hover() end, desc = "DAP hover widget" },
    { "<leader>df", function() local widgets = require("dap.ui.widgets") widgets.centered_float(widgets.frames) end, desc = "DAP frames float" },
    { "<leader>dv", function() local widgets = require("dap.ui.widgets") widgets.centered_float(widgets.scopes) end, desc = "DAP scopes float" },

    -- Stepping
    { "<leader>dh", function() require("dap").step_out() end, desc = "Step out" },
    { "<leader>dj", function() require("dap").step_over() end, desc = "Step over" },
    { "<leader>dk", function() require("dap").step_into() end, desc = "Step into" },
    { "<leader>dl", function() require("dap").continue() end, desc = "Continue" },
  },

  config = function()
    local dap = require("dap")
    local dapui = require("dapui")
    local overseer = require("overseer")
    local virtual_text = require("nvim-dap-virtual-text")

    dapui.setup()
    virtual_text.setup({
      enabled = true,                        -- enable this plugin (the default)
      enabled_commands = true,               -- create commands DapVirtualTextEnable, DapVirtualTextDisable, DapVirtualTextToggle, (DapVirtualTextForceRefresh for refreshing when debug adapter did not notify its termination)
      highlight_changed_variables = true,    -- highlight changed values with NvimDapVirtualTextChanged, else always NvimDapVirtualText
      highlight_new_as_changed = false,      -- highlight new variables in the same way as changed variables (if highlight_changed_variables)
      show_stop_reason = true,               -- show stop reason when stopped for exceptions
      commented = false,                     -- prefix virtual text with comment string
      only_first_definition = false,          -- only show virtual text at first definition (if there are multiple)
      all_references = true,                -- show virtual text on all all references of the variable (not only definitions)
      clear_on_continue = false,             -- clear virtual text on "continue" (might cause flickering when stepping)
      --- A callback that determines how a variable is displayed or whether it should be omitted
      --- @param variable Variable https://microsoft.github.io/debug-adapter-protocol/specification#Types_Variable
      --- @param buf number
      --- @param stackframe dap.StackFrame https://microsoft.github.io/debug-adapter-protocol/specification#Types_StackFrame
      --- @param node userdata tree-sitter node identified as variable definition of reference (see `:h tsnode`)
      --- @param options nvim_dap_virtual_text_options Current options for nvim-dap-virtual-text
      --- @return string|nil A text how the virtual text should be displayed or nil, if this variable shouldn't be displayed
      display_callback = function(variable, buf, stackframe, node, options)
      -- by default, strip out new line characters
        if options.virt_text_pos == 'inline' then
          return ' = ' .. variable.value:gsub("%s+", " ")
        else
          return variable.name .. ' = ' .. variable.value:gsub("%s+", " ")
        end
      end,
      -- position of virtual text, see `:h nvim_buf_set_extmark()`, default tries to inline the virtual text. Use 'eol' to set to end of line
      virt_text_pos = vim.fn.has 'nvim-0.10' == 1 and 'inline' or 'eol',

      -- experimental features:
      all_frames = false,                    -- show virtual text for all stack frames not only current. Only works for debugpy on my machine.
      virt_lines = false,                    -- show virtual lines instead of virtual text (will flicker!)
      virt_text_win_col = nil                -- position the virtual text at a fixed window column (starting from the first text column) ,
                                            -- e.g. 80 to position at column 80, see `:h nvim_buf_set_extmark()`
  })

    dap.listeners.after.event_initialized["dapui_autoopen"] = function()
      dapui.open()

      vim.schedule(function()
        overseer.close()
      end)
    end

    dap.listeners.before.event_terminated["dapui_autoclose"] = function()
      dapui.close()
    end

    dap.listeners.before.event_exited["dapui_autoclose"] = function()
      dapui.close()
    end

    dap.listeners.before.disconnect["dapui_autoclose"] = function()
      dapui.close()
    end

    local opendebugad7 = vim.fn.exepath("OpenDebugAD7")

    if opendebugad7 ~= "" then
      dap.adapters.cppdbg = {
        id = "cppdbg",
        type = "executable",
        command = opendebugad7,
      }
    else
      vim.notify("cppdbg adapter (OpenDebugAD7) not found", vim.log.levels.ERROR)
    end

    if overseer.enable_dap then
      overseer.enable_dap()
    end

    package.loaded["config.remote_dap"] = nil
  end,
}
