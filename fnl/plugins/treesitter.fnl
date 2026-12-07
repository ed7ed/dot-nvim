(import-macros {: map!} :macros.keymap)
(import-macros {: autoload : define} :nfnl.macros)

(local nvim (autoload :nfnl.nvim))
(local treesitter (autoload :nvim-treesitter))

(define M :plugins.treesitter)

(nvim.pack! [:nvim-treesitter/nvim-treesitter])

(treesitter.install [:bash
                     :c
                     :commonlisp
                     :cpp
                     :css
                     :dart
                     :diff
                     :eex
                     :elixir
                     :erlang
                     :fennel
                     :go
                     :gomod
                     :gotmpl
                     :heex
                     :html
                     :javascript
                     :jsdoc
                     :json
                     :just
                     :lua
                     :luadoc
                     :luap
                     :make
                     :markdown
                     :markdown_inline
                     :mermaid
                     :nix
                     :printf
                     :python
                     :query
                     :regex
                     :scss
                     :sql
                     :toml
                     :tsx
                     :typescript
                     :vim
                     :vimdoc
                     :xml
                     :yaml])

(fn on-filetype []
  (when (pcall vim.treesitter.start)
    (set vim.bo.indentexpr "v:lua.require'nvim-treesitter'.indentexpr()")))

(nvim.augroup! :treesitter [[:FileType {:pattern "*" :callback on-filetype}]])

(map! [:n :<leader>ut [:cmd :InspectTree] "Inspect treesitter tree"]
      [:n :<leader>ui [:cmd :Inspect] "Inspect symbol highlight groups"]
      [:n :<C-Space> #(nvim.feedkeys! :van :x) "Increment selection"]
      [:x :<C-Space> #(nvim.feedkeys! :an :x) "Increment selection"]
      [:x :<bs> #(nvim.feedkeys! :in :x) "Decrement selection"])

M
