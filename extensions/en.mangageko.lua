return {
    id = "en.mangageko",
    name = "MangaGeko",
    version = 2,
    type = "manga",

    search = function(q)
        local base = "https://www.mgeko.cc"
        local html = Net.get(base .. "/search?keyword=" .. url.escape(q))
        local out, seen = {}, {}
        for slug, title in html:gmatch('<a[^>]+href="(/manga/[^"]+)"[^>]+title="([^"]+)"') do
            local full = url.absolute(base, slug)
            local clean = util.htmlEntitiesToUtf8(title)
            if clean ~= "" and not seen[full] then
                seen[full] = true
                out[#out + 1] = { id = full, title = clean, info = "MangaGeko" }
            end
        end
        return out
    end,

    chapters = function(manga)
        local html = Net.get(manga.id:gsub("/$", "") .. "/all-chapters/")
        local list, seen = {}, {}
        for slug, label in html:gmatch('href="(/reader/en/[^"]+)"[^>]*>(.-)</a>') do
            local full = url.absolute(manga.id, slug)
            local clean = util.htmlEntitiesToUtf8(label:gsub("<[^>]+>", ""):gsub("^%s*(.-)%s*$", "%1"))
            if clean ~= "" and not seen[full] then
                seen[full] = true
                list[#list + 1] = {
                    id = full,
                    name = string.format("%s - %s.cbz", manga.title, clean),
                }
            end
        end
        local rev = {}
        for i = #list, 1, -1 do rev[#rev + 1] = list[i] end
        return rev
    end,

    pages = function(chapter)
        local html = Net.get(chapter.id)
        local container = html:match('<div id="chapter%-reader"[^>]*>(.-)</div>') or html
        local urls, seen = {}, {}
        for img in container:gmatch('<img[^>]+src="(https?://[^"]+)"') do
            if not seen[img] then
                seen[img] = true
                urls[#urls + 1] = img
            end
        end
        return urls, "https://www.mgeko.cc/"
    end,
}
