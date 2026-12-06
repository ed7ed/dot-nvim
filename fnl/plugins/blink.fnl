(import-macros {: autoload : define : if-let} :nfnl.macros)

(local core (autoload :nfnl.core))
(local str (autoload :nfnl.string))
(local nvim (autoload :nfnl.nvim))
(local blink (autoload :blink.cmp))

(define M :plugins.blink)

(nvim.pack! [:saghen/blink.lib :mgalliou/blink-cmp-tmux :saghen/blink.cmp])

(fn fennel-prefix [ctx]
  (when (= (. vim.bo ctx.bufnr :filetype) :fennel)
    (let [before (ctx.line:sub 1 ctx.pos.col)
          tok (before:match "[%w_%-?!*+/<>=^$%%&.:]+$")]
      (when (and tok (not (tok:find "^[.:]")) (not (tok:find "%.%.")))
        (tok:match "^(.+[.:])[%w_%-?!*+/<>=^$%%&]*$")))))

(fn scope-fennel-item [prefix item]
  (if (not= item.client_name :fennel_ls)
      item
      (when (str.starts-with? item.label prefix)
        (let [rest (item.label:sub (+ (length prefix) 1))]
          (when (not (rest:find "[.:]"))
            (core.merge item {:filterText rest}))))))

(fn transform-lsp-items [ctx items]
  (if-let [prefix (fennel-prefix ctx)]
          (->> items
               (core.keep #(scope-fennel-item prefix $1))
               (core.sort-by #(. $1 :label))) items))

(blink.setup {:keymap {:preset :none
                       :<c-d> [:scroll_documentation_up :fallback]
                       :<c-u> [:scroll_documentation_down :fallback]
                       :<c-f> [:select_and_accept :fallback]
                       :<c-n> [:select_next :fallback]
                       :<c-p> [:select_prev :fallback]
                       :<c-q> [:hide :fallback]
                       :<c-space> [:show
                                   :show_documentation
                                   :hide_documentation
                                   :fallback]
                       :<cr> [:select_and_accept :fallback]
                       :<s-tab> [:snippet_backward :fallback]
                       :<tab> [:snippet_forward :fallback]}
              :appearance {:nerd_font_variant :mono}
              :cmdline {:enabled false}
              :fuzzy {:implementation :lua}
              :sources {:default [:lsp :path :buffer :tmux]
                        :providers {:lsp {:name :lsp
                                          :enabled true
                                          :module :blink.cmp.sources.lsp
                                          :score_offset 100
                                          :transform_items transform-lsp-items}
                                    :path {:score_offset 60}
                                    :buffer {:min_keyword_length 2}
                                    :tmux {:name :tmux
                                           :module :blink-cmp-tmux
                                           :min_keyword_length 2
                                           :score_offset -3
                                           :opts {:panes :all}}}}
              :completion {:menu {:border :rounded}
                           :documentation {:window {:border :rounded}}}})

M
