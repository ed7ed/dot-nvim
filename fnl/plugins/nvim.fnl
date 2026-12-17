(import-macros {: map!} :macros.keymap)
(import-macros {: autoload : define : if-let : when-let} :nfnl.macros)

(local core (autoload :nfnl.core))
(local nfs (autoload :nfnl.fs))
(local notify (autoload :nfnl.notify))
(local nvim (autoload :nfnl.nvim))
(local str (autoload :nfnl.string))
(local ts (autoload :nfnl.ts))

(define M :plugins.nvim)

(core.merge! vim.g {:mapleader " " :maplocalleader "\\"})

(core.merge! vim.o {:autoindent true
                    :autoread true
                    :backup false
                    :clipboard "unnamed,unnamedplus"
                    :completeopt "menu,menuone,noselect"
                    :cursorline true
                    :expandtab true
                    :fillchars "fold:."
                    :foldenable true
                    :foldtext ""
                    :grepprg "rg --hidden --vimgrep --smart-case --"
                    :ignorecase true
                    :laststatus 3
                    :linebreak true
                    :list true
                    :listchars "tab:  ,nbsp:+,trail:·,extends:→,precedes:←"
                    :number true
                    :pumheight 15
                    :shiftround true
                    :shiftwidth 4
                    :showmode false
                    :showtabline 0
                    :signcolumn :yes
                    :smartcase true
                    :softtabstop 4
                    :spelllang "en,uk"
                    :swapfile false
                    :tabstop 4
                    :termguicolors true
                    :textwidth 80
                    :undofile true
                    :updatetime 500
                    :virtualedit :onemore
                    :wrap true
                    :writebackup false})

(vim.opt.formatoptions:remove [:t :c])
(vim.opt.guicursor:append ["t:blinkon0"])

(fn M.open-selection! []
  (let [sel (-> (nvim.with-cursor! #(do
                                      (nvim.feedkeys! :van :x)
                                      (nvim.visual-selection!)))
                (str.replace "^%W+" "")
                (str.replace "%W+$" ""))]
    (nvim.system! [vim.env.OPENER sel] {:detach true})))

(fn M.toggle-spell! []
  (set vim.wo.spell (not vim.wo.spell))
  (notify.info "Spelling is " vim.wo.spell))

(fn lf-target []
  (when (nvim.normal-buf? 0)
    (when-let [path (nvim.buf-path 0)]
              (if (nfs.exists? path)
                  path
                  (let [dir (nfs.basename path)]
                    (when (nfs.directory? dir)
                      dir))))))

(fn herdr-session? []
  (and (= vim.env.HERDR_ENV :1) (not (str.blank? vim.env.HERDR_PANE_ID))))

(fn lf-base-cmd []
  (if (herdr-session?) [:herdr-toggle-pane :open :lf]
      (not (str.blank? vim.env.TMUX)) [:tmux
                                       :new-window
                                       :-c
                                       "#{pane_current_path}"
                                       :lf]))

(fn M.open-in-lf! []
  (if-let [base (lf-base-cmd)]
          (let [target (lf-target)]
            (nvim.system! (if target (core.concat base [target]) base)))
          (notify.warn "Herdr or Tmux is not running")))

(fn restore-cursor! []
  (let [mark (vim.api.nvim_buf_get_mark 0 "\"")]
    (when (and (> (. mark 1) 0) (<= (. mark 1) (vim.api.nvim_buf_line_count 0)))
      (pcall vim.api.nvim_win_set_cursor 0 mark))
    (vim.schedule #(vim.cmd "normal! zv"))))

(fn chdir-project-root! [{: buf}]
  (when (and (nvim.normal-buf? buf) (nvim.buf-path buf))
    (when-let [root (nvim.project-root buf)]
              (when (not= root (vim.fn.getcwd))
                (pcall vim.fn.chdir root))))
  nil)

(fn top-h1? [lnum]
  (if-let [tree (ts.tree 0 :markdown true)]
          (let [root (tree:root)
                row (- lnum 1)
                start (root:named_descendant_for_range row 0 row 0)]
            (if-let [heading
                     (ts.find-ancestor start #(= ($1:type) :atx_heading))]
                    (let [marker (heading:named_child 0)
                          section (heading:parent)]
                      (and marker (= (marker:type) :atx_h1_marker) section
                           (= (section:parent) root))) false)) false))

(fn M.markdown-top-fold []
  (if (top-h1? vim.v.lnum) :>1 "="))

(set _G.markdown_top_fold M.markdown-top-fold)

(nvim.augroup! :nvim-core
               [[:BufReadPost {:pattern "*" :callback restore-cursor!}]
                [[:BufEnter :LspAttach] {:callback chdir-project-root!}]
                [:FileType
                 {:pattern "*"
                  :callback #(vim.opt_local.formatoptions:remove [:t :c])}]
                [:FileType {:pattern :help :callback #(vim.cmd.wincmd :L)}]
                [:FileType
                 {:pattern [:lua :nix :json :jsonc :javascript]
                  :callback #(core.merge! vim.opt_local
                                          {:textwidth 100
                                           :tabstop 2
                                           :shiftwidth 2
                                           :softtabstop 2})}]
                [:FileType
                 {:pattern :fennel
                  :callback #(core.merge! vim.opt_local {:textwidth 80})}]
                [:FileType
                 {:pattern :markdown
                  :callback #(core.merge! vim.opt_local
                                          {:concealcursor ""
                                           :conceallevel 2
                                           :foldenable true
                                           :foldexpr "v:lua.markdown_top_fold()"
                                           :foldlevelstart 0
                                           :foldmethod :expr
                                           :textwidth 0
                                           :wrapmargin 0})}]
                [:FileType
                 {:pattern [:help :qf] :callback nvim.bind-close-keys!}]])

(map! [[:n :x :o] "," :<leader> "Map ',' to leader" {:remap true}]
      [:n :ZZ [:cmd :xa] "Save all and quit"]
      [:n :ZQ [:cmd :qa!] "Quit all without saving"]
      [[:i :c] :<m-backspace> :<c-w> "Kill word backward"]
      [[:i :c] :<c-a> :<home> "Command line: home"]
      [[:i :c] :<c-f> :<right> "Command line: right"]
      [[:i :c] :<c-b> :<left> "Command line: left"]
      [[:i :c] :<c-e> :<end> "Command line: end"]
      [[:i :c] :<c-d> :<del> "Command line: delete"]
      [[:i :c] :<m-b> :<s-left> "Command line: word backward"]
      [[:i :c] :<m-f> :<s-right> "Command line: word forward"]
      [[:i :c] :<c-y> :<c-r>+ "Paste from system clipboard"]
      [[:c]
       :<c-t>
       "<c-r>=expand(\"%:p:h\") . \"/\" <cr>"
       "Insert current directory"]
      [:v
       :<leader>xs
       "c<C-r>=join(sort(split(@\")), ' ')<CR><Esc>"
       "Sort row selection"]
      [[:n :v :i] :<c-z> :<nop> "Disable suspend" {:silent true}]
      [[:n :i] :<c-c> "<esc>:noh<cr>" "Clear search highlight" {:silent true}]
      [:n :<leader>ds nvim.trim-trailing-ws! "Delete trailing whitespace"]
      [:n :gx M.open-selection! "Open with system app"]
      [:n :<leader>us M.toggle-spell! "Toggle spelling"]
      [:n :<leader>bb :<c-^> "Switch last buffer"]
      [:n :<leader>bd [:cmd "bprevious | bdelete #"] "Kill current buffer"]
      [:n :<leader>bo nvim.delete-other-bufs! "Delete other buffers"]
      [:n :<leader>wd [:cmd :close] "Delete window"]
      [:n :<leader>wo [:cmd :only] "Delete other windows"]
      [:n :<leader>wq [:cmd :close] "Delete window"]
      [:n :<leader>ws [:cmd :split] "Horizontal split"]
      [:n :<leader>wv [:cmd :vsplit] "Vertical split"]
      [:n :<leader>xq nvim.toggle-qf! "Toggle quickfix"]
      [:n :<c-z>l M.open-in-lf! "Open in lf"])

M
