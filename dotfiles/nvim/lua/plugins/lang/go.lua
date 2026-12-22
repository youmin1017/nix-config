---@type LazySpec
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        gopls = {
          ---@type lspconfig.settings.gopls
          settings = {
            gopls = {
              staticcheck = false,
            },
          },
        },
      },
    },
  },
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = {
      linters = {
        -- monorepo：從最近的 go.mod 目錄執行，而不是 nvim 的 cwd
        golangcilint = function()
          local linter = vim.deepcopy(require("lint.linters.golangcilint"))
          local root = vim.fs.root(0, "go.mod")
          if root then
            linter.cwd = root
            -- 內建設定在 nvim 的 cwd 找不到 go.mod 時只檢查單一檔案，這裡固定檢查整個 package
            linter.args[#linter.args] = function()
              return vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":p:h")
            end
          end
          return linter
        end,
      },
    },
  },
}
