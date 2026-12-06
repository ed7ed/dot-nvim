;;; Neovim notification helpers.

(import-macros {: autoload : define} :nfnl.macros)

(local core (autoload :nfnl.core))

(define M :nfnl.notify)

(fn notify [level ...]
  "Format arguments with `core.str` and display a neovim notification at
  `level`."
  (vim.notify (core.str ...) level {}))

(fn M.debug [...]
  "Display a debug-level notification."
  (notify vim.log.levels.DEBUG ...))

(fn M.error [...]
  "Display an error-level notification."
  (notify vim.log.levels.ERROR ...))

(fn M.info [...]
  "Display an info-level notification."
  (notify vim.log.levels.INFO ...))

(fn M.trace [...]
  "Display a trace-level notification."
  (notify vim.log.levels.TRACE ...))

(fn M.warn [...]
  "Display a warn-level notification."
  (notify vim.log.levels.WARN ...))

M
