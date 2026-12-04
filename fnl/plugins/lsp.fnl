(import-macros {: map!} :macros.keymap)

(local {: autoload : define} (require :nfnl.module))
(local core (autoload :nfnl.core))
(local str (autoload :nfnl.string))
(local nfs (autoload :nfnl.fs))
(local nvim (autoload :nfnl.nvim))
(local unpack (or _G.unpack table.unpack))

(local M (define :plugins.lsp))

(nvim.pack! [:neovim/nvim-lspconfig])

(local elixir-fts [:elixir :eelixir :heex :surface])
(local servers [:bashls
                :ccls
                :dartls
                :elixirls
                :expert
                :fennel_ls
                :gopls
                :lua_ls
                :nixd
                :pyright
                :ts_ls])

(fn mix-project? [root]
  (and root (nfs.exists? (nfs.join-path [root :mix.exs]))))

(local lua-runtime (vim.api.nvim_get_runtime_file "" true))

(local server-configs
       {:bashls {:settings {:bashIde {:shellcheckPath ""}}}
        :lua_ls {:settings {:Lua {:diagnostics {:globals [:vim]}
                                  :workspace {:library lua-runtime
                                              :checkThirdParty false}
                                  :telemetry {:enable false}}}}
        :expert {:cmd [:expert :--stdio]
                 :filetypes elixir-fts
                 :root_dir (fn [buf on-dir]
                             (let [root (nvim.project-root buf)]
                               (when (mix-project? root)
                                 (on-dir root))))}
        :elixirls {:cmd [:elixir-ls]
                   :filetypes elixir-fts
                   :root_dir (fn [buf on-dir]
                               (let [root (nvim.project-root buf)]
                                 (when (not (mix-project? root))
                                   (on-dir (or root (nvim.buf-dir buf))))))}})

(vim.diagnostic.config {:underline false
                        :signs false
                        :float {:border :rounded}})

(vim.diagnostic.enable true)

(->> (core.kv-pairs server-configs)
     (core.run! (fn [[name cfg]]
                  (vim.lsp.config name cfg))))

(core.run! vim.lsp.enable servers)

(fn item-key [it]
  (string.format "%s:%d:%d" (or it.filename it.bufnr) it.lnum it.col))

(fn on-def-list! [opts]
  (let [items (core.unique-by item-key opts.items)
        n (core.count items)]
    (when (> n 0)
      (vim.fn.setqflist [] " " (core.merge opts {: items}))
      (vim.api.nvim_command (if (> n 1) :copen :cfirst)))))

(fn lua-fn-loc [sym]
  (let [val (and (not (str.starts-with? sym :vim.fn.))
                 (vim.tbl_get _G (unpack (str.split sym "%."))))
        info (and (core.function? val) (debug.getinfo val :S))]
    (when (and info (= info.what :Lua))
      (let [src (str.replace info.source "^@" "")]
        [(if (str.starts-with? src "/")
             src
             (. (vim.api.nvim_get_runtime_file (.. :lua/ src :.lua) false) 1))
         info.linedefined]))))

(fn meta-loc [sym]
  (let [pat (-> sym
                (str.replace "^vim%.loop%." :uv.)
                (str.replace "^vim%.uv%." :uv.)
                (str.replace "^vim%.[bwg]?o%." :vim.o.)
                (str.replace "^vim%.opt[_%w]*%." :vim.o.)
                (str.replace "%." "\\.")
                (#(.. "^\\(function \\)\\?" $1 "\\s*[(=]")))
        files (core.concat (vim.api.nvim_get_runtime_file :lua/vim/_meta/*.lua
                                                          true)
                           (vim.api.nvim_get_runtime_file :lua/uv/_meta.lua
                                                          false))]
    (core.some #(let [i (vim.fn.match (vim.fn.readfile $1) pat)]
                  (when (>= i 0) [$1 (+ i 1)])) files)))

(fn vim-sym-at-cursor []
  (let [sym (nvim.text-at-cursor "[%w_%.]+")]
    (when (str.starts-with? sym :vim.) sym)))

(fn M.goto-def! []
  (let [sym (when (= vim.bo.filetype :fennel) (vim-sym-at-cursor))
        loc (when sym (or (lua-fn-loc sym) (meta-loc sym)))]
    (if loc
        (let [[file lnum] loc]
          (nvim.edit-file! file lnum))
        (vim.lsp.buf.definition {:on_list on-def-list!}))))

(fn M.jump-diag! [count]
  (when (vim.diagnostic.is_enabled {:bufnr 0})
    (vim.diagnostic.jump {: count})
    (vim.schedule #(vim.diagnostic.open_float {:scope :cursor}))))

(fn M.on-attach! [{: buf}]
  (map! {:buffer buf} [:n :gd M.goto-def! "Goto definition"]
        [:n :gr vim.lsp.buf.references :References]
        [:n :gI vim.lsp.buf.implementation "Goto implementation"]
        [:n :K vim.lsp.buf.hover "Hover docs"]
        [:n :<leader>cr vim.lsp.buf.rename "Rename symbol"]
        [:n "]d" #(M.jump-diag! 1) "Next diagnostic"]
        [:n "[d" #(M.jump-diag! -1) "Prev diagnostic"]
        [:n :<leader>ca vim.lsp.buf.code_action "Code action list"]))

(nvim.augroup! :lsp [[:LspAttach {:callback M.on-attach!}]])

M
