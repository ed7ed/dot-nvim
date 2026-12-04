(import-macros {: map!} :macros.keymap)

(local {: autoload : define} (require :nfnl.module))
(local nvim (autoload :nfnl.nvim))
(local mc (autoload :multicursor-nvim))

(local M (define :plugins.multicursor))

(nvim.pack! [:jake-stewart/multicursor.nvim])

(mc.setup)

(fn M.esc-action! []
  (if (not (mc.cursorsEnabled))
      (mc.enableCursors)
      (mc.clearCursors)))

(fn M.cancel-cursors! []
  (mc.clearCursors)
  (when (not= (vim.fn.mode) :n)
    (nvim.feedkeys! :<esc>)))

(mc.addKeymapLayer (fn [layer-set]
                     (layer-set :n :<esc> M.esc-action!
                                {:desc "Enable or clear cursors"})
                     (layer-set [:n :x] :<c-c> M.cancel-cursors!
                                {:desc "Cancel cursors"})))

(local highlights
       {:MultiCursorCursor {:reverse true}
        :MultiCursorVisual {:link :Visual}
        :MultiCursorSign {:link :SignColumn}
        :MultiCursorMatchPreview {:link :Search}
        :MultiCursorDisabledCursor {:link :Search}
        :MultiCursorDisabledVisual {:link :Visual}
        :MultiCursorDisabledSign {:link :SignColumn}})

(fn M.apply-highlights! []
  (nvim.set-highlights! highlights))

(M.apply-highlights!)

(nvim.augroup! :multicursor [[:ColorScheme {:callback M.apply-highlights!}]])

(map! [[:n :x] :<leader>mm mc.toggleCursor "Toggle cursor"]
      [[:n :x] :<leader>mn #(mc.matchAddCursor 1) "Mark next match"]
      [[:n :x] :<leader>mp #(mc.matchAddCursor -1) "Mark previous match"])

M
