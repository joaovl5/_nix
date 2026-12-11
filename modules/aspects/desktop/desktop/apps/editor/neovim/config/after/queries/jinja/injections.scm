; extends

; Parse all base text together, even when a tag or string spans a Jinja expression.
([
  (content)
  (raw_body)
] @injection.content
  (#jinja-base-language!)
  (#set! injection.combined))
