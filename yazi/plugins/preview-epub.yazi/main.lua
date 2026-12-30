local M = {}

local extract_script = [[
import sys, zipfile, posixpath
import xml.etree.ElementTree as ET

epub_path, out_path = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(epub_path) as zf:
    container = ET.fromstring(zf.read("META-INF/container.xml"))
    rootfile = next(
        el.attrib["full-path"]
        for el in container.iter()
        if el.tag.endswith("rootfile") and "full-path" in el.attrib
    )
    opf = ET.fromstring(zf.read(rootfile))
    opf_dir = posixpath.dirname(rootfile)

    cover_id = None
    for el in opf.iter():
        if el.tag.endswith("meta") and el.attrib.get("name") == "cover":
            cover_id = el.attrib.get("content")
            break

    cover_href = None
    for el in opf.iter():
        if not el.tag.endswith("item"):
            continue
        props = el.attrib.get("properties", "")
        mt = el.attrib.get("media-type", "")
        if "cover-image" in props.split():
            cover_href = el.attrib.get("href")
            break
        if cover_id and el.attrib.get("id") == cover_id and mt.startswith("image/"):
            cover_href = el.attrib.get("href")
            break
        if not cover_href and "cover" in el.attrib.get("id", "").lower() and mt.startswith("image/"):
            cover_href = el.attrib.get("href")

    if not cover_href:
        sys.exit(1)

    target = posixpath.normpath(posixpath.join(opf_dir, cover_href))
    with open(out_path, "wb") as f:
        f.write(zf.read(target))
]]

function M:preload(job)
	local cache = ya.file_cache(job)
	if not cache or fs.cha(cache) then
		return true
	end

	local output = Command("python3")
		:arg({ "-c", extract_script, tostring(job.file.url), tostring(cache) })
		:stdout(Command.NULL)
		:stderr(Command.NULL)
		:output()

	return output ~= nil and output.status.success
end

function M:peek(job)
	local cache = ya.file_cache(job)
	if not cache then
		return
	end

	if self:preload(job) and fs.cha(cache) then
		ya.image_show(cache, job.area)
		return
	end

	ya.preview_widget(job, ui.Text("EPUB: no cover image found"):area(job.area))
end

function M:seek() end

return M
