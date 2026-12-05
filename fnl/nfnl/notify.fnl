;;; Neovim notification helpers.

(local {: autoload : define} (require :nfnl.module))
(local core (autoload :nfnl.core))

(local M (define :nfnl.notify))

(fn notify [level ...]
  "Format arguments with `core.str` and display a neovim notification at
  `level`.
  [Olical/nfnl]"
  (vim.notify (core.str ...) level {}))

(fn M.debug [...]
  "Display a debug-level notification.
  [Olical/nfnl]"
  (notify vim.log.levels.DEBUG ...))

(fn M.error [...]
  "Display an error-level notification.
  [Olical/nfnl]"
  (notify vim.log.levels.ERROR ...))

(fn M.info [...]
  "Display an info-level notification.
  [Olical/nfnl]"
  (notify vim.log.levels.INFO ...))

(fn M.trace [...]
  "Display a trace-level notification.
  [Olical/nfnl]"
  (notify vim.log.levels.TRACE ...))

(fn M.warn [...]
  "Display a warn-level notification.
  [Olical/nfnl]"
  (notify vim.log.levels.WARN ...))

M
