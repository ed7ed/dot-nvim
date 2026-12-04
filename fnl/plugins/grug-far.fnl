(import-macros {: map!} :macros.keymap)

(local {: autoload : define} (require :nfnl.module))
(local nvim (autoload :nfnl.nvim))
(local grug-far (autoload :grug-far))

(local M (define :plugins.grug-far))

(nvim.pack! [:MagicDuck/grug-far.nvim])

(grug-far.setup {:windowCreationCommand "tab split"})

(nvim.augroup! :grug-far
               [[:FileType
                 {:pattern :grug-far
                  :callback #(map! {:buffer true}
                                   [:n
                                    :q
                                    #(: (grug-far.get_instance 0) :close)
                                    "Close grug-far"])}]])

(map! [:n :<leader>sr grug-far.open "Grug-far search & replace"]
      [:v
       :<leader>sr
       grug-far.with_visual_selection
       "Grug-far search selection"])

M
