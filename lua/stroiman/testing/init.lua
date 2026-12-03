local plugins = require("stroiman.plugins")

plugins.setup(function()
  plugins.load("nvim-nio")
  plugins.load("neotest")
  plugins.load("neotest-plenary")

  require("neotest").setup({
    adapters = {
      require("neotest-plenary"),
    },
  })

  vim.g.stroiman_neovim_setup = true
end)
