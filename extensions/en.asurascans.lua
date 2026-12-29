return {
    id = "en.asurascans",
    name = "Asura Scans",
    version = 1,
    type = "manga",

    search = function(q)
        local html = Net.get("https://asuracomic.net" .. url.escape(q))
        local out, seen = {}, {}
        for slug, title in html:gmatch('href="(series/[^"]+)"[^>]*>.-<span[^>]+font%-bold[^>]*>(.-)</span>') do
            local full = "https://asuracomic.net" .. slug
            if not seen[full] then
                seen[full] = true
                out[#out + 1] = {
                    id = full,
                    title = util.htmlEntitiesToUtf8(title:gsub("<[^>]+>", ""):gsub("^%s*(.-)%s*$", "%1")),
                    info = "Asura Scans",
                }
            end
        end
        return out
    end,

    chapters = function(manga)
        local html = Net.get(manga.id)
        local list, seen = {}, {}
        for ch_slug, ch_num in html:gmatch('href="([^"]+/chapter/(%d+[^"]*))"') do
            local full = ch_slug:match("^https?://") and ch_slug or ("https://asuracomic.net" .. ch_slug:gsub("^/?series/", ""))
            if not seen[full] then
                seen[full] = true
                list[#list + 1] = {
                    id = full,
                    name = string.format("%s - Ch. %s.cbz", manga.title, ch_num),
                }
            end
        end
        local rev = {}
        for i = #list, 1, -1 do rev[#rev + 1] = list[i] end
        return rev
    end,

    pages = function(chapter)
        local html = Net.get(chapter.id)
        local urls = {}
        for img in html:gmatch('"(https://gg%.asuracomic%.net/storage/media/[^"]+)"') do
            if not img:find("thumb") and not img:find("icon") then
                urls[#urls + 1] = img
            end
        end
        return urls, "https://asuracomic.net"
    end,
}
