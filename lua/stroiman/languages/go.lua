vim.cmd.packadd("gotest")
local group = vim.api.nvim_create_augroup("stroiman.languages.go", { clear = true })

local features = require("stroiman.features")
local formatters = require("stroiman.languages.formatters")

formatters.add_formatter("template", { "prettierd" })

local M = {}

local installer = require("stroiman.lsp.installer")
installer.ensure_installed({
  "gopls",
  "goimports",
  "golines",
  "templ",
})

-- For working with v8go - maybe extract to a separate configuration
installer.ensure_installed({
  "clangd",
  "clang-format",
})

-- Setup "gotest", an experimental plugin I'm working on that automatically
-- executes tests when you save a .go file.
if features.gotest_enabled then
  local ok, gotest = pcall(require, "gotest")
  M.gotest_loaded = ok

  if ok then
    M.gotest = gotest
    gotest.setup({
      aucommand_pattern = { "*.go", "*.cc", "*.h", "*.js" },
      output_window = {
        show = "auto",
      },
    })

    vim.api.nvim_create_autocmd("FileType", {
      group = group,
      pattern = "go",
      callback = function(event)
        local buf = event.buf
        print("Buffer", buf)
        vim.keymap.set("n", "<leader>gx", function()
          gotest.stop()
        end, { buf = buf })
        vim.keymap.set("n", "<leader>gs", function()
          gotest.start()
        end, { buf = buf })
        vim.keymap.set("n", "<leader>ts", function()
          gotest.show_output()
        end, { buf = buf })
        -- vim.keymap.set("n", "<leader>ts", ":Neotest summary<cr>", { buf = buf })
        -- vim.keymap.set("n", "<leader>to", ":Neotest output-panel<cr>", { buf = buf })
      end,
    })
  end
end

-- Configure go-specific projections:
local projections = require("stroiman.navigation.projectionist")

-- The .h/.cc files are for working with v8go. Maybe extract this to a
-- separate configuration
projections.add_projection("go.mod", {
  ["*.templ"] = {
    command = "templ",
    alternate = {
      "{}.go",
      "{}_templ.go",
      "internal/web/i18n/locales/en/{basename}.yaml",
    },
  },
  ["*_templ.go"] = {
    command = "templ_go",
    alternate = { "{}.templ" },
  },
  ["*.go"] = {
    command = "src",
    alternate = {
      "{}_test.go",
      "{}.templ",
    },
  },
  ["*_test.go"] = {
    command = "test",
    alternate = {
      "{}.go",
      "{}.h",
    },
  },
  ["*.h"] = {
    command = "h",
    alternate = {
      "{}.cc",
    },
  },
  ["*.cc"] = {
    command = "cc",
    alternate = {
      "{}.h",
      "{}.go",
    },
  },
  ["internal/web/i18n/locales/en/*.yaml"] = {
    command = "en",
    alternate = {
      "internal/web/i18n/locales/da/{}.yaml",
    },
  },
  ["internal/web/i18n/locales/da/*.yaml"] = {
    command = "da",
    alternate = {
      "internal/web/i18n/locales/en/{}.yaml",
    },
  },
})

vim.lsp.enable("gopls")
vim.lsp.enable("clangd")
vim.lsp.enable("templ")

vim.api.nvim_create_autocmd("BufWritePost", {
  group = group,
  pattern = "*.templ",
  callback = function(event)
    local dir = vim.fn.fnamemodify(event.file, ":p:h")
    local file = vim.fn.fnamemodify(event.file, ":t")
    -- print("Event", event.file, dir, event)
    local stdout = {}
    local stderr = {}
    local jobId = vim.fn.jobstart({ "go", "tool", "templ", "generate", "-f", file }, {
      cwd = dir,
      stderr_buffered = true,
      stdout_buffered = true,
      on_stdout = function(_, data)
        stdout = data
      end,
      on_stderr = function(_, data)
        stderr = data
      end,
      on_exit = function(_, exitcode)
        if exitcode > 0 then
          print(vim.inspect({
            "Templ error",
            exitcode = exitcode,
            stdout = stdout,
            stderr = stderr,
          }))
        end
      end,
    })
  end,
})

return M
