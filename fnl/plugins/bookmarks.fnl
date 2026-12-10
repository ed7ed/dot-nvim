(import-macros {: map!} :macros.keymap)
(import-macros {: autoload : define : if-let} :nfnl.macros)

(local core (autoload :nfnl.core))
(local nfs (autoload :nfnl.fs))
(local nvim (autoload :nfnl.nvim))
(local notify (autoload :nfnl.notify))
(local bookmarks (autoload :bookmarks))
(local sign (autoload :bookmarks.sign))
(local service (autoload :bookmarks.domain.service))
(local picker-mod (autoload :bookmarks.picker.snacks.bookmark-picker))
(local tree (autoload :bookmarks.tree.operate))
(local snacks (autoload :snacks))

(define M :plugins.bookmarks)

(fn M.apply-highlights! []
  (nvim.set-highlights! {:BookmarksNvimSign {:link :DiagnosticSignWarn}}))

(fn format-bookmark [max-name {: text : file : pos}]
  (let [width (vim.fn.strdisplaywidth text)
        pad (string.rep " " (math.max 0 (- max-name width)))]
    [[text]
     {1 (string.format "%s │ %s:%d" pad (nfs.filename file) (. pos 1))
      2 :SnacksPickerComment
      :virtual true}]))

(fn delete-bookmark-action [callback opts]
  (fn [picker item]
    (when item
      (service.delete_node item.bookmark.id)
      (sign.safe_refresh_signs)
      (picker:close)
      (vim.schedule #(M.pick-bookmark! callback opts)))))

(fn M.pick-bookmark! [callback opts]
  (let [opts (or opts {})
        bms (or opts.bookmarks (service.get_all_bookmarks_of_active_list))
        max-name (->> bms
                      (core.reduce #(math.max $1 (length $2.name)) 15)
                      (math.min 40))]
    (snacks.picker {:title (or opts.prompt :Bookmarks)
                    :items (core.map #{:text $1.name
                                       :file $1.location.path
                                       :pos [$1.location.line $1.location.col]
                                       :bookmark $1}
                                     bms)
                    :preview :file
                    :format #(format-bookmark max-name $1)
                    :confirm (fn [picker item]
                               (picker:close)
                               (when item (callback item.bookmark)))
                    :actions {:delete_bookmark (delete-bookmark-action callback
                                                                       opts)}
                    :win {:input {:keys {:<C-d> {1 :delete_bookmark
                                                 :mode [:i :n]
                                                 :desc "Delete bookmark"}}}}})))

(fn M.delete-bookmark! []
  (if-let [bm (service.find_bookmark_by_location)]
          (do
            (service.remove_bookmark bm.id)
            (sign.safe_refresh_signs)
            (pcall tree.refresh))
          (notify.warn "No bookmark on current line")))

(nvim.pack! [:kkharji/sqlite.lua])

(when (pcall require :sqlite.defs)
  (nvim.pack! [:LintaoAmons/bookmarks.nvim])
  ;; Load plugin/bookmarks.lua first so it doesn't reset
  ;; vim.g.bookmarks_config after init.
  (vim.cmd "runtime! plugin/bookmarks.lua")
  (set sign.place_sign #(vim.fn.sign_place $1 :BookmarksNvim :BookmarksNvimSign
                                           $2 {:lnum $1}))
  (bookmarks.setup {:signs {:mark {:icon "󰎚" :color "" :line_bg ""}}
                    :picker {:picker_backend :snacks}})
  (service.set_active_list 0)
  (M.apply-highlights!)
  (nvim.augroup! :bookmarks [[:ColorScheme {:callback M.apply-highlights!}]])
  (set picker-mod.pick_bookmark M.pick-bookmark!)
  (map! [[:n :v] :<leader>oo [:cmd :BookmarksMark] "Toggle bookmark"]
        [[:n :v] :<leader>oa [:cmd :BookmarksGoto] "List all bookmarks"]
        [[:n :v] :<leader>od M.delete-bookmark! "Delete bookmark"]))

M
