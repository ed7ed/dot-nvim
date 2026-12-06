(import-macros {: map!} :macros.keymap)
(import-macros {: autoload : define} :nfnl.macros)

(local nvim (autoload :nfnl.nvim))
(local oil (autoload :oil))

(define M :plugins.oil)

(nvim.pack! [:stevearc/oil.nvim])

(oil.setup {:default_file_explorer true :view_options {:show_hidden true}})

(nvim.augroup! :oil
               [[:FileType {:pattern :oil :callback nvim.bind-close-keys!}]])

(map! [:n "-" oil.open "Oil file explorer"])

M
