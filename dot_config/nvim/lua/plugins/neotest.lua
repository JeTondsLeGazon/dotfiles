-- Shared table: neotest-python holds a reference to this, so mutating it
-- before a debug run changes what debugpy receives.
local dap_args = { justMyCode = true, stopAllThreadsOnSuspend = false }

return {
  {
    "nvim-neotest/neotest",
    dependencies = {
      "nvim-neotest/neotest-python",
      "nvim-treesitter/nvim-treesitter",
    },
    keys = {
      {
        "<leader>dT",
        function()
          require("neotest").run.run({ strategy = "dap" })
        end,
        desc = "Debug nearest test",
      },
    },
    opts = {
      quickfix = {
        open = false,
      },
      adapters = {
        ["neotest-python"] = {
          dap = dap_args,
          runner = "pytest",
          python = function(root)
            local ok, venv_selector = pcall(require, "venv-selector")
            if ok then
              local py = venv_selector.python()
              if py and py ~= "" then
                return py
              end
            end
            if vim.env.VIRTUAL_ENV then
              return vim.fs.joinpath(vim.env.VIRTUAL_ENV, "bin", "python")
            end
            return require("neotest-python.base").get_python_command(root)
          end,
        },
      },
    },
  },
}
