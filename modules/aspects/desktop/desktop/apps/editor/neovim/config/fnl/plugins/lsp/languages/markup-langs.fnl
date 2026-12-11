(import-macros {: do-req : let-req : plugin : p! : key} :./lib/init-macros)

[(p! :joaovl5/follow-md-links.nvim
     (lazy false)
     {:build "cargo build --release"})
 (p!
   :OXY2DEV/helpview.nvim
   (lazy false)
   (opts
     {:preview {:icon_provider :mini}}))
 (p!
   :OXY2DEV/markview.nvim
   (lazy false)
   (opts
     (fn []
       (let [pr (require :markview.presets)]
         {:experimental {:fancy_comments true}
          :markdown
          {:headings pr.headings.simple
           :horizontal_rules pr.horizontal_rules.dashed
           :tables pr.tables.rounded
           :block_quotes pr.block_quotes.obsidian
           :list_items
           {:shift_width 1}}}))))]
