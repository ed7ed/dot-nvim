(import-macros {: autoload : define} :nfnl.macros)

(local core (autoload :nfnl.core))

(define M :nfnl.ts)

(fn M.tree [buf lang full?]
  "Safely parse `buf` (defaulting to current buffer) for `lang`, returning the
  first treesitter tree."
  (let [(ok? parser) (pcall vim.treesitter.get_parser (or buf 0) lang)
        trees (when (and ok? parser)
                (if full?
                    (parser:parse false)
                    (parser:parse)))]
    (core.first trees)))

(fn M.find-ancestor [node pred]
  "Walk `node` and its treesitter parents upward, returning the first node
  matching `pred`."
  (when node
    (if (pred node)
        node
        (M.find-ancestor (node:parent) pred))))

M
