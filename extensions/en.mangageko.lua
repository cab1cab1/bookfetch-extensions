return {
    id = "en.mangageko",
    name = "MangaGeko",
    version = 1,
    type = "manga",

    search = function(q)
        local html = Net.get("https://mgeko.cc" .. url.escape(q))
        local out, seen = {}, {}
        for slug, title in html:gmatch('<a[^>]+href="(/manga/[^"]+)"[^>]+title="([^"]+)"') do
            if not seen[slug] then
                seen[slug] = true
                out[#out + 1] = {
                    id = "https://mgeko.cc" .. slug,
                    title = util.htmlEntitiesToUtf8(title),
                    info = "MangaGeko",
                }
            end
        end
        return out
    end,

    chapters = function(manga)
        local html = Net.get(manga.id:gsub("/$", "") .. "/all-chapters/")
        local list = {}
        for slug, label in html:gmatch('href="(/reader/en/[^"]+)"[^>]*>.-<strong[^>]*>(.-)</strong>') do
            local clean = util.htmlEntitiesToUtf8(label:gsub("<[^>]+>", ""):gsub("^%s*(.-)%s*$", "%1"))
            list[#list + 1] = {
                id = "https://mgeko.cc" .. slug,
                name = string.format("%s - %s.cbz", manga.title, clean),
            }
        end
        local rev = {}
        for i = #list, 1, -1 do rev[#rev + 1] = list[i] end
        return rev
    end,

    pages = function(chapter)
        local html = Net.get(chapter.id)
        local container = html:match('<div id="chapter%-reader"[^>]*>(.-)</div>') or html
        local urls = {}
        for img in container:gmatch('<img[^>]+src="(https?://[^"]+)"') do
            urls[#urls + 1] = img
        end
        return urls, "https://mgeko.cc"
    end,
}
