return {
    id = "en.mangapill",
    name = "MangaPill",
    version = 1,
    type = "manga",

    search = function(q)
        local html = Net.get("https://mangapill.com" .. url.escape(q))
        local out, seen = {}, {}
        for slug, title in html:gmatch('href="(/manga/[^"]+)"[^>]*>.-<div[^>]*font%-black[^>]*>(.-)</div>') do
            if not seen[slug] then
                seen[slug] = true
                out[#out + 1] = {
                    id = slug,
                    title = util.htmlEntitiesToUtf8(title:gsub("<[^>]+>", ""):gsub("^%s*(.-)%s*$", "%1")),
                    info = "MangaPill",
                }
            end
        end
        return out
    end,

    chapters = function(manga)
        local html = Net.get("https://mangapill.com" .. manga.id)
        local list = {}
        for ch_url, ch_label in html:gmatch('href="(/chapters/[^"]+)"[^>]*>(.-)</a>') do
            local label = util.htmlEntitiesToUtf8(ch_label:gsub("<[^>]+>", ""):gsub("^%s*(.-)%s*$", "%1"))
            list[#list + 1] = {
                id = ch_url,
                name = string.format("%s - %s.cbz", manga.title, label),
            }
        end
        -- Reverse so Chapter 1 is at the top
        local rev = {}
        for i = #list, 1, -1 do rev[#rev + 1] = list[i] end
        return rev
    end,

    pages = function(chapter)
        local html = Net.get("https://mangapill.com" .. chapter.id)
        local urls = {}
        for img in html:gmatch('<img[^>]+data%-src="([^"]+)"') do
            urls[#urls + 1] = img
        end
        return urls, "https://mangapill.com"
    end,
}
