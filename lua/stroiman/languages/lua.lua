require("stroiman.plugins").setup(function()
  local group = vim.api.nvim_create_augroup("stroiman.languages.lua", { clear = true })
  local installer = require("stroiman.lsp.installer")

  installer.ensure_installed({
    "lua-language-server",
    "stylua",
  })

  vim.lsp.enable("lua_ls")
  vim.lsp.enable("vtsls")
  vim.lsp.enable("rust_analyzer")

  local minimal_init_names = { "minimal_init.lua", "minimal_init.vim" }
  -- Subdirectories that conventionally hold the minimal init; "" is the dir itself.
  local minimal_init_subdirs = { "", "tests", "test", "scripts" }

  --- Finds the minimal init closest to `file`: checks the file's directory, then
  --- each parent up to the git root (or the home dir if there is no git root).
  --- In each directory it also checks the conventional subdirectories, except the
  --- one it has just come from, as that was already checked.
  --- @return string | nil
  local function find_minimal_init(file, stop)
    local prev
    for dir in vim.fs.parents(file) do
      for _, subdir in ipairs(minimal_init_subdirs) do
        local candidate_dir = subdir == "" and dir or vim.fs.joinpath(dir, subdir)
        if candidate_dir ~= prev then
          for _, name in ipairs(minimal_init_names) do
            local init = vim.fs.joinpath(candidate_dir, name)
            if vim.uv.fs_stat(init) then
              return init
            end
          end
        end
      end
      if dir == stop then
        return nil
      end
      prev = dir
    end
    return nil
  end

  --- Runs the spec file in `buf` with plenary. Uses the nearest minimal init if
  --- there is one; otherwise behaves like :PlenaryBustedFile.
  --- Note: with a minimal init, only files named *_spec.lua are run.
  local function run_plenary_file(buf)
    local harness = require("plenary.test_harness")
    local file = vim.api.nvim_buf_get_name(buf)
    local stop = vim.fs.root(buf, ".git") or vim.fs.normalize("~")
    local init = find_minimal_init(file, stop)
    if init then
      harness.test_directory(file, { minimal_init = init })
    else
      harness.test_file(file)
    end
  end

  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "lua",
    callback = function(event)
      local buf = event.buf
      vim.keymap.set("n", "<leader>tt", function()
        run_plenary_file(buf)
      end, {
        buffer = buf,
      })

      vim.keymap.set("n", "<leader>ts", ":Neotest summary<cr>", { buf = buf })
      vim.keymap.set("n", "<leader>to", ":Neotest output-panel<cr>", { buf = buf })
    end,
  })
end)
