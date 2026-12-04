(import-macros {: map!} :macros.keymap)

(local {: autoload : define} (require :nfnl.module))
(local nvim (autoload :nfnl.nvim))
(local notify (autoload :nfnl.notify))
(local conform (autoload :conform))

(local M (define :plugins.conform))

(nvim.pack! [:stevearc/conform.nvim])

(fn format-on-save [bufnr]
  (when (not (or vim.g.disable_autoformat (. vim.b bufnr :disable_autoformat)
                 (string.match (nvim.buf-name bufnr) :/node_modules/)))
    {:lsp_format :fallback}))

(conform.setup {:default_format_opts {:timeout_ms 3000
                                      :async false
                                      :quiet false
                                      :lsp_format :fallback}
                :formatters_by_ft {:fennel [:fnlfmt]
                                   :go [:goimports :gopls]
                                   :javascript [:prettier]
                                   :json [:prettier]
                                   :lua [:stylua]
                                   :make [:bake]
                                   :nix [:nixfmt]
                                   :sh [:shfmt]}
                :formatters {:injected {:options {:ignore_errors true}}
                             :shfmt {:append_args [:-i :2]}}
                :format_on_save format-on-save})

(fn M.toggle-autoformat! []
  (set vim.g.disable_autoformat (not vim.g.disable_autoformat))
  (notify.info "Format on save is " (not vim.g.disable_autoformat)))

(map! [:n :<leader>uf M.toggle-autoformat! "Toggle format on save"])

M
