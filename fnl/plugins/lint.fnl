(local {: autoload : define} (require :nfnl.module))
(local core (autoload :nfnl.core))
(local str (autoload :nfnl.string))
(local nvim (autoload :nfnl.nvim))

(local lint (autoload :lint))

(local M (define :plugins.lint))

(nvim.pack! [:mfussenegger/nvim-lint])

(local fennel-ls-severities
       {:error vim.diagnostic.severity.ERROR
        :warning vim.diagnostic.severity.WARN
        :info vim.diagnostic.severity.INFO
        :hint vim.diagnostic.severity.HINT})

(fn has-fennel-ls? [buf]
  (not (core.empty? (vim.lsp.get_clients {:bufnr buf :name :fennel_ls}))))

(fn parse-line [line]
  (let [(l c sev msg) (line:match "^.-:([%d?]+):([%d?]+): ([%a?]+): (.*)$")]
    (when msg
      {:lnum (math.max 0 (- (or (tonumber l) 1) 1))
       :col (math.max 0 (or (tonumber c) 0))
       :severity (or (. fennel-ls-severities sev) vim.diagnostic.severity.WARN)
       :source :fennel-ls
       :message msg})))

(fn parse-fennel-ls [output bufnr]
  (if (and bufnr (has-fennel-ls? bufnr))
      []
      (core.reduce (fn [acc line]
                     (let [diag (parse-line line)]
                       (if diag (core.concat acc [diag]) acc)))
                   [] (str.split output "\n"))))

(set lint.linters.zsh
     (core.merge lint.linters.zsh
                 {:stdin false :args [:--no-exec :--no-rcs :--no-globalrcs]}))

(set lint.linters.fennel_ls
     (fn []
       (let [saved? (nvim.buf-saved? 0)]
         {:cmd :fennel-ls
          :args [:--lint (if saved? (nvim.buf-name 0) "-")]
          :stdin (not saved?)
          :append_fname false
          :ignore_exitcode true
          :stream :stdout
          :cwd (or (nvim.project-root 0) (vim.fn.getcwd))
          :parser parse-fennel-ls})))

(set lint.linters_by_ft {:sh [:shellcheck]
                         :bash [:shellcheck]
                         :zsh [:zsh]
                         :fennel [:fennel_ls]})

(fn linter-filter [buf saved?]
  (let [lsp? (has-fennel-ls? buf)]
    (fn [linter]
      (and (or saved? linter.stdin)
           (or (not lsp?) (not= linter.name :fennel_ls))))))

(fn on-lsp-attach! [{: buf : data}]
  (let [client (and data data.client_id
                    (vim.lsp.get_client_by_id data.client_id))]
    (when (and client (= client.name :fennel_ls))
      (vim.diagnostic.reset (lint.get_namespace :fennel_ls) buf))))

(fn on-lint! [ev]
  (when (nvim.normal-buf? ev.buf)
    (let [saved? (nvim.buf-saved? ev.buf)
          opts {:ignore_errors true :filter (linter-filter ev.buf saved?)}]
      ;; Linters reading saved files from disk should skip InsertLeave while
      ;; modified so diagnostics don't drift from unsaved edits.
      (when (or (not= ev.event :InsertLeave) (not vim.bo.modified) (not saved?))
        (lint.try_lint nil opts)))))

(nvim.augroup! :lint
               [[[:FileType :BufWritePost :InsertLeave] {:callback on-lint!}]
                [:LspAttach {:callback on-lsp-attach!}]])

M
