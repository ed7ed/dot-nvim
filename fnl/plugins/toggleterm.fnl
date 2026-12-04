(import-macros {: map!} :macros.keymap)

(local {: autoload : define} (require :nfnl.module))
(local nvim (autoload :nfnl.nvim))
(local toggleterm (autoload :toggleterm))

(local M (define :plugins.toggleterm))

(nvim.pack! [:akinsho/toggleterm.nvim])

(toggleterm.setup {:highlights {:FloatBorder {:link :Function}
                                :Normal {:link :Normal}
                                :NormalFloat {:link :Normal}}
                   :shell (if (nvim.executable? :zsh) :zsh :bash)
                   :size 15})

(map! [[:n :t] :<c-_> toggleterm.toggle "Toggle terminal"]
      [[:n :t] :<c-/> toggleterm.toggle "Toggle terminal"]
      [[:n :t]
       :<a-/>
       #(toggleterm.toggle nil nil (nvim.buf-dir))
       "Toggle terminal in buffer directory"])

M
