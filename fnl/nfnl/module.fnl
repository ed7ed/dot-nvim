;;; Module definition and lazy autoloading.

(local module-key :nfnl/autoload-module)
(local enabled-key :nfnl/autoload-enabled?)

(local M {})

(fn M.autoload [name]
  "Return a proxy table that requires `name` lazily on first access.
   [Olical/nfnl]"
  (let [res {enabled-key true module-key false}]
    (fn ensure []
      (if (. res module-key)
          (. res module-key)
          (let [m (require name)]
            (tset res module-key m)
            m)))

    (setmetatable res {:__call (fn [_t ...]
                                 ((ensure) ...))
                       :__index (fn [_t k]
                                  (. (ensure) k))
                       :__newindex (fn [_t k v]
                                     (tset (ensure) k v)
                                     nil)})))

(fn M.define [mod-name base]
  "Define a reload-safe module table, reusing `package.loaded[mod-name]` when
  valid.
  [Olical/nfnl]"
  (let [loaded (. package.loaded mod-name)]
    (if (and (or (= (type loaded) (type base)) (= nil base)) (not= nil loaded)
             (not= :number (type loaded)))
        (do
          (when (= :table (type base))
            (each [k v (pairs base)]
              (tset loaded k v)))
          loaded)
        (or base {}))))

M
