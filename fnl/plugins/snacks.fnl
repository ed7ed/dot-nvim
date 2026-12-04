(import-macros {: map!} :macros.keymap)

(local {: autoload : define} (require :nfnl.module))
(local core (autoload :nfnl.core))
(local nvim (autoload :nfnl.nvim))
(local snacks (autoload :snacks))

(local M (define :plugins.snacks))

(nvim.pack! [:folke/snacks.nvim])

(local excludes [:.cache
                 :.ccls-cache
                 :.clj-kondo
                 :.cpcache
                 :.dart_tool
                 :.elixir_ls
                 :.expert
                 :.lsp
                 :_build
                 :build
                 :deps
                 :dist
                 :elm-stuff
                 :eln-cache
                 :elpaca
                 :node_modules
                 :vendor
                 :venv])

(local list-keys {:<a-p> :toggle_preview
                  :<c-d> :preview_scroll_down
                  :<c-u> :preview_scroll_up
                  :<f1> :toggle_help_list
                  :<f2> :toggle_maximize
                  :<c-c> :close
                  :<esc> :close})

(local input-keys (->> (core.merge list-keys {:<f1> :toggle_help_input})
                       (core.map-vals #{1 $1 :mode [:i :n]})))

(snacks.setup {:picker {:layouts {:default {:layout {:width 0.95 :height 0.9}}}
                        :ui_select true
                        :exclude excludes
                        :hidden true
                        :ignored true
                        :matcher {:ignorecase true :smartcase false}
                        :sources {:files {:hidden true :ignored true}
                                  :buffers {:current false}
                                  :grep {:exclude excludes
                                         :args [:--ignore-case]}
                                  :grep_buffers {:args [:--ignore-case]}
                                  :grep_word {:args [:--word-regexp
                                                     :--ignore-case]}}
                        :win {:input {:keys input-keys}
                              :list {:keys list-keys}}}})

(map! [:n :<leader>sb snacks.picker.lines "Search buffer lines"]
      [:n :<leader><space> snacks.picker.files "Find files"]
      [:n :<leader>fr snacks.picker.recent "Recent files (mru)"]
      [:n :<leader>/ snacks.picker.grep "Live grep workspace"]
      [:v :<leader>/ snacks.picker.grep_word "Grep visual selection"]
      [:v :<leader>sw snacks.picker.grep_word "Search word (visual)"]
      [:n :<leader>ss snacks.picker.lsp_symbols "Lsp document symbols"]
      [:n :<leader>sk snacks.picker.keymaps "Search keymaps"]
      [:n
       :<leader>xx
       snacks.picker.diagnostics_buffer
       "Lsp document diagnostics"]
      [:n :<leader>gf snacks.picker.git_log_file "Git buffer commits"]
      [:n :<leader>gs snacks.picker.git_status "Git status"]
      [:n :<leader>se snacks.picker.icons "Search emojis/icons"]
      [:n :<leader>fp snacks.picker.projects :Projects]
      [:n :<leader>gd snacks.picker.git_diff "Git diff (hunks)"]
      [:n "<leader>s\"" snacks.picker.registers :Registers]
      [:n "<leader>," snacks.picker.buffers "Find buffers"]
      [:n :<leader>ur snacks.picker.resume "Picker resume"])

M
