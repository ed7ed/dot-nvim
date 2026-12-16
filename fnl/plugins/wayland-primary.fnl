;;; Sync active visual selection to wayland primary selection.

(import-macros {: autoload : define} :nfnl.macros)

(local nvim (autoload :nfnl.nvim))
(local str (autoload :nfnl.string))

(define M :plugins.wayland-primary)

(local visual-modes (.. "^[vV" (vim.keycode :<c-v>) "]"))
(local wayland-primary?
       (and (not (str.blank? vim.env.WAYLAND_DISPLAY))
            (= 1 (vim.fn.executable :wl-copy))))

(var synced-primary nil)

(fn sync-visual-primary! []
  (let [mode (vim.fn.mode)]
    (if (string.find mode visual-modes)
        (let [lines (vim.fn.getregion (vim.fn.getpos :v) (vim.fn.getpos ".")
                                      {:type mode})
              body (str.join "\n" lines)
              text (if (= mode :V) (.. body "\n") body)]
          (when (and (not (str.blank? text)) (not= text synced-primary))
            (set synced-primary text)
            (vim.system [:wl-copy :--primary]
                        {:stdin text :stdout false :stderr false})))
        (when synced-primary
          (set synced-primary nil)
          (vim.system [:wl-copy :--primary :--clear]
                      {:stdin false :stdout false :stderr false}))))
  nil)

(when wayland-primary?
  (nvim.augroup! :wayland-primary
                 [[:SafeState {:callback sync-visual-primary!}]
                  [:TextYankPost
                   {:callback #(do
                                 (when (= vim.v.event.operator :y)
                                   (set synced-primary nil))
                                 nil)}]]))

M
