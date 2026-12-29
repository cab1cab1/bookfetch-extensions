return {
    id = "en.mangapill",
    name = "MangaPill",
    version = 2,
    type = "manga",

    search = function(q)
        local base = "https://mangapill.com"
        local html = Net.get(base .. "/search?q=" .. url.escape(q))
        local out, seen = {}, {}
        for slug, title in html:gmatch('href="(/manga/[^"]+)"[^>]*>.-<div[^>]*font%-black[^>]*>(.-)</div>') do
            if not seen[slug] then
                seen[slug] = true
                out[#out + 1] = {
                    id = url.absolute(base, slug),
                    title = util.htmlEntitiesToUtf8(title:gsub("<[^>]+>", ""):gsub("^%s*(.-)%s*$", "%1")),
                    info = "MangaPill",
                }
            end
        end
        return out
    end,

    chapters = function(manga)
        local html = Net.get(manga.id)
        local list, seen = {}, {}
        for ch_url, ch_label in html:gmatch('href="(/chapters/[^"]+)"[^>]*>(.-)</a>') do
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
        local urls, seen = {}, {}
        for img in html:gmatch('<img[^>]+data%-src="([^"]+)"') do
            local full = url.absolute("https://mangapill.com/", img)
            if full:match("^https?://") and not seen[full] then
                seen[full] = true
                urls[#urls + 1] = full
            end
        end
        return urls, "https://mangapill.com/"
    end,
}
