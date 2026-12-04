(import-macros {: map!} :macros.keymap)

(local {: autoload : define} (require :nfnl.module))
(local core (autoload :nfnl.core))
(local str (autoload :nfnl.string))
(local nvim (autoload :nfnl.nvim))

(local lint (autoload :lint))

(local M (define :plugins.lint))

(nvim.pack! [:mfussenegger/nvim-lint])

(fn parse-fennel-ls [output]
  (let [diags []]
    (each [_ line (ipairs (str.split output "\n"))]
      (let [(l c sev msg) (line:match "^[^:]+:([^:]+):([^:]+): (%a+): (.*)$")]
        (when msg
          (let [lnum (math.max 0 (- (or (tonumber l) 1) 1))
                col (math.max 0 (- (or (tonumber c) 1) 1))
                level (if (= sev :error)
                          vim.diagnostic.severity.ERROR
                          vim.diagnostic.severity.WARN)]
            (table.insert diags {: lnum
                                 : col
                                 :severity level
                                 :source :fennel-ls
                                 :message msg})))))
    diags))

(fn line-col-byte [buf lnum char-idx]
  (let [line (. (vim.api.nvim_buf_get_lines buf lnum (+ lnum 1) false) 1)
        idx (when line (vim.fn.byteidx line char-idx))]
    (if (and idx (>= idx 0)) idx char-idx)))

(fn parse-line-length [max-width output bufnr]
  (let [diags []]
    (each [_ line (ipairs (str.split output "\n"))]
      (let [(l len) (line:match "^(%d+):(%d+)$")]
        (when (and l len)
          (let [lnum (- (tonumber l) 1)
                col (line-col-byte bufnr lnum max-width)]
            (table.insert diags
                          {: lnum
                           : col
                           :severity vim.diagnostic.severity.WARN
                           :source :line-length
                           :message (string.format "Line exceeds %d chars (%s)"
                                                   max-width len)})))))
    diags))

(set lint.linters.zsh
     (core.merge lint.linters.zsh
                 {:stdin false :args [:--no-exec :--no-rcs :--no-globalrcs]}))

(set lint.linters.fennel_ls
     (fn []
       {:cmd :fennel-ls
        :args [:--lint "-"]
        :stdin true
        :ignore_exitcode true
        :stream :stdout
        :cwd (or (nvim.project-root 0) (vim.fn.getcwd))
        :parser parse-fennel-ls}))

(set lint.linters.line_length
     {:cmd :awk
      :args ["length > 80 { printf \"%d:%d\\n\", NR, length }"]
      :stdin true
      :ignore_exitcode true
      :stream :stdout
      :parser #(parse-line-length 80 $1 $2)})

(set lint.linters_by_ft
     {:sh [:shellcheck]
      :bash [:shellcheck]
      :zsh [:zsh]
      :fennel [:fennel_ls :line_length]})

(fn has-fennel-ls? [buf]
  (not (core.empty? (vim.lsp.get_clients {:bufnr buf :name :fennel_ls}))))

(fn linter-filter [buf saved?]
  (let [lsp? (has-fennel-ls? buf)]
    (fn [linter]
      (and (or saved? linter.stdin)
           (or (not lsp?) (not= linter.name :fennel_ls))))))

(fn M.lint! []
  (lint.try_lint nil {:filter (linter-filter 0 (nvim.buf-saved? 0))}))

(fn on-lint! [ev]
  (when (nvim.normal-buf? ev.buf)
    (let [saved? (nvim.buf-saved? ev.buf)
          opts {:ignore_errors true :filter (linter-filter ev.buf saved?)}]
      ;; Shellcheck reads saved files from disk; skip InsertLeave while modified
      ;; so diagnostics don't drift from unsaved edits.
      (when (or (not= ev.event :InsertLeave) (not vim.bo.modified) (not saved?))
        (lint.try_lint nil opts)))))

(nvim.augroup! :lint [[[:FileType :BufWritePost :InsertLeave]
                       {:callback on-lint!}]])

(map! [:n :<leader>cl M.lint! "Lint buffer"])

M
