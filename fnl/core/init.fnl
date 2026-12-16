(import-macros {: autoload} :nfnl.macros)

(local core (autoload :nfnl.core))

(core.run! require [:plugins.nvim
                    :plugins.hotpot
                    :plugins.theme
                    :plugins.lualine
                    :plugins.treesitter
                    :plugins.snacks
                    :plugins.blink
                    :plugins.lsp
                    :plugins.conform
                    :plugins.lint
                    :plugins.elixir
                    :plugins.autopairs
                    :plugins.gitsigns
                    :plugins.gitlinker
                    :plugins.oil
                    :plugins.noice
                    :plugins.smart-splits
                    :plugins.toggleterm
                    :plugins.grug-far
                    :plugins.mdkite
                    :plugins.yanky
                    :plugins.which-key
                    :plugins.misc
                    :plugins.flash
                    :plugins.bookmarks
                    :plugins.zk
                    :plugins.multicursor
                    :plugins.zen-mode
                    :plugins.paredit
                    :plugins.wayland-primary])
