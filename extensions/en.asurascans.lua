return {
    id = "en.asurascans",
    name = "Asura Scans",
    version = 2,
    type = "manga",

    search = function(q)
        local html = Net.get("https://asurascans.com/comics?search=" .. url.escape(q))
        local out, seen = {}, {}
        for slug, title in html:gmatch('href="(/comics/[^"]+)"[^>]*>(.-)</a>') do
            local clean = util.htmlEntitiesToUtf8(title:gsub("<[^>]+>", ""):gsub("^%s*(.-)%s*$", "%1"))
            local full = url.absolute("https://asurascans.com/", slug)
            if clean ~= "" and not seen[full] then
                seen[full] = true
                out[#out + 1] = { id = full, title = clean, info = "Asura Scans" }
            end
        end
        return out
    end,

    chapters = function(manga)
        local html = Net.get(manga.id)
        local list, seen = {}, {}
        for ch_url in html:gmatch('href="([^"]*/chapter/[^"]+)"') do
            local full = url.absolute(manga.id, ch_url)
            if not seen[full] then
                seen[full] = true
                local number = full:match("/chapter/([^/?#]+)") or tostring(#list + 1)
                list[#list + 1] = {
                    id = full,
                    name = string.format("%s - Ch. %s.cbz", manga.title, number),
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
        for img in html:gmatch('"(https?://[^"]-storage/media/[^"]+)"') do
            if not img:find("thumb") and not img:find("icon") and not seen[img] then
                seen[img] = true
                urls[#urls + 1] = img
            end
        end
        return urls, "https://asurascans.com/"
    end,
}
