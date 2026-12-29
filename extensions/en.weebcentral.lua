return {
    id = "en.weebcentral",
    name = "Weeb Central",
    version = 2,
    type = "manga",

    search = function(q)
        local html = Net.postForm("https://weebcentral.com", { text = q }, {
            ["Referer"] = "https://weebcentral.com/",
        })
        local out, seen = {}, {}
        for series_url, title in html:gmatch('href="(https://weebcentral%.com/series/[^"]+)"[^>]*>.-<div[^>]*>(.-)</div>') do
            local clean = util.htmlEntitiesToUtf8(title:gsub("<[^>]+>", ""):gsub("^%s*(.-)%s*$", "%1"))
            if clean ~= "" and not seen[series_url] then
                seen[series_url] = true
                out[#out + 1] = { id = series_url, title = clean, info = "Weeb Central" }
            end
        end
        return out
    end,

    chapters = function(manga)
        local series_id = manga.id:match("/series/([^/?#]+)")
        assert(series_id and series_id ~= "", "Could not determine Weeb Central series ID")
        local html = Net.get(
            "https://weebcentral.com/series/" .. series_id .. "/full-chapter-list",
            { ["Referer"] = manga.id }
        )
        local list, seen = {}, {}
        for ch_url, ch_label in html:gmatch('href="(https://weebcentral%.com/chapters/[^"]+)"[^>]*>(.-)</a>') do
            local label = util.htmlEntitiesToUtf8(ch_label:gsub("<[^>]+>", ""):gsub("^%s*(.-)%s*$", "%1"))
            if label ~= "" and not seen[ch_url] then
                seen[ch_url] = true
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
        local html = Net.get(
            chapter.id .. "/images?is_prev=False&current_page=1&reading_style=long_strip",
            { ["Referer"] = chapter.id }
        )
        local urls, seen = {}, {}
        for img in html:gmatch('<img[^>]+src="(https?://[^"]+)"') do
            if not img:find("brand") and not img:find("avatar") and not seen[img] then
                seen[img] = true
                urls[#urls + 1] = img
            end
        end
        return urls, "https://weebcentral.com/"
    end,
}
