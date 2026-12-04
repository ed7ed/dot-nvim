(import-macros {: map!} :macros.keymap)

(local {: autoload : define} (require :nfnl.module))
(local nvim (autoload :nfnl.nvim))
(local smart-splits (autoload :smart-splits))

(local M (define :plugins.smart-splits))

(nvim.pack! [:adriankarlen/smart-splits-backend-herdr
             :smart-splits-nvim/backend-tmux
             :mrjones2014/smart-splits.nvim])

(smart-splits.setup {:mux {:backend [:smart-splits-backend-herdr
                                     :smart-splits-backend-tmux]
                           :warn_if_unusable false}})

(map! [:n :<c-h> smart-splits.move_cursor_left "Move to left split"]
      [:n :<c-j> smart-splits.move_cursor_down "Move to below split"]
      [:n :<c-k> smart-splits.move_cursor_up "Move to above split"]
      [:n :<c-l> smart-splits.move_cursor_right "Move to right split"]
      [:n :<a-s-h> smart-splits.resize_left "Resize split left"]
      [:n :<a-s-j> smart-splits.resize_down "Resize split down"]
      [:n :<a-s-k> smart-splits.resize_up "Resize split up"]
      [:n :<a-s-l> smart-splits.resize_right "Resize split right"])

M
