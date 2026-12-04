;;; Live reload theme watcher.

(local {: autoload : define} (require :nfnl.module))
(local core (autoload :nfnl.core))
(local nfs (autoload :nfnl.fs))
(local nvim (autoload :nfnl.nvim))
(local catppuccin (autoload :catppuccin))
(local tokyonight (autoload :tokyonight))

(local M (define :plugins.theme))

(nvim.pack! [:catppuccin/nvim :folke/tokyonight.nvim])

(local link-groups ["@markup.link"
                    "@markup.link.url"
                    "@markup.link.label"
                    "@markup.link.markdown_inline"])

(local transparent-groups [:Normal
                           :NormalFloat
                           :FloatBorder
                           :Pmenu
                           :Terminal
                           :EndOfBuffer
                           :FoldColumn
                           :Folded
                           :SignColumn
                           :LineNr
                           :CursorLineNr
                           :NormalNC
                           :WhichKeyFloat
                           :NeoTreeNormal
                           :NeoTreeNormalNC
                           :NeoTreeVertSplit
                           :NeoTreeWinSeparator
                           :NeoTreeEndOfBuffer
                           :NotifyINFOBody
                           :NotifyERRORBody
                           :NotifyWARNBody
                           :NotifyTRACEBody
                           :NotifyDEBUGBody
                           :NotifyINFOTitle
                           :NotifyERRORTitle
                           :NotifyWARNTitle
                           :NotifyTRACETitle
                           :NotifyDEBUGTitle
                           :NotifyINFOBorder
                           :NotifyERRORBorder
                           :NotifyWARNBorder
                           :NotifyTRACEBorder
                           :NotifyDEBUGBorder])

(fn M.apply-transparency! []
  (core.run! #(nvim.update-hl! $1 #(core.assoc $1 :bg nil)) transparent-groups))

(fn M.apply-highlights! []
  (nvim.set-highlights! {:FloatBorder {:link :Function}
                         :RenderMarkdownCodeInline {:bg :NONE}})
  (core.run! #(nvim.update-hl! $1 #(core.assoc $1 :underline false)
                               {:create false}) link-groups)
  (M.apply-transparency!))

(nvim.augroup! :theme [[[:VimEnter :ColorScheme]
                        {:callback M.apply-highlights!}]])

(fn catppuccin-highlights [c]
  {:NotifyINFOTitle {:fg c.green}
   :NotifyINFOIcon {:fg c.green}
   :NotifyINFOBorder {:fg c.green}
   "@markup.link" {:fg c.surface2}
   "@markup.link.url" {:fg c.surface2}
   "@conceal" {:fg c.surface2}
   "@markup.raw.markdown_inline" {:fg c.sapphire}})

(catppuccin.setup {:custom_highlights catppuccin-highlights})

(fn tokyonight-highlights [c]
  {:NotifyINFOTitle {:fg c.green}
   :NotifyINFOIcon {:fg c.green}
   :NotifyINFOBorder {:fg c.green}
   "@markup.link" {:fg c.comment}
   "@markup.link.url" {:fg c.comment}
   "@conceal" {:fg c.comment}
   "@markup.heading.1.markdown" {:fg c.blue :bold true}
   "@markup.heading.2.markdown" {:fg c.yellow :bold true}
   "@markup.heading.3.markdown" {:fg c.green :bold true}
   "@markup.heading.4.markdown" {:fg c.teal :bold true}
   "@markup.heading.5.markdown" {:fg c.magenta :bold true}
   "@markup.heading.6.markdown" {:fg c.purple :bold true}
   "@markup.raw.markdown_inline" {:fg c.blue}})

(tokyonight.setup {:on_highlights #(core.merge! $1 (tokyonight-highlights $2))})

(local theme-path (nfs.join-path [(vim.fn.stdpath :state) :theme.lua]))

(if (nfs.exists? theme-path)
    (dofile theme-path)
    (vim.cmd.colorscheme :catppuccin-latte))

(nfs.watch-file! theme-path
                 #(do
                    (dofile $1)
                    (M.apply-transparency!)))

M
