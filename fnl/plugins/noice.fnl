(import-macros {: map!} :macros.keymap)

(local {: autoload : define} (require :nfnl.module))
(local nvim (autoload :nfnl.nvim))
(local noice (autoload :noice))

(local M (define :plugins.noice))

(nvim.pack! [:MunifTanjim/nui.nvim :folke/noice.nvim])

(noice.setup {:presets {:lsp_doc_border true}
              :cmdline {:format {:search_down {:view :cmdline}
                                 :search_up {:view :cmdline}}}
              :messages {:view_search false}})

(map! [:n :<leader>sm [:cmd "Noice all"] "Notification messages"])

M
