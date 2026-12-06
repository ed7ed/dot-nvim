(import-macros {: map!} :macros.keymap)
(import-macros {: autoload : define} :nfnl.macros)

(local nvim (autoload :nfnl.nvim))
(local mdkite (autoload :mdkite))

(define M :plugins.mdkite)

(nvim.pack! [:selimacerbas/kitehost.nvim :selimacerbas/mdkite.nvim])

(mdkite.setup {:browser :wm-browserapp
               :default_theme :dark
               :instance_mode :takeover
               :open_browser true
               :port 0})

(nvim.augroup! :mdkite
               [[:FileType
                 {:pattern [:markdown :mermaid]
                  :callback #(map! {:buffer true}
                                   [:n
                                    :<leader>ow
                                    [:cmd "MdKite start"]
                                    "Show markdown preview"]
                                   [:n
                                    :<leader>or
                                    [:cmd "MdKite refresh"]
                                    "Refresh markdown preview"]
                                   [:n
                                    :<leader>oq
                                    [:cmd "MdKite stop"]
                                    "Stop markdown preview"])}]])

M
