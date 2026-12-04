(import-macros {: map!} :macros.keymap)

(local {: autoload : define} (require :nfnl.module))
(local nvim (autoload :nfnl.nvim))
(local oil (autoload :oil))

(local M (define :plugins.oil))

(nvim.pack! [:stevearc/oil.nvim])

(oil.setup {:default_file_explorer true :view_options {:show_hidden true}})

(nvim.augroup! :oil
               [[:FileType {:pattern :oil :callback nvim.bind-close-keys!}]])

(map! [:n "-" oil.open "Oil file explorer"])

M
