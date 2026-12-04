(import-macros {: map!} :macros.keymap)

(local {: autoload : define} (require :nfnl.module))
(local str (autoload :nfnl.string))
(local nvim (autoload :nfnl.nvim))
(local gs (autoload :gitsigns))

(local M (define :plugins.gitsigns))

(nvim.pack! [:lewis6991/gitsigns.nvim])

(gs.setup {:on_attach #(not (str.ends-with? (nvim.buf-name $1) :.gpg))})

(fn M.close-diff! [buf]
  (nvim.close-wins! #(-> $1 vim.api.nvim_win_get_buf nvim.buf-name
                         (str.starts-with? "gitsigns://")))
  (vim.cmd :diffoff!)
  (pcall vim.keymap.del :n :q {:buffer buf}))

(fn M.open-diff! []
  (gs.diffthis)
  (let [buf (vim.api.nvim_get_current_buf)]
    (map! {:buffer buf} [:n :q #(M.close-diff! buf) "Close git diff"])))

(nvim.augroup! :gitsigns
               [[:FileType
                 {:pattern :gitsigns-blame :callback nvim.bind-close-keys!}]])

(map! [:n "[x" gs.prev_hunk "Previous hunk"] [:n "]x" gs.next_hunk "Next hunk"]
      [:n :<leader>gu gs.reset_hunk "Reset hunk"]
      [:n :<leader>gp gs.preview_hunk "Preview hunk"]
      [:n :<leader>gb gs.blame "Git blame line"]
      [:n :<leader>gD M.open-diff! "Git diff panel"])

M
