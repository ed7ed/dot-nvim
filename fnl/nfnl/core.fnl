;;; Clojure-inspired core standard library.

(import-macros {: autoload : define} :nfnl.macros)

(local fennel (autoload :fennel))
(local unpack (or _G.unpack table.unpack))

(define M :nfnl.core)

(fn M.rand [n]
  "Return a random float in [0, n), defaulting `n` to 1.
  [Olical/nfnl]"
  (* (math.random) (or n 1)))

(fn M.nil? [x]
  "Return true if `x` is nil.
  [Olical/nfnl]"
  (= nil x))

(fn M.number? [x]
  "Return true if `x` is a number.
  [Olical/nfnl]"
  (= :number (type x)))

(fn M.boolean? [x]
  "Return true if `x` is a boolean.
  [Olical/nfnl]"
  (= :boolean (type x)))

(fn M.string? [x]
  "Return true if `x` is a string.
  [Olical/nfnl]"
  (= :string (type x)))

(fn M.table? [x]
  "Return true if `x` is a table.
  [Olical/nfnl]"
  (= :table (type x)))

(fn M.function? [value]
  "Return true if `value` is a function.
  [Olical/nfnl]"
  (= :function (type value)))

(fn M.keys [t]
  "Return a list of all keys in table `t`.
  [Olical/nfnl]"
  (let [result []]
    (when t
      (each [k _ (pairs t)]
        (table.insert result k)))
    result))

(fn M.first [xs]
  "Return the first element of `xs`, or nil.
  [Olical/nfnl]"
  (when xs
    (. xs 1)))

(fn M.second [xs]
  "Return the second element of `xs`, or nil.
  [Olical/nfnl]"
  (when xs
    (. xs 2)))

(fn M.count [xs]
  "Return the count of elements in `xs`.
  [Olical/nfnl]"
  (if (M.table? xs)
      (let [maxn (table.maxn xs)]
        (if (= 0 maxn)
            (table.maxn (M.keys xs))
            maxn))
      (not xs)
      0
      (length xs)))

(fn M.empty? [xs]
  "Return true if `xs` is empty or nil.
  [Olical/nfnl]"
  (= 0 (M.count xs)))

(fn M.sequential? [xs]
  "Return true if `xs` is an empty or 1-indexed sequential table.
  [Olical/nfnl]"
  (and (M.table? xs) (or (M.empty? xs) (= 1 (M.first (M.keys xs))))))

(fn M.kv-pairs [t]
  "Return a sequence of `[k v]` pairs from table `t`.
  [Olical/nfnl]"
  (let [result []]
    (when t
      (each [k v (pairs t)]
        (table.insert result [k v])))
    result))

(fn M.seq [x]
  "Convert a table or string `x` into a non-empty sequential list, or nil.
  [Olical/nfnl]"
  (if (M.empty? x) nil (M.sequential? x) x (M.table? x) (M.kv-pairs x)
      (M.string? x) (let [acc []]
                     (for [i 1 (M.count x)]
                       (table.insert acc (x:sub i i)))
                     (when (not (M.empty? acc))
                       acc)) nil))

(fn M.last [xs]
  "Return the last element of `xs`, or nil.
  [Olical/nfnl]"
  (when xs
    (. xs (M.count xs))))

(fn M.inc [n]
  "Increment `n` by 1.
  [Olical/nfnl]"
  (+ n 1))

(fn M.dec [n]
  "Decrement `n` by 1.
  [Olical/nfnl]"
  (- n 1))

(fn M.even? [n]
  "Return true if `n` is even.
  [Olical/nfnl]"
  (= (% n 2) 0))

(fn M.odd? [n]
  "Return true if `n` is odd.
  [Olical/nfnl]"
  (not (M.even? n)))

(fn M.vals [t]
  "Return a list of all values in table `t`.
  [Olical/nfnl]"
  (let [result []]
    (when t
      (each [_ v (pairs t)]
        (table.insert result v)))
    result))

(fn M.run! [f xs]
  "Apply `f` to every element of sequential `xs` for side effects.
  [Olical/nfnl]"
  (when xs
    (let [nxs (M.count xs)]
      (when (> nxs 0)
        (for [i 1 nxs]
          (f (. xs i)))))))

(fn M.complement [f]
  "Return a function that negates the boolean result of `f`.
  [Olical/nfnl]"
  (fn [...]
    (not (f ...))))

(fn M.filter [f xs]
  "Return a list of elements in `xs` for which `(f x)` is truthy.
  [Olical/nfnl]"
  (let [result []]
    (M.run! (fn [x]
              (when (f x)
                (table.insert result x))) xs)
    result))

(fn M.remove [f xs]
  "Return a list of elements in `xs` for which `(f x)` is falsy.
  [Olical/nfnl]"
  (M.filter (M.complement f) xs))

(fn M.map [f xs]
  "Return a list of `(f x)` applied to each element of `xs`.
  [Olical/nfnl]"
  (let [result []]
    (M.run! (fn [x]
              (let [mapped (f x)
                    val (if (= 0 (select "#" mapped)) nil mapped)]
                (table.insert result val))) xs)
    result))

(fn M.map-indexed [f xs]
  "Apply `f` to `[index value]` pairs of `xs` and return the results.
  [Olical/nfnl]"
  (M.map f (M.kv-pairs xs)))

(fn M.keep [f xs]
  "Return a list of non-nil results of `(f x)` for each `x` in `xs`."
  (let [result []]
    (M.run! (fn [x]
              (let [val (f x)]
                (when (not (M.nil? val))
                  (tset result (+ (length result) 1) val)))) xs)
    result))

(fn M.identity [x]
  "Return `x` unchanged.
  [Olical/nfnl]"
  x)

(fn M.reduce [f init xs]
  "Reduce `xs` with `(f acc x)` starting from `init`.
  [Olical/nfnl]"
  (var result init)
  (M.run! (fn [x]
            (set result (f result x))) xs)
  result)

(fn M.some [f xs]
  "Return the first truthy value returned by `(f x)` for `x` in `xs`.
  [Olical/nfnl]"
  (var result nil)
  (var n 1)
  (while (and (M.nil? result) (<= n (M.count xs)))
    (let [candidate (f (. xs n))]
      (when candidate
        (set result candidate))
      (set n (M.inc n))))
  result)

(fn M.butlast [xs]
  "Return all elements of `xs` except the last.
  [Olical/nfnl]"
  (let [total (M.count xs)]
    (->> (M.kv-pairs xs)
         (M.filter (fn [[n]]
                     (not= n total)))
         (M.map M.second))))

(fn M.rest [xs]
  "Return all elements of `xs` except the first.
  [Olical/nfnl]"
  (->> (M.kv-pairs xs)
       (M.filter (fn [[n]]
                   (not= n 1)))
       (M.map M.second)))

(fn M.concat [...]
  "Concatenate zero or more sequences into a single list.
  [Olical/nfnl]"
  (let [result []]
    (M.run! (fn [xs]
              (M.run! (fn [x]
                        (table.insert result x)) xs)) [...])
    result))

(fn M.mapcat [f xs]
  "Map `f` over `xs` and concatenate the resulting sequences.
  [Olical/nfnl]"
  (M.concat (unpack (M.map f xs))))

(fn M.pr-str [...]
  "Serialize values as a single-line fennel string.
  [Olical/nfnl]"
  (let [s (table.concat (M.map #(fennel.view $1 {:one-line true}) [...]) " ")]
    (if (or (M.nil? s) (= "" s)) :nil
        s)))

(fn M.str [...]
  "Concatenate values into a string, formatting non-strings with `pr-str`.
  [Olical/nfnl]"
  (->> [...]
       (M.map #(if (M.string? $1) $1 (M.pr-str $1)))
       (M.reduce #(.. $1 $2) "")))

(fn M.println [...]
  "Print values separated by spaces via `print`.
  [Olical/nfnl]"
  (->> [...]
       (M.map #(if (M.string? $1) $1 (M.pr-str $1)))
       (M.map-indexed (fn [[i s]]
                        (if (= 1 i) s (.. " " s))))
       (M.reduce #(.. $1 $2) "")
       print))

(fn M.pr [...]
  "Print values serialized with `pr-str`.
  [Olical/nfnl]"
  (M.println (M.pr-str ...)))

(fn M.slurp [path]
  "Read and return the entire contents of file `path`, or nil on failure.
  [Olical/nfnl]"
  (when path
    (case (io.open path :r)
      (nil _msg) nil
      f (let [content (f:read :*all)]
          (f:close)
          content))))

(fn M.get [t k d]
  "Return value at key `k` in table `t`, or default `d` if missing.
  [Olical/nfnl]"
  (let [res (when (M.table? t)
              (let [val (. t k)]
                (when (not (M.nil? val))
                  val)))]
    (if (M.nil? res) d res)))

(fn M.spit [path content opts]
  "Write `content` to `path` (supports `{:append true}`).
  [Olical/nfnl]"
  (when path
    (case (io.open path (if (M.get opts :append) :a :w))
      (nil msg) (error (.. "Could not open file: " msg))
      f (do
          (f:write content)
          (f:close)
          nil))))

(fn M.merge! [base ...]
  "Mutate `base` in-place by merging keys from subsequent tables.
  [Olical/nfnl]"
  (M.reduce (fn [acc m]
              (when m
                (each [k v (pairs m)]
                  (tset acc k v)))
              acc) (or base {}) [...]))

(fn M.merge [...]
  "Return a new table merging keys from all given tables left to right.
  [Olical/nfnl]"
  (M.merge! {} ...))

(fn M.select-keys [t ks]
  "Return a new table containing only keys `ks` from `t`.
  [Olical/nfnl]"
  (if (and t ks)
      (M.reduce (fn [acc k]
                  (when k
                    (tset acc k (. t k)))
                  acc) {} ks)
      {}))

(fn M.get-in [t ks d]
  "Return nested value at key path `ks` in `t`, or default `d` if missing.
  [Olical/nfnl]"
  (let [res (M.reduce (fn [acc k]
                        (when (M.table? acc)
                          (M.get acc k))) t ks)]
    (if (M.nil? res) d res)))

(fn M.assoc [t ...]
  "Associate key-value pairs onto `t` in-place and return `t`.
  [Olical/nfnl]"
  (let [[k v & xs] [...]
        rem (M.count xs)
        t0 (or t {})]
    (when (M.odd? rem)
      (error (.. "assoc expects even number of arguments after table, "
                 "found odd number")))
    (when (not (M.nil? k))
      (tset t0 k v))
    (when (> rem 0)
      (M.assoc t0 (unpack xs)))
    t0))

(fn M.assoc-in [t ks v]
  "Set nested key path `ks` in `t` to `v` in-place, creating tables as needed.
  [Olical/nfnl]"
  (let [path (M.butlast ks)
        final (M.last ks)
        t0 (or t {})]
    (-> (M.reduce (fn [acc k]
                    (let [step (M.get acc k)]
                      (if (M.nil? step)
                          (M.get (M.assoc acc k {}) k)
                          step))) t0 path)
        (M.assoc final v))
    t0))

(fn M.update [t k f]
  "Update key `k` in `t` in-place by applying `f` to its current value.
  [Olical/nfnl]"
  (M.assoc t k (f (M.get t k))))

(fn M.update-in [t ks f]
  "Update nested key path `ks` in `t` in-place with `(f old-val)`.
  [Olical/nfnl]"
  (M.assoc-in t ks (f (M.get-in t ks))))

(fn M.constantly [v]
  "Return a function that always returns `v`.
  [Olical/nfnl]"
  (fn []
    v))

(fn M.distinct [xs]
  "Return a list of unique elements from `xs` (unordered).
  [Olical/nfnl]"
  (-> (M.reduce (fn [acc x]
                  (tset acc x true)
                  acc) {} xs)
      M.keys))

(fn M.sort [xs]
  "Return a sorted copy of sequential table `xs`.
  [Olical/nfnl]"
  (let [copy (M.map M.identity xs)]
    (table.sort copy)
    copy))

(fn M.sort-by [keyfn xs]
  "Return a sorted copy of `xs` ordered by `(key-fn x)`."
  (let [copy (M.map M.identity xs)
        k (or keyfn M.identity)]
    (table.sort copy #(< (k $1) (k $2)))
    copy))

(fn M.clear-table! [t]
  "Remove all keys from table `t` in-place.
  [Olical/nfnl]"
  (when t
    (each [k _ (pairs t)]
      (tset t k nil)))
  nil)

(fn M.take-while [f xs]
  "Return leading elements of `xs` while `(f x)` is truthy.
  [Olical/nfnl]"
  (let [xs0 (M.seq xs)]
    (when xs0
      (let [acc []]
        (var done? false)
        (for [i 1 (M.count xs0) 1]
          (let [v (. xs0 i)]
            (if (and (not done?) (f v))
                (table.insert acc v)
                (set done? true))))
        acc))))

(fn M.drop-while [f xs]
  "Drop leading elements of `xs` while `(f x)` is truthy and return the rest.
  [Olical/nfnl]"
  (let [xs0 (M.seq xs)]
    (when xs0
      (let [acc []]
        (var done? false)
        (for [i 1 (M.count xs0) 1]
          (let [v (. xs0 i)]
            (when (or done? (not (f v)))
              (table.insert acc v)
              (set done? true))))
        acc))))

(fn M.->set [tbl]
  "Convert sequence `tbl` into a lookup table mapping values to `true`.
  [Olical/nfnl]"
  (when tbl
    (assert (M.table? tbl) "Table required as input to ->set.")
    (let [result {}]
      (each [_ v (ipairs tbl)]
        (tset result v true))
      result)))

(fn M.contains? [tbl v]
  "Return true if `tbl` contains `v` (as element for lists or `true` value for
  sets).
  [Olical/nfnl]"
  (when tbl
    (assert (M.table? tbl) "contains? expects a table")
    (if (M.sequential? tbl)
        (or (M.some #(= $1 v) tbl) false)
        (= true (. tbl v)))))

(fn M.pack [...]
  "Pack varargs into a table with argument count stored at key `:n`."
  (doto [...]
    (tset :n (select "#" ...))))

(fn M.map-vals [f t]
  "Return a new table with `f` applied to every value in `t`."
  (let [result {}]
    (when t
      (each [k v (pairs t)]
        (tset result k (f v))))
    result))

(fn M.unique-by [key-fn xs]
  "Return unique items from `xs` preserving insertion order, keyed by `(key-fn
  x)`."
  (let [seen {}
        result []]
    (M.run! (fn [x]
              (let [k (key-fn x)]
                (when (not (M.get seen k))
                  (M.assoc seen k true)
                  (table.insert result x)))) xs)
    result))

M
