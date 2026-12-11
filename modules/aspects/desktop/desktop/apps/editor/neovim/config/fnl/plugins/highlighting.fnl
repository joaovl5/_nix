(import-macros {: plugin} :./lib/init-macros)

(local {: v/autocmd : v/contains? : v/later} (require :lib/nvim))

(fn detect_jinja [name]
  (values :jinja
          (fn [buf]
            (let [base (name:match "^(.*[^/])%.jinja$")
                  ft (when base (vim.filetype.match {:filename base}))
                  lang (when ft (vim.treesitter.language.get_lang ft))]
              (tset (. vim.b buf) :jinja_base_parser nil)
              (tset (. vim.b buf)
                    :jinja_base_lang
                    (when (not= lang :jinja) lang))))))

(vim.filetype.add
  {:extension {:kbd :kanata}
   :pattern {".*%.jinja" [detect_jinja {:priority 1}]}})

(v/autocmd
  :User
  {:pattern :TSUpdate
   :callback
   (fn []
     (local p (require :nvim-treesitter.parsers))
     (set p.kanata
          {:install_info
           {:branch :master
            :url "https://github.com/postsolar/tree-sitter-kanata"}})
     (set p.comment
          {:install_info
           {:branch :main
            :url "https://github.com/OXY2DEV/tree-sitter-comment"
            :queries "queries/"}})
     (set p.asciidoc
          {:install_info
           {:branch :master
            :url "https://github.com/bovinemagnet/tree-sitter-asciidoc"
            :queries "tree-sitter-asciidoc/queries/"
            :location "tree-sitter-asciidoc"
            :requires [:asciidoc_inline]}})
     (set p.asciidoc_inline
          {:install_info
           {:branch :master
            :url "https://github.com/bovinemagnet/tree-sitter-asciidoc"
            :queries "tree-sitter-asciidoc_inline/queries/"
            :location "tree-sitter-asciidoc_inline"}}))})

(vim.treesitter.language.register :kanata :kanata)

(fn blend_channel [bg place tint]
  (* place (math.floor (/ (+ (% (math.floor (/ bg place)) 256) tint) 2))))

(fn set_jinja_background []
  (let [{: bg} (vim.api.nvim_get_hl 0 {:name :Normal :link false})]
    (vim.api.nvim_set_hl
      0
      "@jinja.region"
      (if bg
          {:bg (+ (blend_channel bg 65536 12)
                  (blend_channel bg 256 24)
                  (blend_channel bg 1 58))}
          {}))))

(fn jinja_tag_range [matches _pattern _source [_ body open close] metadata]
  (let [(start_row start_col) (: (. matches open 1) :range)
        (body_row body_col body_end_row body_end_col) (: (. matches body 1)
                                                         :range)
        (_row _col end_row end_col) (: (. matches close 1) :range)]
    (tset metadata open {:range [start_row start_col body_row body_col]})
    (tset metadata close {:range [body_end_row body_end_col end_row end_col]})))

(fn prepare_jinja_base [buf]
  (let [vars (. vim.b buf)
        base vars.jinja_base_lang]
    ;; Do not offer the injection before the parser exists. Neovim caches misses.
    (when (and base
               (not= base vars.jinja_base_parser)
               (vim.treesitter.language.add base))
      (tset vars :jinja_base_parser base)
      (let [parser (vim.treesitter.get_parser buf :jinja {:error false})]
        (when parser
          (parser:invalidate true))))))

(fn start_treesitter [buf lang]
  (when (vim.api.nvim_buf_is_valid buf)
    (when (= lang :jinja)
      (prepare_jinja_base buf))
    (let [(ok err) (pcall vim.treesitter.start buf lang)]
      (when (not ok)
        (vim.notify (.. "Failed to start Tree-sitter for " lang ":\n"
                        (tostring err))
                    vim.log.levels.ERROR)))))

(fn install_and_start [ts buf lang missing]
  (: (ts.install missing)
     :await
     (fn [err installed]
       (when err
         (vim.notify (.. "Failed to install Tree-sitter parsers for "
                         (table.concat missing ", ")
                         ".\n"
                         (tostring err))
                     vim.log.levels.ERROR))
       (v/later
         (fn []
           (when (and (vim.api.nvim_buf_is_loaded buf)
                      (= lang
                         (vim.treesitter.language.get_lang (. vim.bo
                                                              buf
                                                              :filetype)))
                      (or installed (vim.treesitter.language.add lang)))
             (start_treesitter buf lang)))))))

(fn setup []
  (let [ts (require :nvim-treesitter)
        available (ts.get_available)]
    (set_jinja_background)
    (v/autocmd :ColorScheme {:callback set_jinja_background})
    (vim.treesitter.query.add_directive :jinja-tag-range! jinja_tag_range)
    (vim.treesitter.query.add_directive
      :jinja-base-language!
      (fn [_match _pattern source _predicate metadata]
        (when (= (type source) :number)
          (tset metadata
                :injection.language
                (. vim.b source :jinja_base_parser)))))
    (v/autocmd :FileType
               {:callback
                (fn [ev]
                  (let [lang (vim.treesitter.language.get_lang ev.match)]
                    (when (v/contains? available lang)
                      (let [missing []]
                        (when (not (v/contains? (ts.get_installed :parsers)
                                                lang))
                          (table.insert missing lang))
                        (when (= lang :jinja)
                          (let [base (. vim.b ev.buf :jinja_base_lang)]
                            (when (and base
                                       (v/contains? available base)
                                       (not (vim.treesitter.language.add base)))
                              (table.insert missing base))))
                        (if (next missing)
                            (install_and_start ts ev.buf lang missing)
                            (start_treesitter ev.buf lang))))))})))

[(plugin :nvim-treesitter/nvim-treesitter
         {:branch :main :build ":TSUpdate" :config setup :lazy false})
 {:dir "~/src/my/tools/nvim/cmts.nvim"
  :name "cmts.nvim"}
 (plugin :m-demare/hlargs.nvim {:event :VeryLazy :opts {}})]
