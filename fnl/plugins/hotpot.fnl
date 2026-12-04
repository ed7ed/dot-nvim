(import-macros {: map!} :macros.keymap)
(import-macros {: when-let} :nfnl.macros)

(local {: autoload : define} (require :nfnl.module))
(local core (autoload :nfnl.core))
(local str (autoload :nfnl.string))
(local nfs (autoload :nfnl.fs))
(local nvim (autoload :nfnl.nvim))
(local notify (autoload :nfnl.notify))
(local fennel (autoload :fennel))
(local hotpot (autoload :hotpot.api))

(local M (define :plugins.hotpot))

(local form-types (core.->set [:list
                               :table
                               :sequence
                               :hashfn_reader_macro
                               :quote_reader_macro
                               :quasi_quote_reader_macro]))

(local reader-parents
       (core.->set [:hashfn_reader_macro
                    :quote_reader_macro
                    :quasi_quote_reader_macro]))

(fn context-for [path]
  (or (when (nfs.supported-path? path)
        (hotpot.context path)) (hotpot.context)))

(fn reload-module! [path val]
  (when (core.table? val)
    (when-let [mod-name (nfs.fnl-path->module path)]
              (when-let [loaded (core.get package.loaded mod-name)]
                        (when (not= loaded val)
                          (core.merge! loaded val))))))

(fn format-results [res]
  (if (<= res.n 1)
      :nil
      (->> (fcollect [i 2 res.n]
             (fennel.view (. res i)))
           (str.join "\n"))))

(fn eval-source! [source path reload?]
  (when (not (str.blank? source))
    (when reload?
      (core.clear-table! fennel.macro-loaded))
    (let [ctx (context-for path)
          res (core.pack (ctx.eval source))]
      (if (. res 1)
          (do
            (when (and reload? (> res.n 1))
              (reload-module! path (. res res.n)))
            (notify.info (format-results res)))
          (notify.error (. res 2))))))

(fn form-node? [node]
  (let [t (node:type)]
    (or (. form-types t) (str.ends-with? t :_form))))

(fn reader-parent [node]
  (let [parent (node:parent)]
    (if (and parent (. reader-parents (parent:type)))
        (reader-parent parent)
        node)))

(fn current-form-node []
  (nvim.ts-tree 0 :fennel)
  (when-let [start (vim.treesitter.get_node {:bufnr 0})]
            (fn walk [node]
              (when (and node (not= (node:type) :program)
                         (not= (node:type) :comment))
                (if (form-node? node)
                    (reader-parent node)
                    (let [parent (node:parent)]
                      (if (and parent (= (parent:type) :program))
                          node
                          (walk parent)))))) (walk start)))

(fn M.eval-form! []
  (let [(ok? node) (pcall current-form-node)]
    (if (and ok? node)
        (eval-source! (vim.treesitter.get_node_text node 0) (nvim.buf-name)
                      false)
        (notify.warn "No Fennel form under cursor"))))

(fn M.eval-visual! []
  (let [source (nvim.with-cursor! nvim.visual-selection!)]
    (eval-source! source (nvim.buf-name) false)))

(fn M.eval-file! []
  (let [path (nvim.buf-name)]
    (if (or (str.blank? path) (not (nfs.exists? path)))
        (notify.warn "Buffer has no file on disk")
        (eval-source! (core.slurp path) path true))))

(fn M.eval-buffer! []
  (eval-source! (nvim.get-buf-content-as-string 0) (nvim.buf-name) true))

(fn M.setup-buffer! [{: buf}]
  (map! {:buffer buf :silent true}
        [:n :<leader>ee M.eval-form! "Eval fennel form"]
        [:v :<leader>ee M.eval-visual! "Eval fennel selection"]
        [:n :<leader>ef M.eval-file! "Eval fennel file"]
        [:n :<leader>eb M.eval-buffer! "Eval fennel buffer"]))

(nvim.augroup! :hotpot-eval
               [[:FileType {:pattern :fennel :callback M.setup-buffer!}]])

M
