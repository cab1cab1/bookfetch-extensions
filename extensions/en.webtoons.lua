return {
    id = "en.webtoons",
    name = "WEBTOON",
    version = 2,
    type = "manga",

    search = function(q)
        local html = Net.get("https://www.webtoons.com/en/search?keyword=" .. url.escape(q))
        local out, seen = {}, {}
        for link, title in html:gmatch('href="(https://www%.webtoons%.com/en/[^"]+/list%?title_no=%d+)"[^>]*>.-<p class="subj">(.-)</p>') do
            local clean = util.htmlEntitiesToUtf8(title:gsub("<[^>]+>", ""):gsub("^%s*(.-)%s*$", "%1"))
            if clean ~= "" and not seen[link] then
                seen[link] = true
                out[#out + 1] = { id = link, title = clean, info = "WEBTOON" }
            end
        end
        return out
    end,

    chapters = function(manga)
        local html = Net.get(manga.id)
        local list, seen = {}, {}
        for ep_url, ep_title in html:gmatch('<a href="(https://www%.webtoons%.com/en/[^"]+/viewer%?title_no=%d+&amp;episode_no=%d+)"[^>]*>.-<span class="subj"><span>(.-)</span>') do
            local clean_url = ep_url:gsub("&amp;", "&")
            local label = util.htmlEntitiesToUtf8(ep_title:gsub("<[^>]+>", ""):gsub("^%s*(.-)%s*$", "%1"))
            if label ~= "" and not seen[clean_url] then
                seen[clean_url] = true
                list[#list + 1] = {
                    id = clean_url,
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
        local container = html:match('<div class="viewer_img[^"]*"[^>]*>(.-)</div>') or html
        local urls, seen = {}, {}
        for img in container:gmatch('data%-url="(https?://[^"]+)"') do
            if not seen[img] then
                seen[img] = true
                urls[#urls + 1] = img
            end
        end
        return urls, "https://www.webtoons.com/"
    end,
}
