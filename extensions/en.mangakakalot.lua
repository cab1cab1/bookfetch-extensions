return {
    id = "en.mangakakalot",
    name = "Mangakakalot",
    version = 2,
    type = "manga",

    search = function(q)
        local slug_q = q:lower():gsub("[^%w]+", "_"):gsub("^_+", ""):gsub("_+$", "")
        local html = Net.get("https://mangakakalot.com/search/story/" .. url.escape(slug_q))
        local out, seen = {}, {}
        for link, title in html:gmatch('<h3 class="story_name">.-<a[^>]+href="([^"]+)"[^>]*>(.-)</a>') do
            local full = url.absolute("https://mangakakalot.com/", link)
            local clean = util.htmlEntitiesToUtf8(title:gsub("<[^>]+>", ""):gsub("^%s*(.-)%s*$", "%1"))
            if clean ~= "" and not seen[full] then
                seen[full] = true
                out[#out + 1] = { id = full, title = clean, info = "Mangakakalot" }
            end
        end
        return out
    end,

    chapters = function(manga)
        local html = Net.get(manga.id)
        local list, seen = {}, {}
        for ch_url, ch_label in html:gmatch('<a[^>]+href="([^"]*/chapter[^"]+)"[^>]*>(.-)</a>') do
            local full = url.absolute(manga.id, ch_url)
            local label = util.htmlEntitiesToUtf8(ch_label:gsub("<[^>]+>", ""):gsub("^%s*(.-)%s*$", "%1"))
            if label ~= "" and not seen[full] then
                seen[full] = true
                list[#list + 1] = {
                    id = full,
                    name = string.format("%s - %s.cbz", manga.title, label),
                }
            end
        end
        local rev = {}
        for i = #list, 1, -1 do rev[#rev + 1] = list[i] end
        return rev
    end,

    pages = function(chapter)
        local html = Net.get(chapter.id)
        local container = html:match('<div class="container%-chapter%-reader">(.-)</div>') or html
        local urls, seen = {}, {}
        for img in container:gmatch('<img[^>]+src="(https?://[^"]+)"') do
            if not seen[img] then
                seen[img] = true
                urls[#urls + 1] = img
            end
        end
        return urls, "https://mangakakalot.com/"
    end,
}
