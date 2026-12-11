; extends

([
  (render_expression)
  (comment)
  (raw_start)
  (raw_end)
] @jinja.region
  (#set! priority 90))

; Block nodes also contain base-language text. Shade only each tag.
((_ ["{%" "{%-" "{%+"] @jinja.region.open
    . (_) @jinja.region
    . ["%}" "-%}" "+%}"] @jinja.region.close)
  (#jinja-tag-range! @jinja.region @jinja.region.open @jinja.region.close)
  (#set! priority 90))
