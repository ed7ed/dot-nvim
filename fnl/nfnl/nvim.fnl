;;; Neovim editor, buffer, window, and process helpers.

(import-macros {: map!} :macros.keymap)
(import-macros {: when-let} :nfnl.macros)

(local {: autoload : define} (require :nfnl.module))
(local core (autoload :nfnl.core))
(local str (autoload :nfnl.string))
(local nfs (autoload :nfnl.fs))
(local notify (autoload :nfnl.notify))

(local M (define :nfnl.nvim))

(set M.root-markers [:.git
                     :flsproject.fnl
                     :mix.exs
                     :go.mod
                     :package.json
                     :Makefile
                     :pubspec.yaml])

(fn M.get-buf-content-as-string [buf]
  "Return all lines of `buf` (defaulting to current buffer) joined with
  newlines.
  [Olical/nfnl]"
  (or (str.join "\n" (vim.api.nvim_buf_get_lines (or buf 0) 0 -1 false)) ""))

(fn gh [spec]
  (if (and (core.string? spec) (not (spec:match "^https?://")))
      (.. "https://github.com/" spec)
      spec))

(fn M.pack! [specs]
  "Install plugins via `vim.pack.add`, expanding `owner/repo` shorthands to
  github urls."
  (->> specs (core.map gh) vim.pack.add))

(fn M.augroup! [name specs]
  "Create/clear augroup `config-<name>` and register `[event opts]` autocmd
  specs."
  (let [group (vim.api.nvim_create_augroup (.. :config- name) {:clear true})]
    (core.run! (fn [[ev opts]]
                 (vim.api.nvim_create_autocmd ev (core.merge opts {: group})))
               specs)))

(fn M.buf-name [buf]
  "Return the buffer name for `buf` (defaulting to current buffer)."
  (vim.api.nvim_buf_get_name (or buf 0)))

(fn M.buf-path [buf]
  "Return the file path of `buf` (defaulting to current buffer) if it is a
  supported non-uri path."
  (let [path (M.buf-name buf)]
    (when (nfs.supported-path? path)
      path)))

(fn M.buf-dir [buf]
  "Return the parent directory of `buf` (defaulting to current buffer) if it has
  a supported path."
  (when-let [path (M.buf-path buf)] (nfs.basename path)))

(fn M.buf-saved? [buf]
  "Return true if `buf` (defaulting to current buffer) points to a readable file
  on disk."
  (= (vim.fn.filereadable (M.buf-name buf)) 1))

(fn M.normal-buf? [buf]
  "Return true if `buf` (defaulting to current buffer) is valid and has an empty
  `buftype`."
  (let [b (or buf 0)]
    (and (vim.api.nvim_buf_is_valid b) (= (. vim.bo b :buftype) ""))))

(fn M.replace-termcodes [s]
  "Replace vim keycodes in `s` with internal terminal codes."
  (vim.api.nvim_replace_termcodes s true false true))

(fn M.feedkeys! [keys mode]
  "Send `keys` to neovim's input stream after replacing termcodes."
  (vim.api.nvim_feedkeys (M.replace-termcodes keys) (or mode :n) false))

(fn M.with-cursor! [f]
  "Call `f` and restore the current window cursor position afterward, returning
  `f`'s result."
  (let [pos (vim.api.nvim_win_get_cursor 0)
        res (f)]
    (vim.api.nvim_win_set_cursor 0 pos)
    res))

(fn M.with-view! [f]
  "Call `f` and restore the current window view afterward, returning `f`'s
  result."
  (let [view (vim.fn.winsaveview)
        res (f)]
    (vim.fn.winrestview view)
    res))

(fn M.visual-selection! []
  "Return the active visual selection text joined by newlines and exit visual
   mode."
  (let [text (->> (vim.fn.getregion (vim.fn.getpos :v) (vim.fn.getpos ".")
                                    {:type (vim.fn.mode)})
                  (str.join "\n"))]
    (M.feedkeys! :<esc>)
    text))

(fn M.confirm? [msg]
  "Prompt with a yes/no dialog (defaulting to no) and return true when
  confirmed."
  (= 1 (vim.fn.confirm msg "&Yes\n&No" 2)))

(fn M.edit-file! [path lnum col]
  "Open `path` in the current window and optionally jump to 1-based `lnum` and
  0-based `col`."
  (when lnum
    (vim.cmd "normal! m'"))
  (vim.cmd.edit (vim.fn.fnameescape path))
  (when lnum
    (vim.api.nvim_win_set_cursor 0 [lnum (or col 0)])))

(fn M.text-at-cursor [pat]
  "Return the contiguous substring around the cursor matching lua
  character-class `pat`."
  (let [p (or pat "[%w_]+")
        line (vim.api.nvim_get_current_line)
        col (+ (. (vim.api.nvim_win_get_cursor 0) 2) 1)]
    (.. (or (: (line:sub 1 col) :match (.. p "$")) "")
        (or (: (line:sub (+ col 1)) :match (.. "^" p)) ""))))

(fn M.close-window! []
  "Close the current window, falling back to deleting the buffer if it is the
  last window."
  (when (not (pcall vim.cmd :close))
    (pcall vim.cmd :bdelete)))

(fn M.bind-close-keys! [target]
  "Bind `q` and `<c-c>` in normal mode to close the window for buffer or autocmd
  event `target`."
  (let [buf (if (core.table? target) target.buf (or target true))]
    (map! {:buffer buf} [:n :q M.close-window! "Close window"]
          [:n :<c-c> M.close-window! "Close window"])))

(fn M.close-wins! [pred]
  "Force-close all windows for which `(pred win)` returns truthy."
  (->> (vim.api.nvim_list_wins)
       (core.filter pred)
       (core.run! #(pcall vim.api.nvim_win_close $1 true))))

(fn M.delete-other-bufs! []
  "Delete all listed valid buffers except the current buffer."
  (let [cur (vim.api.nvim_get_current_buf)]
    (->> (vim.api.nvim_list_bufs)
         (core.filter #(and (not= $1 cur) (vim.api.nvim_buf_is_valid $1)
                            (. vim.bo $1 :buflisted)))
         (core.run! #(vim.api.nvim_buf_delete $1 {})))))

(fn M.toggle-qf! []
  "Toggle the quickfix window open or closed."
  (->> (vim.fn.getwininfo)
       (core.some #(= $1.quickfix 1))
       (#(if $1 :cclose :copen))
       vim.cmd))

(fn M.trim-trailing-ws! []
  "Strip trailing whitespace in the current buffer while preserving the window
  view."
  (M.with-view! #(vim.cmd "keeppatterns %s/\\s\\+$//e")))

(fn M.set-highlights! [groups]
  "Apply a table mapping highlight group names to `nvim_set_hl` option tables in
  namespace 0."
  (each [group opts (pairs groups)]
    (vim.api.nvim_set_hl 0 group opts)))

(fn M.update-hl! [group f opts]
  "Apply `f` to the non-linked highlight table for `group` and write it back."
  (let [hl (vim.api.nvim_get_hl 0 (core.merge {:name group :link false} opts))]
    (when (or (not= (core.get opts :create) false) (next hl))
      (vim.api.nvim_set_hl 0 group (f hl)))))

(fn M.executable? [cmd]
  "Return true if the executable for command `cmd` is available on path."
  (= 1 (vim.fn.executable (core.first (str.split cmd "%s+")))))

(fn warn-on-exit [cmd]
  (vim.schedule_wrap (fn [res]
                       (when (not= res.code 0)
                         (let [err (if (str.blank? res.stderr)
                                       (.. "Command failed: " (core.first cmd))
                                       (vim.trim res.stderr))]
                           (notify.warn err))))))

(fn M.system! [cmd opts]
  "Run `cmd` asynchronously via `vim.system`, notifying via `notify.warn` on
  failure."
  (let [detach? (and opts opts.detach)
        sys-opts (core.merge (if detach?
                                 {:stdin false :stdout false :stderr false}
                                 {:text true})
                             opts)
        (ok? err) (pcall vim.system cmd sys-opts (warn-on-exit cmd))]
    (when (not ok?)
      (notify.warn err))))

(fn M.project-root [buf]
  "Resolve the project root directory for `buf` using root markers, cwd, and lsp
  clients."
  (let [home (vim.uv.os_homedir)
        cwd (vim.fn.getcwd)
        found (or (vim.fs.root buf M.root-markers) "")
        root (if (and (not= cwd found) (str.starts-with? cwd found)) cwd found)
        resolved (if (= root home)
                     (or (->> (vim.lsp.get_clients {:bufnr buf})
                              (core.some #(when (and $1.root_dir
                                                     (not= $1.root_dir home))
                                            $1.root_dir)))
                         root)
                     root)]
    (and (not= resolved "") resolved)))

(fn M.ts-tree [buf lang full?]
  "Safely parse `buf` (defaulting to current buffer) for `lang`, returning the
  first treesitter tree."
  (let [(ok? parser) (pcall vim.treesitter.get_parser (or buf 0) lang)
        trees (when (and ok? parser)
                (if full?
                    (parser:parse false)
                    (parser:parse)))]
    (core.first trees)))

(fn M.ts-find-ancestor [node pred]
  "Walk `node` and its treesitter parents upward, returning the first node
  matching `pred`."
  (when node
    (if (pred node)
        node
        (M.ts-find-ancestor (node:parent) pred))))

M
