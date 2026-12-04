(import-macros {: map!} :macros.keymap)

(local {: autoload : define} (require :nfnl.module))
(local str (autoload :nfnl.string))
(local nfs (autoload :nfnl.fs))
(local nvim (autoload :nfnl.nvim))
(local notify (autoload :nfnl.notify))
(local zk (autoload :zk))
(local snacks (autoload :snacks))

(local M (define :plugins.zk))

(nvim.pack! [:zk-org/zk-nvim])

(zk.setup)

(fn M.grep-notebook! []
  (let [dir vim.env.ZK_NOTEBOOK_DIR]
    (if (and (not (str.blank? dir)) (nfs.directory? dir))
        (snacks.picker.grep {:cwd dir})
        (notify.warn "ZK_NOTEBOOK_DIR is not set or does not exist"))))

(fn M.on-markdown! [{: buf}]
  (map! {:buffer buf} [:n :<leader>ob [:cmd :ZkBacklinks] "Zk backlinks"]
        [:n :<leader>or [:cmd :ZkLinks] "Zk links"]
        [[:n :i] :<c-t> [:cmd :ZkInsertLink] "Zk insert link"]
        [:v :<c-t> ":ZkInsertLinkAtSelection<cr>" "Zk insert link selection"]))

(nvim.augroup! :zk [[:FileType {:pattern :markdown :callback M.on-markdown!}]])

(map! [:n :<leader>of [:cmd :ZkNotes] "Zk search notes"]
      [:n :<leader>ot [:cmd :ZkTags] "Zk search by tags"]
      [:n :<leader>ou [:cmd :ZkIndex] "Zk refresh index"]
      [:n :<leader>oc [:cmd :ZkNew] "Zk new note"]
      [:n :<leader>os M.grep-notebook! "Zk grep"])

M
