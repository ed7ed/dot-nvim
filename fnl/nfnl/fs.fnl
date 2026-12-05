;;; Filesystem and path helpers.

(local {: autoload : define} (require :nfnl.module))
(local core (autoload :nfnl.core))
(local str (autoload :nfnl.string))
(local vim _G.vim)
(local jit _G.jit)
(local uv (or vim.uv vim.loop))

(local M (define :nfnl.fs))

(fn M.basename [path]
  "Return parent directory of `path` (`:h`).
  [Olical/nfnl]"
  (when path
    (vim.fn.fnamemodify path ":h")))

(fn M.filename [path]
  "Return final path component of `path` (`:t`).
  [Olical/nfnl]"
  (when path
    (vim.fn.fnamemodify path ":t")))

(fn M.file-name-root [path]
  "Return `path` without its file extension (`:r`).
  [Olical/nfnl]"
  (when path
    (vim.fn.fnamemodify path ":r")))

(fn M.full-path [path]
  "Expand `path` to a full path (`:p`).
  [Olical/nfnl]"
  (when path
    (vim.fn.fnamemodify path ":p")))

(fn M.mkdirp [dir]
  "Create directory `dir` and any missing parent directories.
  [Olical/nfnl]"
  (when dir
    (vim.fn.mkdir dir :p)))

(fn M.replace-extension [path ext]
  "Replace the extension of `path` with `ext`.
  [Olical/nfnl]"
  (when path
    (.. (M.file-name-root path) "." ext)))

(fn M.read-first-line [path]
  "Read and return the first line of file `path`, or nil.
  [Olical/nfnl]"
  (let [f (io.open path :r)]
    (when (and f (not (core.string? f)))
      (let [line (f:read :*line)]
        (f:close)
        line))))

(fn M.absolute-path [path]
  "Return normalized absolute path for `path`.
  [Olical/nfnl]"
  (vim.fs.normalize (vim.fn.fnamemodify path ":p")))

(fn M.absglob [dir expr]
  "Return absolute paths matching glob `expr` inside `dir`.
  [Olical/nfnl]"
  (vim.fn.globpath dir expr true true))

(fn M.relglob [dir expr]
  "Return paths relative to `dir` matching glob `expr`.
  [Olical/nfnl]"
  (let [dir-len (+ 2 (string.len dir))]
    (core.map #(string.sub $1 dir-len) (M.absglob dir expr))))

(fn M.glob-dir-newer? [a-dir b-dir expr b-dir-path-fn]
  "Return true if any matching file in `a-dir` is newer than its target in
  `b-dir`.
   [Olical/nfnl]"
  (var newer? false)
  (each [_ path (ipairs (M.relglob a-dir expr))]
    (when (> (vim.fn.getftime (.. a-dir path))
             (vim.fn.getftime (.. b-dir (b-dir-path-fn path))))
      (set newer? true)))
  newer?)

(fn M.path-sep []
  "Return the os path separator (`/` or `\\`).
  [Olical/nfnl]"
  (let [os (string.lower jit.os)]
    (if (or (= :linux os) (= :osx os) (= :bsd os)
            (and (= 1 (vim.fn.exists :+shellslash)) vim.o.shellslash))
        "/"
        "\\\\")))

(fn M.findfile [name path]
  "Search `path` for file `name` and return its full path, or nil.
  [Olical/nfnl]"
  (let [res (vim.fn.findfile name path)]
    (when (not (core.empty? res))
      (M.full-path res))))

(fn M.split-path [path]
  "Split `path` on the os path separator.
  [Olical/nfnl]"
  (str.split path (M.path-sep)))

(fn M.join-path [parts]
  "Join path `parts` with the os path separator.
  [Olical/nfnl]"
  (str.join (M.path-sep) (core.concat parts)))

(fn M.replace-dirs [path from to]
  "Replace directory segments matching `from` with `to` in `path`.
  [Olical/nfnl]"
  (-> (M.split-path path)
      (->> (core.map #(if (= from $1) to $1)))
      (M.join-path)))

(fn M.fnl-path->lua-path [fnl-path]
  "Convert a `.fnl` source path under `fnl/` to its `.lua` path under `lua/`.
  [Olical/nfnl]"
  (-> (M.replace-extension fnl-path :lua)
      (M.replace-dirs :fnl :lua)))

(fn M.glob-matches? [dir expr path]
  "Return non-nil if `path` matches glob `expr` inside `dir`.
  [Olical/nfnl]"
  (let [regex (vim.regex (vim.fn.glob2regpat (M.join-path [dir expr])))]
    (regex:match_str path)))

(fn stat-type [path]
  (when path
    (-?> (uv.fs_stat path) (. :type))))

(fn M.exists? [path]
  "Return true if `path` exists on disk.
  [Olical/nfnl]"
  (not= nil (stat-type path)))

(fn M.supported-path? [path]
  "Return true if `path` is a non-empty path without a uri scheme.
  [Olical/nfnl]"
  (and (core.string? path) (not= path "") (not (path:find "^[%w-]+:/"))))

(fn M.directory? [path]
  "Return true if `path` exists and is a directory."
  (= :directory (stat-type path)))

(fn M.fnl-path->module [path]
  "Convert a fennel source `path` under `fnl/` into a dotted module name."
  (when (not (str.blank? path))
    (let [parts (-> path M.file-name-root M.split-path)
          below (->> parts (core.drop-while #(not= $1 :fnl)) core.rest)
          mod-parts (if (= :init (core.last below))
                        (core.butlast below)
                        below)]
      (when (not (core.empty? mod-parts))
        (str.join "." mod-parts)))))

(fn M.watch-file! [path callback]
  "Watch `path` for changes via libuv and invoke `(callback path)` on the main
  loop."
  (let [watcher (uv.new_fs_event)
        dir (M.basename path)
        target (M.filename path)]
    (when (and watcher dir target)
      ;; Watch the parent directory so atomic write-and-rename updates still
      ;; trigger.
      (uv.fs_event_start watcher dir {}
                         (fn [err filename]
                           (when (and (not err) (= filename target))
                             (vim.schedule #(callback path)))))
      watcher)))

M
