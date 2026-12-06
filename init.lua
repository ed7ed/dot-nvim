vim.loader.enable()

vim.pack.add({
  {
    src = "https://github.com/rktjmp/hotpot.nvim",
    version = vim.version.range("^2.0.0"),
  },
})

rawset(table, "nvim", true)
require("hotpot")
require("core")
