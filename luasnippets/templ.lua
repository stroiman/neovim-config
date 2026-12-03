return {
  s("vm", fmta("type <>ViewModel struct {\n\t<>\n}", { i(1), i(0) })),
  s("templ", fmta("templ <>(vm <>ViewModel) {\n\t<>\n}", { i(1), i(2), i(0) })),
  s("tt", fmta('@T("<>")', { i(0) })),
  s("i18ni", fmta('import . "papercut/internal/foundation/i18n"', {})),
  s(
    "i18n",
    fmta(
      [[{{
  ctx = TScope(ctx, "<>")
}}
<>]],
      { i(1), i(0) }
    )
  ),
  s(
    "page",
    fmta(
      [[
import . "papercut/internal/foundation/i18n"

type <>ViewModel struct {

}

templ <>(vm <>ViewModel) {
  @Ctx("<>") {
    {{ title := Tr(ctx, ".title") }}
    @views.Layout(title) {
     <<h1>>{title}<</h1>>
     <>
    }
  }
}
]],
      { i(1), rep(1), rep(1), i(2), i(0) }
    )
  ),
}
