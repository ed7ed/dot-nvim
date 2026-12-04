(import-macros {: map!} :macros.keymap)

(local {: autoload : define} (require :nfnl.module))
(local core (autoload :nfnl.core))
(local str (autoload :nfnl.string))
(local nfs (autoload :nfnl.fs))
(local nvim (autoload :nfnl.nvim))
(local notify (autoload :nfnl.notify))

(local M (define :plugins.elixir))

(local rules [["(.*)/test/(.*)_test%.exs$" "%1/lib/%2.ex"]
              ["(.*)/lib/(.*)%.ex$" "%1/test/%2_test.exs"]])

(fn M.counterpart [path]
  (core.some (fn [[pat target]]
               (let [(out n) (path:gsub pat target)]
                 (when (> n 0) out))) rules))

(fn ensure-target! [target]
  (or (nfs.exists? target) (when (nvim.confirm? (.. "Create " target "?"))
                             (nfs.mkdirp (nfs.basename target))
                             true)))

(fn M.switch-counterpart! []
  (let [path (nvim.buf-name)
        target (when (not (str.blank? path)) (M.counterpart path))]
    (if (str.blank? path)
        (notify.error "Buffer has no file name")
        (not target)
        (notify.warn "Could not determine counterpart Elixir file")
        (ensure-target! target)
        (nvim.edit-file! target))))

(nvim.augroup! :elixir
               [[:FileType
                 {:pattern :elixir
                  :callback #(map! {:buffer true}
                                   [:n
                                    :<leader>ct
                                    M.switch-counterpart!
                                    "Switch source or test"])}]])

M
