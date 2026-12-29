return {
    id = "multi.batoto",
    name = "Bato.to",
    version = 1,
    type = "manga",

    search = function(q)
        local html = Net.get("https://bato.to" .. url.escape(q))
        local out, seen = {}, {}
        for slug, title in html:gmatch('href="(/title/[^"]+)"[^>]*>.-<span[^>]*>(.-)</span>') do
            local clean = util.htmlEntitiesToUtf8(title:gsub("<[^>]+>", ""):gsub("^%s*(.-)%s*$", "%1"))
            if clean ~= "" and not seen[slug] then
                seen[slug] = true
                out[#out + 1] = {
                    id = "https://bato.to" .. slug,
                    title = clean,
                    info = "Bato.to",
                }
            end
        end
        return out
    end,

    chapters = function(manga)
        local html = Net.get(manga.id)
        local list = {}
        for slug, label in html:gmatch('href="(/title/[^/]+/[^"]+)"[^>]*>(.-)</a>') do
            local clean = util.htmlEntitiesToUtf8(label:gsub("<[^>]+>", ""):gsub("^%s*(.-)%s*$", "%1"))
            if clean ~= "" then
                list[#list + 1] = {
                    id = "https://bato.to" .. slug,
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
        local arr_str = html:match("const%s+imgHttps%s*=%s*(%b[])")
        local urls = {}
        if arr_str then
            local decoded = json.decode(arr_str)
            for _, u in ipairs(decoded or {}) do
                urls[#urls + 1] = u
            end
        end
        return urls, "https://bato.to"
    end,
}
