(import-macros {: map!} :macros.keymap)
(import-macros {: autoload : define} :nfnl.macros)

(local snacks (autoload :snacks))

(define M :plugins.zen-mode)

(local zen-opts {:toggles {}
                 :win {:width #(math.max (. vim.bo $1.buf :textwidth) 80)
                       :zindex 50
                       :backdrop {:transparent false
                                  :win {:wo {:winhighlight "Normal:Normal"}}}
                       :wo {:number false
                            :relativenumber false
                            :signcolumn :no
                            :foldcolumn :0
                            :statuscolumn ""
                            :colorcolumn ""
                            :wrap true
                            :fillchars "eob: ,fold:.,vert: "}}})

(fn M.toggle! []
  (snacks.zen zen-opts))

(vim.api.nvim_create_user_command :ZenModeToggle M.toggle! {})
(map! [:n :<leader>uz [:cmd :ZenModeToggle] "Toggle zen mode"])

M
