; extends

; Preserve the property objects referenced by the live config, whose custom
; query file was missing. JavaScript/TypeScript inherit the ecma query group.
(pair
  key: (_) @property.lhs
  value: (_) @property.inner @property.rhs) @property.outer
