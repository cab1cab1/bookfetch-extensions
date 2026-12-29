# bookfetch-extensions

Extension repository for [bookfetch.koplugin](https://github.com/cab1cab1/bookfetch.koplugin).

## Installing

In BookFetch, open **Browse extensions**. The plugin reads the extension list from
[this repository's index.json](https://raw.githubusercontent.com/cab1cab1/bookfetch-extensions/main/index.json).

Extensions must return a table with:
- `id`, `name`, and optional `version` / `type`
- `search(query)` returning manga/book result tables
- `chapters(result)` returning downloadable chapter/file tables
- `pages(chapter)` returning a list of HTTPS page URLs and an optional Referer

The plugin executes extension files in a restricted Lua environment. Extensions should use
only the documented globals provided by BookFetch: `Net`, `json`, `url`, `util`,
and the standard `string`, `table`, and `math` libraries plus basic iteration/type helpers.

## Maintenance notes

Only extensions with an existing implementation are listed in `index.json`. Retired or
unavailable sources are intentionally omitted rather than advertised as installable.
Website HTML and endpoints change frequently, so each source still needs live integration
testing against its current website before it can be considered fully supported.
