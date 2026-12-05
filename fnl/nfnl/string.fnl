;;; String helpers.

(local {: autoload : define} (require :nfnl.module))
(local core (autoload :nfnl.core))

(local M (define :nfnl.string))

(fn M.join [...]
  "Joins all items in `xs` into a string with optional separator.
  [Olical/nfnl]"
  (let [args [...]
        [sep xs] (if (= 2 (core.count args))
                     args
                     ["" (core.first args)])
        len (core.count xs)
        result []]
    (when (> len 0)
      (for [i 1 len]
        (let [x (. xs i)
              item (if (= :string (type x)) x
                       (= nil x) x
                       (core.pr-str x))]
          (when (not= item nil)
            (table.insert result item)))))
    (table.concat result sep)))

(fn M.split [s pat]
  "Splits `s` into a list of strings matching lua pattern `pat`.
  [Olical/nfnl]"
  (let [acc []]
    (var done? false)
    (var index 1)
    (while (not done?)
      (let [(start end) (string.find s pat index)]
        (if (= :nil (type start))
            (do
              (table.insert acc (string.sub s index))
              (set done? true))
            (do
              (table.insert acc (string.sub s index (- start 1)))
              (set index (+ end 1))))))
    acc))

(fn M.blank? [s]
  "Returns true if `s` is empty or only whitespace.
  [Olical/nfnl]"
  (or (core.empty? s) (not (string.find s "[^%s]"))))

(fn M.triml [s]
  "Removes whitespace from the left side of string `s`.
  [Olical/nfnl]"
  (string.gsub s "^%s*(.-)" "%1"))

(fn M.trimr [s]
  "Removes whitespace from the right side of string `s`.
  [Olical/nfnl]"
  (string.gsub s "(.-)%s*$" "%1"))

(fn M.trim [s]
  "Removes whitespace from both ends of string `s`.
  [Olical/nfnl]"
  (string.gsub s "^%s*(.-)%s*$" "%1"))

(fn M.starts-with? [s prefix]
  "Returns true if string `s` starts with `prefix`.
  [Olical/nfnl]"
  (= prefix (string.sub s 1 (length prefix))))

(fn M.ends-with? [s suffix]
  "Returns true if string `s` ends with `suffix`.
  [Olical/nfnl]"
  (let [suffix-len (length suffix)
        s-len (length s)]
    (if (>= s-len suffix-len)
        (= suffix (string.sub s (- s-len suffix-len -1)))
        false)))

(fn M.replace [s pat repl]
  "Replace matches of lua pattern `pat` in `s` with `repl`, returning only the
  resulting string."
  (let [(res) (string.gsub s pat repl)]
    res))

M
