return {
    id = "en.mangakakalot",
    name = "Mangakakalot",
    version = 1,
    type = "manga",

    search = function(q)
        local slug_q = q:lower():gsub("[^%w]+", "_"):gsub("^_+", ""):gsub("_+$", "")
        local html = Net.get("https://mangakakalot.com" .. slug_q)
        local out, seen = {}, {}
        for link, title in html:gmatch('<h3 class="story_name">.-<a[^>]+href="([^"]+)"[^>]*>(.-)</a>') do
            if not seen[link] then
                seen[link] = true
                out[#out + 1] = {
                    id = link,
                    title = util.htmlEntitiesToUtf8(title:gsub("<[^>]+>", ""):gsub("^%s*(.-)%s*$", "%1")),
                    info = "Mangakakalot",
                }
            end
        end
        return out
    end,

    chapters = function(manga)
        local html = Net.get(manga.id)
        local list = {}
        for ch_url, ch_label in html:gmatch('<a[^>]+href="(https?://[^"]+/chapter[^"]+)"[^>]*>(.-)</a>') do
            local label = util.htmlEntitiesToUtf8(ch_label:gsub("<[^>]+>", ""):gsub("^%s*(.-)%s*$", "%1"))
            if label ~= "" then
                list[#list + 1] = {
                    id = ch_url,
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
        local urls = {}
        for img in container:gmatch('<img[^>]+src="(https?://[^"]+)"') do
            urls[#urls + 1] = img
        end
        return urls, "https://chapmanganato.to"
    end,
}
