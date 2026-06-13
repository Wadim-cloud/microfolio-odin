package main

import "core:fmt"
import "core:os"
import "core:strings"
import "core:path/filepath"

// ======================== Types ========================

Link :: struct {
	title: string,
	url:   string,
}

Project :: struct {
	id:           string,
	title:        string,
	description:  string,
	typ:          string,
	status:       string,
	date_str:     string,
	location:     string,
	thumbnail:    string,
	tags:         []string,
	featured:     bool,
	content_md:   string,
	content_html: string,
	images:       []string,
	pdfs:         []string,
	videos:       []Video,
	links:        []Link,
}

Video :: struct {
	url: string,
	title: string,
	source: string,
}

Page :: struct {
	slug:        string,
	title:       string,
	description: string,
	content_md:  string,
	content_html: string,
}

Site :: struct {
	name:     string,
	url:      string,
	author:   string,
	projects: [dynamic]Project,
	pages:    [dynamic]Page,
	all_tags: [dynamic]string,
}

// ======================== HTML Templates ========================

NAV :: proc(active_tab: string) -> string {
	home_class    := active_tab == "home"    ? " class=\"focus\"" : ""
	proj_class    := active_tab == "projects" ? " class=\"focus\"" : ""
	about_class   := active_tab == "about"   ? " class=\"focus\"" : ""
	contact_class := active_tab == "contact" ? " class=\"focus\"" : ""

	return fmt.tprintf(
		"<header class=\"site-header\">\n    <div class=\"container\">\n        <nav class=\"site-nav\">\n            <a href=\"/\" class=\"site-logo\">\n                <img src=\"/Logo.png\" alt=\"\">\n                <span>KiloLiqu</span>\n            </a>\n            <div class=\"nav-links\">\n                <a href=\"/\"%s>Home</a>\n                <a href=\"/projects/\"%s>Projects</a>\n                <a href=\"/about.html\"%s>About</a>\n                <a href=\"/contact.html\"%s>Contact</a>\n                <button id=\"cmd-palette-btn\" class=\"cmd-palette-trigger\" title=\"Command Menu (⌘K or /)\">⌘K</button>\n            </div>\n        </nav>\n    </div>\n</header>\n",
		home_class, proj_class, about_class, contact_class,
	)
}

FOOTER :: proc() -> string {
	return "<footer class=\"site-footer\">\n    <div class=\"container\">\n        <div class=\"footer-content\">\n            <div class=\"footer-left\">powered by microfolio created by Wadim Seminsky</div>\n            <div class=\"footer-right\">\n                <a href=\"https://instagram.com/seminsky\" target=\"_blank\" rel=\"noopener\" aria-label=\"Instagram\"><svg width=\"24\" height=\"24\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\"><rect x=\"2\" y=\"2\" width=\"20\" height=\"20\" rx=\"5\" ry=\"5\"/><path d=\"M16 11.37A4 4 0 1 1 12.63 8 4 4 0 0 1 16 11.37z\"/><line x1=\"17.5\" y1=\"6.5\" x2=\"17.51\" y2=\"6.5\"/></svg></a>\n                <a href=\"https://wadiem.substack.com/\" target=\"_blank\" rel=\"noopener\" aria-label=\"Substack\"><svg width=\"24\" height=\"24\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\"><path d=\"M22 12h-4l-3 9L9 3l-3 9H2\"/></svg></a>\n                <a href=\"https://github.com/wadim-cloud\" target=\"_blank\" rel=\"noopener\" aria-label=\"GitHub\"><svg width=\"24\" height=\"24\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\"><path d=\"M9 19c-5 1.5-5-2.5-7-3m14 6v-3.87a3.37 3.37 0 0 0-.94-2.61c3.14-.35 6.44-1.54 6.44-7A5.44 5.44 0 0 0 20 4.77 5.07 5.07 0 0 0 19.91 1S18.73.65 16 2.48a13.38 13.38 0 0 0-7 0C6.27.65 5.09 1 5.09 1A5.07 5.07 0 0 0 5 4.77a5.44 5.44 0 0 0-1.5 3.78c0 5.42 3.3 6.61 6.44 7A3.37 3.37 0 0 0 9 18.13V22\"/></svg></a>\n                <a href=\"https://radio.wadiem.cloudns.be/public/kiloliqu\" target=\"_blank\" rel=\"noopener\" aria-label=\"Radio\"><svg width=\"24\" height=\"24\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\"><circle cx=\"12\" cy=\"12\" r=\"2\"/><path d=\"M12 1v2M12 21v2M4.22 4.22l1.42 1.42M18.36 18.36l1.42 1.42M1 12h2M21 12h2M4.22 19.78l1.42-1.42M18.36 5.64l1.42-1.42\"/></svg></a>\n            </div>\n        </div>\n    </div>\n</footer>\n<div class=\"footer-logo\"><img src=\"/brand-logo.png\" alt=\"Brand Logo\"></div>\n"
}

CMD_PALETTE_SCRIPT :: proc(site: ^Site) -> string {
	b := strings.builder_make(context.allocator)
	strings.write_string(&b, "<script>\nwindow.cmdPaletteItems = [\n    { title: \"Home\", url: \"/\", category: \"Navigation\" },\n    { title: \"Projects Index\", url: \"/projects/\", category: \"Navigation\" },\n    { title: \"About\", url: \"/about.html\", category: \"Navigation\" },\n    { title: \"Contact\", url: \"/contact.html\", category: \"Navigation\" }\n")
	for p in site.projects {
		strings.write_string(&b, "    ,{ title: \"")
		strings.write_string(&b, escape_html(p.title))
		strings.write_string(&b, "\", url: \"/projects/")
		strings.write_string(&b, p.id)
		strings.write_string(&b, "/\", category: \"Project\" }\n")
	}
	for tag in site.all_tags {
		strings.write_string(&b, "    ,{ title: \"#")
		strings.write_string(&b, tag)
		strings.write_string(&b, "\", url: \"/tags/")
		strings.write_string(&b, tag)
		strings.write_string(&b, ".html\", category: \"Tag\" }\n")
	}
	strings.write_string(&b, "];\n</script>\n")
	strings.write_string(&b, "<script src=\"/js/ascii-background.js\"></script>\n")
	strings.write_string(&b, "<script src=\"/js/visitor-notify.js\"></script>\n")
	strings.write_string(&b, "<script src=\"/js/command-palette.js\"></script>\n")
	return strings.to_string(b)
}

PICTO_FOR :: proc(id: string) -> string {
	switch id {
	case "walkie-talkie-webapp": return "/images/Picto/Telecom.png"
	case "my-first-self-hosted-ai-ml", "professional-experience", "key-partners-and-key-resources-kilo-code": return "/images/Picto/Settings.png"
	case "art-therapy-installation", "amos-van-gelder-gallery", "iseeshop-gallery": return "/images/Picto/Arts.png"
	case "amsterdam-floating-jagannath-temple", "fredriksson-bouwadvies-heraldry-study": return "/images/Picto/Public_Private.png"
	case "automated-publishing-and-signing", "03-Sign": return "/images/Picto/Print.png"
	case "ascii-art-studio", "kilo-liqu", "distributed-music-system", "zeromq-protocol-innovation": return "/images/Picto/Experiment.png"
	case: return ""
	}
}

// ======================== Escape ========================

escape_html :: proc(s: string) -> string {
	b := strings.builder_make(context.allocator)
	for r in s {
		switch r {
		case '<':  strings.write_string(&b, "&lt;")
		case '>':  strings.write_string(&b, "&gt;")
		case '&':  strings.write_string(&b, "&amp;")
		case '"':  strings.write_string(&b, "&quot;")
		case '\'': strings.write_string(&b, "&#39;")
		case:     strings.write_rune(&b, r)
		}
	}
	return strings.to_string(b)
}

// ======================== Markdown ========================

md_to_html :: proc(md: string) -> string {
	if md == "" { return "" }
	lines := strings.split_lines(md)
	b := strings.builder_make(context.allocator)
	in_list, in_p := false, false
	for line in lines {
		t := strings.trim_space(line)
		if t == "" { if in_p { strings.write_string(&b, "</p>\n"); in_p = false }; continue }
		is_html_block := strings.has_prefix(t, "<")
		if is_html_block {
			if in_p { strings.write_string(&b, "</p>\n"); in_p = false }
			strings.write_string(&b, t)
			strings.write_string(&b, "\n")
			continue
		}
		if strings.has_prefix(t, "### ") { if in_p { strings.write_string(&b, "</p>\n"); in_p = false }; strings.write_string(&b, "<h3>"); strings.write_string(&b, escape_html(t[4:])); strings.write_string(&b, "</h3>\n"); continue }
		if strings.has_prefix(t, "## ")  { if in_p { strings.write_string(&b, "</p>\n"); in_p = false }; strings.write_string(&b, "<h2>"); strings.write_string(&b, escape_html(t[3:])); strings.write_string(&b, "</h2>\n"); continue }
		if strings.has_prefix(t, "# ")   { if in_p { strings.write_string(&b, "</p>\n"); in_p = false }; strings.write_string(&b, "<h1>"); strings.write_string(&b, escape_html(t[2:])); strings.write_string(&b, "</h1>\n"); continue }
		if strings.has_prefix(t, "- ") || strings.has_prefix(t, "* ") {
			if !in_list { strings.write_string(&b, "<ul>\n"); in_list = true }
			strings.write_string(&b, "<li>"); strings.write_string(&b, inline_md(t[2:])); strings.write_string(&b, "</li>\n"); continue
		}
		if !in_p { strings.write_string(&b, "<p>"); in_p = true } else { strings.write_string(&b, " ") }
		strings.write_string(&b, inline_md(t))
	}
	if in_p { strings.write_string(&b, "</p>\n") }
	if in_list { strings.write_string(&b, "</ul>\n") }
	return strings.to_string(b)
}

inline_md :: proc(s: string) -> string {
	if !strings.contains_any(s, "*<[") { return escape_html(s) }
	b := strings.builder_make(context.allocator)
	i, n := 0, len(s)
	for i < n {
		c := s[i]
		if c == '*' && i+1 < n && s[i+1] == '*' {
			j := strings.index(s[i+2:], "**")
			if j >= 0 { j += i + 2; strings.write_string(&b, "<strong>"); strings.write_string(&b, inline_md(s[i+2:j])); strings.write_string(&b, "</strong>"); i = j + 2; continue }
		}
		if c == '*' {
			j := strings.index(s[i+1:], "*")
			if j >= 0 { j += i + 1; strings.write_string(&b, "<em>"); strings.write_string(&b, inline_md(s[i+1:j])); strings.write_string(&b, "</em>"); i = j + 1; continue }
		}
		if c == '!' && i+1 < n && s[i+1] == '[' {
			close := strings.index(s[i+2:], "]")
			if close >= 0 {
				close += i + 2
				if close + 1 < n && s[close + 1] == '(' {
					end := strings.index(s[close + 2:], ")")
					if end >= 0 {
						end += close + 2
						img_alt := strings.trim_space(s[i+2:close])
						img_src := escape_html(s[close+2:end])
						strings.write_string(&b, "<img src=\"")
						strings.write_string(&b, img_src)
						strings.write_string(&b, "\" alt=\"")
						strings.write_string(&b, escape_html(img_alt))
						strings.write_string(&b, "\" style=\"max-width:100%;height:auto;\">")
						i = end + 1
						continue
					}
				}
			}
		}
		if c == '[' {
			close := strings.index(s[i+1:], "]")
			if close >= 0 {
				close += i + 1
				if close+1 < n && s[close+1] == '(' {
					end := strings.index(s[close+2:], ")")
					if end >= 0 { end += close + 2; strings.write_string(&b, "<a href=\""); strings.write_string(&b, escape_html(s[close+2:end])); strings.write_string(&b, "\">"); strings.write_string(&b, escape_html(s[i+1:close])); strings.write_string(&b, "</a>"); i = end + 1; continue }
				}
			}
		}
		if c == '<' {
			j := strings.index(s[i+1:], ">")
			if j >= 0 { j += i + 1; tag := s[i:j+1]; if is_allowed_html(tag) { strings.write_string(&b, tag); i = j + 1; continue } }
		}
		strings.write_byte(&b, c); i += 1
	}
	return strings.to_string(b)
}

is_allowed_html :: proc(tag: string) -> bool {
	switch tag {
	case "<div", "</div", "<span", "</span", "<p", "</p", "<br", "<hr", "<strong", "</strong", "<em", "</em", "<a ", "</a>", "<ul", "</ul", "<ol", "</ol", "<li", "</li", "<h1", "</h1", "<h2", "</h2", "<h3", "</h3", "<img", "<iframe", "</iframe", "<video", "</video", "<source", "<svg", "</svg": return true
	}
	return false
}

// ======================== Parsing ========================

project_id_from_path :: proc(path: string) -> string {
	replaced, _ := strings.replace(path, "\\", "/", -1, context.allocator)
	parts := strings.split(replaced, "/", context.allocator)
	for p, i in parts {
		if p == "projects" && i+1 < len(parts) { return strings.trim_suffix(parts[i+1], filepath.ext(parts[i+1])) }
	}
	return strings.trim_suffix(filepath.base(path), filepath.ext(filepath.base(path)))
}

parse_string_list :: proc(raw: string) -> []string {
	if raw == "" { return nil }
	s := strings.trim_space(raw)
	s = strings.trim_suffix(s, "]"); s = strings.trim_prefix(s, "[")
	if s == raw { return nil }
	items := strings.split(s, ",", context.allocator)
	out := make([]string, len(items))
	for it, i in items {
		v := strings.trim_space(strings.trim_suffix(it, "\n"))
		for len(v) >= 2 && ((v[0] == '"' && v[len(v)-1] == '"') || (v[0] == '\'' && v[len(v)-1] == '\'')) { v = v[1 : len(v)-1]; v = strings.trim_space(v) }
		out[i] = v
	}
	return out
}

parse_date_str :: proc(s_: string) -> string {
	s := strings.trim_space(s_)
	if len(s) >= 10 { return s[:10] }
	return s
}

parse_file :: proc(path_: string, data: []byte) -> (path: string, meta: map[string]string, body: string, is_project: bool) {
	s := strings.trim_space(string(data))
	meta = make(map[string]string)
	body = s
	path = strings.clone(path_, context.allocator)
	if strings.has_prefix(s, "---") {
		parts := strings.split_n(s, "---", 3)
		if len(parts) >= 3 {
			raw := strings.trim_space(parts[1]); body = strings.trim_space(parts[2])
			for &line in strings.split_lines(raw) {
				line = strings.trim_space(line)
				if line == "" || strings.has_prefix(line, "#") { continue }
				if idx := strings.index(line, ":"); idx >= 0 {
					k := strings.trim_space(line[:idx])
					prev := meta[k]
					v := strings.trim_space(line[idx+1:])
					v = strings.trim_suffix(v, "\n")
					if len(v) >= 2 && ((v[0] == '"' && v[len(v)-1] == '"') || (v[0] == '\'' && v[len(v)-1] == '\'')) { v = v[1 : len(v)-1] }
					if prev == "" { meta[k] = v }
				}
			}
		}
	}
	is_project = strings.contains(path, "/projects/")
	return
}

scan_images :: proc(content_dir, project_id: string) -> []string {
	out := make([dynamic]string, 0, context.allocator)
	img_dir, _ := filepath.join({content_dir, "projects", project_id, "images"}, context.allocator)
	if !os.is_directory(img_dir) { return out[:] }
	w := os.walker_create(img_dir)
	defer os.walker_destroy(&w)
	for info in os.walker_walk(&w) {
		if info.type == .Directory { continue }
		ext := strings.to_lower(filepath.ext(info.name))
		if ext == ".png" || ext == ".jpg" || ext == ".jpeg" || ext == ".webp" || ext == ".gif" {
			append(&out, strings.clone(info.name, context.allocator))
		}
	}
	return out[:]
}

scan_pdfs :: proc(content_dir, project_id: string) -> []string {
	out := make([dynamic]string, 0, context.allocator)
	docs_dir, _ := filepath.join({content_dir, "projects", project_id, "documents"}, context.allocator)
	if !os.is_directory(docs_dir) { return out[:] }
	w := os.walker_create(docs_dir)
	defer os.walker_destroy(&w)
	for info in os.walker_walk(&w) {
		if info.type == .Directory { continue }
		ext := strings.to_lower(filepath.ext(info.name))
		if ext == ".pdf" {
			append(&out, strings.clone(info.name, context.allocator))
		}
	}
	return out[:]
}

scan_videos :: proc(raw: string) -> []Video {
	out := make([dynamic]Video, 0, context.allocator)
	lines := strings.split_lines(raw)
	in_videos := false
	current_url := ""
	current_title := ""
	for line in lines {
		t := strings.trim_space(line)
		if t == "videos:" {
			in_videos = true
			continue
		}
		if !in_videos {
			continue
		}
		if strings.has_prefix(t, "- url:") {
			current_url = strings.trim_space(strings.trim_suffix(strings.trim_prefix(t, "- url:"), "\n"))
			current_url = strings.trim_suffix(current_url, "\"")
			current_url = strings.trim_prefix(current_url, "\"")
			current_title = ""
			continue
		}
		if strings.has_prefix(t, "title:") {
			current_title = strings.trim_space(strings.trim_suffix(strings.trim_prefix(t, "title:"), "\n"))
			current_title = strings.trim_suffix(current_title, "\"")
			current_title = strings.trim_prefix(current_title, "\"")
			continue
		}
		if strings.has_prefix(t, "source:") {
			source := strings.trim_space(strings.trim_suffix(strings.trim_prefix(t, "source:"), "\n"))
			source = strings.trim_suffix(source, "\"")
			source = strings.trim_prefix(source, "\"")
			if current_url != "" && strings.contains(current_url, "youtube") {
				if current_title == "" { current_title = "YouTube Video" }
				if source == "" { source = "YouTube" }
				append(&out, Video{url = current_url, title = current_title, source = source})
				current_url = ""
			}
			continue
		}
		if len(t) > 0 && t[0] != '-' {
			in_videos = false
		}
	}
	if current_url != "" && strings.contains(current_url, "youtube") {
		if current_title == "" { current_title = "YouTube Video" }
		append(&out, Video{url = current_url, title = current_title, source = "YouTube"})
	}
	fmt.println("[videos] count", len(out))
	return out[:]
}

scan_links :: proc(raw: string) -> []Link {
	out := make([dynamic]Link, 0, context.allocator)
	lines := strings.split_lines(raw)
	in_links := false
	current_url := ""
	current_title := ""
	for line in lines {
		t := strings.trim_space(line)
		if t == "links:" {
			in_links = true
			continue
		}
		if !in_links {
			continue
		}
		if strings.has_prefix(t, "- title:") {
			current_title = strings.trim_space(strings.trim_prefix(t, "- title:"))
			for len(current_title) >= 2 && ((current_title[0] == '"' && current_title[len(current_title)-1] == '"') || (current_title[0] == '\'' && current_title[len(current_title)-1] == '\'')) {
				current_title = current_title[1 : len(current_title)-1]
				current_title = strings.trim_space(current_title)
			}
			current_url = ""
			continue
		}
		if strings.has_prefix(t, "url:") {
			current_url = strings.trim_space(strings.trim_prefix(t, "url:"))
			for len(current_url) >= 2 && ((current_url[0] == '"' && current_url[len(current_url)-1] == '"') || (current_url[0] == '\'' && current_url[len(current_url)-1] == '\'')) {
				current_url = current_url[1 : len(current_url)-1]
				current_url = strings.trim_space(current_url)
			}
			if current_title != "" && current_url != "" {
				append(&out, Link{title = current_title, url = current_url})
				current_title = ""
				current_url = ""
			}
			continue
		}
		if len(t) > 0 && t[0] != '-' && strings.contains(t, ":") && !strings.has_prefix(t, "url:") {
			in_links = false
		}
	}
	return out[:]
}

youtube_id :: proc(url: string) -> string {
	if strings.contains(url, "youtube.com/shorts/") {
		prefix := "youtube.com/shorts/"
		idx := strings.index(url, prefix)
		if idx >= 0 {
			rest := strings.trim_space(url[idx+len(prefix):])
			if len(rest) > 0 {
				return rest
			}
		}
		return ""
	}
	if strings.contains(url, "youtube.com/watch") {
		prefix := "v="
		idx := strings.index(url, prefix)
		if idx >= 0 {
			rest := strings.trim_space(url[idx+len(prefix):])
			q := strings.index(rest, "&")
			if q >= 0 { rest = rest[:q] }
			return rest
		}
	}
	return ""
}

// ======================== Site building ========================

load_content :: proc(content_dir: string) -> Site {
	site := Site{name = "KiloLiqu", url = "https://dev.wadiem.cloudns.be/", author = "Wadim Seminsky"}
	site.all_tags = make([dynamic]string, 0)
	w := os.walker_create(content_dir)
	defer os.walker_destroy(&w)
	for info in os.walker_walk(&w) {
		if p, err := os.walker_error(&w); err != nil { if p != "" { fmt.eprintln("walker error at", p, ":", err) }; continue }
		if info.type == .Directory { continue }
		ext := strings.to_lower(filepath.ext(info.name))
		if ext != ".md" && ext != ".markdown" { continue }
		data, err := os.read_entire_file_from_path(info.fullpath, context.allocator)
		if err != nil { continue }
		path, meta, body, is_proj := parse_file(info.fullpath, data)
		if is_proj {
			id := project_id_from_path(path)
			p := Project{id = id}
			p.title = meta["title"]; if p.title == "" { p.title = id }
			p.description = meta["description"]
			p.typ = meta["type"]
			p.status = meta["status"]
			p.location = meta["location"]
			p.featured = strings.to_lower(meta["featured"]) == "true"
			p.date_str = parse_date_str(meta["date"])
			p.content_html = md_to_html(body)
			p.tags = parse_string_list(meta["tags"])
			if p.tags == nil { p.tags = make([]string, 0) }
			p.images = scan_images(content_dir, id)
			p.pdfs = scan_pdfs(content_dir, id)
			p.videos = scan_videos(string(data))
			p.links = scan_links(string(data))
			fmt.println("[videos] project", id, "videos", len(p.videos))
			for tag in p.tags {
				exists := false
				for t in site.all_tags { if t == tag { exists = true; break } }
				if !exists { append(&site.all_tags, tag) }
			}
			p.thumbnail = PICTO_FOR(id)
			append(&site.projects, p)
		} else {
		slug := strings.trim_suffix(filepath.base(path), filepath.ext(filepath.base(path)))
		if slug != "" {
			append(&site.pages, Page{slug = slug, title = meta["title"], description = meta["description"], content_html = md_to_html(body)})
		}
		}
	}
	return site
}

// ======================== Render pages ========================

render_index :: proc(site: ^Site) -> string {
	b := strings.builder_make(context.allocator)
	strings.write_string(&b, "<!DOCTYPE html>\n<html>\n<head>\n    <meta charset=\"UTF-8\">\n    <title>Projects — ")
	strings.write_string(&b, site.name)
	strings.write_string(&b, "</title>\n    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">\n")
	strings.write_string(&b, "    <meta property=\"og:title\" content=\"Projects — ")
	strings.write_string(&b, site.name)
	strings.write_string(&b, "\">\n")
	strings.write_string(&b, "    <meta property=\"og:image\" content=\"https://dev.wadiem.cloudns.be/hero2.png\">\n")
	strings.write_string(&b, "    <meta property=\"og:type\" content=\"website\">\n")
	strings.write_string(&b, "    <meta name=\"twitter:card\" content=\"summary_large_image\">\n")
	strings.write_string(&b, "    <meta name=\"twitter:image\" content=\"https://dev.wadiem.cloudns.be/hero2.png\">\n")
	strings.write_string(&b, "    <link rel=\"icon\" href=\"/favicon.ico\" sizes=\"64x64 32x32 16x16\">\n    <link rel=\"stylesheet\" href=\"/css/style.css\">\n    <link rel=\"alternate\" type=\"application/rss+xml\" title=\"Portfolio Feed\" href=\"/atom.xml\">\n</head>\n<body>\n")
	strings.write_string(&b, NAV("projects"))
	strings.write_string(&b, "<div class=\"container\">\n<a href=\"/\" class=\"back-link\">← Home</a>\n<h1>Projects</h1>\n<div class=\"project-list\"><ul>\n")
	for p in site.projects {
		strings.write_string(&b, "        <li>\n            <div class=\"thumb-wrap\">")
		pic := PICTO_FOR(p.id)
		if pic != "" {
			strings.write_string(&b, "\n                <img src=\"")
			strings.write_string(&b, pic)
			strings.write_string(&b, "\" alt=\"")
			strings.write_string(&b, escape_html(p.title))
			strings.write_string(&b, "\" class=\"thumb-img\">\n")
		} else {
			strings.write_string(&b, "\n                <div style=\"width:100%;height:100%;display:flex;align-items:center;justify-content:center;background:#1a1a1e;border-radius:0;\"><svg width=\"20\" height=\"20\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"#2a2a2a\" stroke-width=\"1.5\"><rect x=\"3\" y=\"3\" width=\"18\" height=\"18\" rx=\"2\"/><path d=\"M3 9l4.5-3m0 0L12 3l4.5 3\"/><circle cx=\"10.5\" cy=\"10.5\" r=\"3\"/></svg></div>\n")
		}
		strings.write_string(&b, "            </div>\n            <div class=\"card-content\">\n                <div class=\"card-title\"><a href=\"/projects/")
		strings.write_string(&b, p.id)
		strings.write_string(&b, "/\">")
		strings.write_string(&b, escape_html(p.title))
		strings.write_string(&b, "</a></div>\n                <p class=\"card-desc\">")
		strings.write_string(&b, escape_html(p.description))
		strings.write_string(&b, "</p>\n")
		if len(p.tags) > 0 {
			strings.write_string(&b, "                <div class=\"card-tags\">")
			for tag in p.tags { strings.write_string(&b, "<span class=\"tag\">#"); strings.write_string(&b, tag); strings.write_string(&b, "</span>") }
			strings.write_string(&b, "</div>\n")
		}
		strings.write_string(&b, "            </div>\n        </li>\n")
	}
	strings.write_string(&b, "</ul></div>\n")
	strings.write_string(&b, "<div class=\"tag-cloud\">\n")
	for tag in site.all_tags { strings.write_string(&b, "<a href=\"/tags/"); strings.write_string(&b, tag); strings.write_string(&b, ".html\">#"); strings.write_string(&b, tag); strings.write_string(&b, "</a>") }
	strings.write_string(&b, "</div>\n</div>\n")
	strings.write_string(&b, FOOTER())
	strings.write_string(&b, CMD_PALETTE_SCRIPT(site))
	strings.write_string(&b, "</body>\n</html>")
	return strings.to_string(b)
}

render_project :: proc(p: Project, site: ^Site) -> string {
	b := strings.builder_make(context.allocator)
	strings.write_string(&b, "<!DOCTYPE html>\n<html>\n<head>\n    <meta charset=\"UTF-8\">\n    <title>")
	strings.write_string(&b, escape_html(p.title))
	strings.write_string(&b, " — My Portfolio</title>\n    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">\n    <meta name=\"description\" content=\"")
	strings.write_string(&b, escape_html(p.description))
	strings.write_string(&b, "\">\n")
	strings.write_string(&b, "    <meta property=\"og:title\" content=\"")
	strings.write_string(&b, escape_html(p.title))
	strings.write_string(&b, " — My Portfolio\">\n")
	strings.write_string(&b, "    <meta property=\"og:description\" content=\"")
	strings.write_string(&b, escape_html(p.description))
	strings.write_string(&b, "\">\n")
	strings.write_string(&b, "    <meta property=\"og:image\" content=\"https://dev.wadiem.cloudns.be/hero2.png\">\n")
	strings.write_string(&b, "    <meta property=\"og:type\" content=\"article\">\n")
	strings.write_string(&b, "    <meta name=\"twitter:card\" content=\"summary_large_image\">\n")
	strings.write_string(&b, "    <meta name=\"twitter:image\" content=\"https://dev.wadiem.cloudns.be/hero2.png\">\n")
	strings.write_string(&b, "    <link rel=\"icon\" href=\"/favicon.ico\" sizes=\"64x64 32x32 16x16\">\n    <link rel=\"stylesheet\" href=\"/css/style.css\">\n    <link rel=\"alternate\" type=\"application/rss+xml\" title=\"Portfolio Feed\" href=\"/atom.xml\">\n</head>\n<body>\n")
	if len(p.images) > 0 {
		strings.write_string(&b, "<div id=\"lightbox\" class=\"lightbox\" role=\"dialog\" aria-hidden=\"true\" aria-label=\"Image gallery\">\n    <button class=\"lightbox-close\" onclick=\"closeLightbox()\" aria-label=\"Close\">×</button>\n    <button class=\"lightbox-nav lightbox-prev\" onclick=\"prevImage()\" aria-label=\"Previous image\">‹</button>\n    <button class=\"lightbox-nav lightbox-next\" onclick=\"nextImage()\" aria-label=\"Next image\">›</button>\n    <div class=\"lightbox-content\"><div class=\"lightbox-media\"><img id=\"lightbox-img\" src=\"\" alt=\"\" class=\"lightbox-main-img\"><div id=\"lightbox-caption\" class=\"lightbox-caption\"></div><div id=\"lightbox-counter\" class=\"lightbox-counter\"></div></div><div class=\"lightbox-sidebar\"><h4>Image Details</h4><p id=\"lightbox-description\"></p><h4>Metadata</h4><p id=\"lightbox-metadata\"></p></div></div>\n</div>\n")
	}
	strings.write_string(&b, NAV("projects"))
	strings.write_string(&b, "<div class=\"container\">\n    <a href=\"/projects/\" class=\"back-link\">← Back to projects</a>\n    <h1 class=\"project-title\">")
	strings.write_string(&b, escape_html(p.title))
	strings.write_string(&b, "</h1>\n    <div class=\"project-meta\">")
	strings.write_string(&b, p.date_str)
	strings.write_string(&b, " · ")
	strings.write_string(&b, p.typ)
	if p.location != "" { strings.write_string(&b, " · "); strings.write_string(&b, p.location) }
	if p.featured { strings.write_string(&b, " <span class=\"featured-badge\">★ Featured</span>") }
	strings.write_string(&b, "</div>\n")
	if len(p.tags) > 0 {
		strings.write_string(&b, "    <div class=\"project-tags\">")
		for tag in p.tags { strings.write_string(&b, "<a href=\"/tags/"); strings.write_string(&b, tag); strings.write_string(&b, ".html\" class=\"tag\">#"); strings.write_string(&b, tag); strings.write_string(&b, "</a>") }
		strings.write_string(&b, "</div>\n")
	}
	if len(p.links) > 0 {
		strings.write_string(&b, "    <div class=\"links-section\">\n")
		for lnk in p.links {
			strings.write_string(&b, "        <a class=\"link-btn\" href=\"")
			strings.write_string(&b, escape_html(lnk.url))
			strings.write_string(&b, "\" target=\"_blank\" rel=\"noopener\">")
			strings.write_string(&b, escape_html(lnk.title))
			strings.write_string(&b, "</a>\n")
		}
		strings.write_string(&b, "    </div>\n")
	}
	strings.write_string(&b, "    <div class=\"project-content\"><div class=\"project-body\">")
	strings.write_string(&b, p.content_html)
	strings.write_string(&b, "</div></div>\n")
	if len(p.images) > 0 {
		strings.write_string(&b, "    <section class=\"scanned-gallery\"><h2>Images</h2><div class=\"gallery-grid\">\n")
		for img, idx in p.images {
			url, _ := strings.replace_all(img, " ", "%20")
			strings.write_string(&b, "        <div class=\"gallery-item\" onclick=\"openLightboxFromScanned(")
			strings.write_string(&b, fmt.aprintf("%d", idx))
			strings.write_string(&b, ")\" data-src=\"/images/")
			strings.write_string(&b, url)
			strings.write_string(&b, "\"><img src=\"/images/")
			strings.write_string(&b, url)
			strings.write_string(&b, "\" alt=\"")
			strings.write_string(&b, escape_html(img))
			strings.write_string(&b, "\"></div>\n")
		}
		strings.write_string(&b, "    </div></section>\n")
		strings.write_string(&b, "<script src=\"/js/lightbox.js\"></script>\n")
		strings.write_string(&b, "<script>\nwindow.lightboxImages = [\n")
		for img in p.images {
			url, _ := strings.replace_all(img, " ", "%20")
			strings.write_string(&b, "    { src: \"/images/")
			strings.write_string(&b, url)
			strings.write_string(&b, "\", alt: \"")
			strings.write_string(&b, escape_html(img))
			strings.write_string(&b, "\" },\n")
		}
		strings.write_string(&b, "];\n</script>\n")
	}
	fmt.println("[render] project", p.id, "videos", len(p.videos), "pdfs", len(p.pdfs))
	if len(p.pdfs) > 0 {
		strings.write_string(&b, "<section class=\"pdf-section\">\n<h2>Documents</h2>\n<div class=\"pdf-grid\">\n")
		for pdf in p.pdfs {
			strings.write_string(&b, "    <a class=\"pdf-item\" href=\"/projects/")
			strings.write_string(&b, p.id)
			strings.write_string(&b, "/documents/")
			strings.write_string(&b, escape_html(pdf))
			strings.write_string(&b, "\" target=\"_blank\" rel=\"noopener\">\n        <div class=\"pdf-cover\"><div class=\"pdf-label\">")
			strings.write_string(&b, escape_html(pdf))
			strings.write_string(&b, "</div></div>\n        <div class=\"pdf-actions\"><button type=\"button\" class=\"btn-secondary\" onclick=\"downloadPDF(event, '/projects/")
			strings.write_string(&b, p.id)
			strings.write_string(&b, "/documents/")
			strings.write_string(&b, escape_html(pdf))
			strings.write_string(&b, "')\">Download PDF</button></div>\n    </a>\n")
		}
		strings.write_string(&b, "</div>\n</section>\n")
	}
	if len(p.videos) > 0 {
		strings.write_string(&b, "<section class=\"scanned-gallery\"><h2>Videos</h2><div class=\"gallery-grid\">\n")
		for v in p.videos {
			thumb := ""
			vid := youtube_id(v.url)
			if vid != "" {
				thumb = fmt.aprintf("https://img.youtube.com/vi/%s/hqdefault.jpg", vid)
			}
			href := v.url
			if vid != "" {
				href = fmt.aprintf("https://www.youtube.com/watch?v=%s", vid)
			}
			strings.write_string(&b, "        <a class=\"gallery-item video-card\" href=\"")
			strings.write_string(&b, escape_html(href))
			strings.write_string(&b, "\" target=\"_blank\" rel=\"noopener\">\n            <img src=\"")
			if thumb != "" {
				strings.write_string(&b, escape_html(thumb))
			} else {
				strings.write_string(&b, "/images/")
				strings.write_string(&b, PICTO_FOR(p.id))
			}
			strings.write_string(&b, "\" alt=\"")
			strings.write_string(&b, escape_html(v.title))
			strings.write_string(&b, "\">\n            <span class=\"video-badge\">")
			strings.write_string(&b, escape_html(v.source))
			strings.write_string(&b, "</span>\n        </a>\n")
		}
		strings.write_string(&b, "    </div></section>\n")
	}
	strings.write_string(&b, "</div>\n")
	strings.write_string(&b, FOOTER())
	strings.write_string(&b, CMD_PALETTE_SCRIPT(site))
	strings.write_string(&b, "</body>\n</html>")
	return strings.to_string(b)
}

render_page :: proc(pg: Page, site: ^Site) -> string {
	b := strings.builder_make(context.allocator)
	strings.write_string(&b, "<!DOCTYPE html>\n<html>\n<head>\n    <meta charset=\"UTF-8\">\n    <title>")
	strings.write_string(&b, escape_html(pg.title))
	strings.write_string(&b, " — ")
	strings.write_string(&b, site.name)
	strings.write_string(&b, "</title>\n    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">\n")
	strings.write_string(&b, "    <meta name=\"description\" content=\"")
	strings.write_string(&b, escape_html(pg.description))
	strings.write_string(&b, "\">\n")
	if pg.slug == "index" {
		strings.write_string(&b, "    <meta property=\"og:title\" content=\"KiloLiqu, Usefull Software, Liquid code\">\n")
		strings.write_string(&b, "    <meta property=\"og:description\" content=\"")
		strings.write_string(&b, escape_html(pg.description))
		strings.write_string(&b, "\">\n")
		strings.write_string(&b, "    <meta property=\"og:image\" content=\"https://dev.wadiem.cloudns.be/hero2.png\">\n")
		strings.write_string(&b, "    <meta property=\"og:url\" content=\"https://dev.wadiem.cloudns.be\">\n")
		strings.write_string(&b, "    <meta property=\"og:type\" content=\"website\">\n")
		strings.write_string(&b, "    <meta name=\"twitter:card\" content=\"summary_large_image\">\n")
		strings.write_string(&b, "    <meta name=\"twitter:title\" content=\"KiloLiqu, Usefull Software, Liquid code\">\n")
		strings.write_string(&b, "    <meta name=\"twitter:description\" content=\"")
		strings.write_string(&b, escape_html(pg.description))
		strings.write_string(&b, "\">\n")
		strings.write_string(&b, "    <meta name=\"twitter:image\" content=\"https://dev.wadiem.cloudns.be/hero2.png\">\n")
	} else {
		strings.write_string(&b, "    <meta property=\"og:title\" content=\"")
		strings.write_string(&b, escape_html(pg.title))
		strings.write_string(&b, " — ")
		strings.write_string(&b, site.name)
		strings.write_string(&b, "\">\n")
		strings.write_string(&b, "    <meta property=\"og:description\" content=\"")
		strings.write_string(&b, escape_html(pg.description))
		strings.write_string(&b, "\">\n")
		strings.write_string(&b, "    <meta property=\"og:image\" content=\"https://dev.wadiem.cloudns.be/hero2.png\">\n")
		strings.write_string(&b, "    <meta property=\"og:type\" content=\"article\">\n")
		strings.write_string(&b, "    <meta name=\"twitter:card\" content=\"summary_large_image\">\n")
		strings.write_string(&b, "    <meta name=\"twitter:image\" content=\"https://dev.wadiem.cloudns.be/hero2.png\">\n")
	}
	strings.write_string(&b, "    <link rel=\"icon\" href=\"/favicon.ico\" sizes=\"64x64 32x32 16x16\">\n    <link rel=\"stylesheet\" href=\"/css/style.css\">\n</head>\n<body>\n")
	active_tab := "home"
	if pg.slug == "about" {
		active_tab = "about"
	} else if pg.slug == "contact" {
		active_tab = "contact"
	}
	strings.write_string(&b, NAV(active_tab))
	if pg.slug == "index" {
		strings.write_string(&b, "<div class=\"project-content home-page\">")
		strings.write_string(&b, pg.content_html)
		strings.write_string(&b, "</div>\n")
	} else {
		strings.write_string(&b, "<div class=\"container\">\n    <h1>")
		strings.write_string(&b, escape_html(pg.title))
		strings.write_string(&b, "</h1>\n    <div class=\"project-content\"><div class=\"project-body\">")
		strings.write_string(&b, pg.content_html)
		strings.write_string(&b, "</div></div>\n</div>\n")
	}
	strings.write_string(&b, FOOTER())
	strings.write_string(&b, CMD_PALETTE_SCRIPT(site))
	strings.write_string(&b, "</body>\n</html>")
	return strings.to_string(b)
}

render_tag_page :: proc(tag: string, projects: []Project, site: ^Site) -> string {
	b := strings.builder_make(context.allocator)
	strings.write_string(&b, "<!DOCTYPE html>\n<html>\n<head>\n    <meta charset=\"UTF-8\"><title>Tag: ")
	strings.write_string(&b, escape_html(tag))
	strings.write_string(&b, "</title>\n    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">\n    <link rel=\"icon\" href=\"/favicon.ico\" sizes=\"64x64 32x32 16x16\">\n    <link rel=\"stylesheet\" href=\"/css/style.css\">\n</head>\n<body>\n")
	strings.write_string(&b, NAV("projects"))
	strings.write_string(&b, "<div class=\"container\">\n    <h1>Projects tagged #")
	strings.write_string(&b, escape_html(tag))
	strings.write_string(&b, "</h1>\n    <div class=\"project-list\"><ul>\n")
	for p in projects {
		strings.write_string(&b, "    <li><div class=\"card-content\"><div class=\"card-title\"><a href=\"/projects/")
		strings.write_string(&b, p.id)
		strings.write_string(&b, "/\">")
		strings.write_string(&b, escape_html(p.title))
		strings.write_string(&b, "</a></div><p class=\"card-desc\">")
		strings.write_string(&b, escape_html(p.description))
		strings.write_string(&b, "</p></div></li>\n")
	}
	strings.write_string(&b, "</ul></div>\n</div>\n")
	strings.write_string(&b, FOOTER())
	strings.write_string(&b, CMD_PALETTE_SCRIPT(site))
	strings.write_string(&b, "</body>\n</html>")
	return strings.to_string(b)
}

render_type_page :: proc(typ: string, projects: []Project, site: ^Site) -> string {
	b := strings.builder_make(context.allocator)
	strings.write_string(&b, "<!DOCTYPE html>\n<html>\n<head>\n    <meta charset=\"UTF-8\"><title>Type: ")
	strings.write_string(&b, escape_html(typ))
	strings.write_string(&b, "</title>\n    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">\n    <link rel=\"icon\" href=\"/favicon.ico\" sizes=\"64x64 32x32 16x16\">\n    <link rel=\"stylesheet\" href=\"/css/style.css\">\n</head>\n<body>\n")
	strings.write_string(&b, NAV("projects"))
	strings.write_string(&b, "<div class=\"container\">\n    <h1>Projects of type: ")
	strings.write_string(&b, escape_html(typ))
	strings.write_string(&b, "</h1>\n    <div class=\"project-list\"><ul>\n")
	for p in projects {
		strings.write_string(&b, "    <li><div class=\"card-content\"><div class=\"card-title\"><a href=\"/projects/")
		strings.write_string(&b, p.id)
		strings.write_string(&b, "/\">")
		strings.write_string(&b, escape_html(p.title))
		strings.write_string(&b, "</a></div><p class=\"card-desc\">")
		strings.write_string(&b, escape_html(p.description))
		strings.write_string(&b, "</p></div></li>\n")
	}
	strings.write_string(&b, "</ul></div>\n</div>\n")
	strings.write_string(&b, FOOTER())
	strings.write_string(&b, CMD_PALETTE_SCRIPT(site))
	strings.write_string(&b, "</body>\n</html>")
	return strings.to_string(b)
}

// ======================== Atom Feed ========================

generate_atom :: proc(site: ^Site, out_dir: string) {
	b := strings.builder_make(context.allocator)
	now := "2026-01-01T00:00:00Z"
	updated := now
	
	strings.write_string(&b, "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n")
	strings.write_string(&b, "<feed xmlns=\"http://www.w3.org/2005/Atom\">\n")
	strings.write_string(&b, "  <id>https://dev.wadiem.cloudns.be/atom.xml</id>\n")
	strings.write_string(&b, "  <title>")
	strings.write_string(&b, site.name)
	strings.write_string(&b, "</title>\n  <updated>")
	strings.write_string(&b, updated)
	strings.write_string(&b, "</updated>\n  <link href=\"https://dev.wadiem.cloudns.be/atom.xml\" rel=\"self\"/>\n  <link href=\"https://dev.wadiem.cloudns.be/\"/>\n")
	strings.write_string(&b, "  <author><name>Wadim Seminsky</name></author>\n")
	
	for p in site.projects {
		link := fmt.aprintf("https://dev.wadiem.cloudns.be/projects/%s/", p.id)
		strings.write_string(&b, "  <entry>\n    <id>")
		strings.write_string(&b, link)
		strings.write_string(&b, "</id>\n    <title>")
		strings.write_string(&b, p.title)
		strings.write_string(&b, "</title>\n    <link href=\"")
		strings.write_string(&b, link)
		strings.write_string(&b, "\"/>\n    <updated>")
		strings.write_string(&b, p.date_str)
		strings.write_string(&b, "</updated>\n    <summary>")
		strings.write_string(&b, p.description)
		strings.write_string(&b, "</summary>\n  </entry>\n")
	}
	
	strings.write_string(&b, "</feed>")
	
	path := fmt.aprintf("%s/atom.xml", out_dir)
	_ = os.write_entire_file_from_string(path, strings.to_string(b))
}

// ======================== Assets ========================

copy_content_assets :: proc(content_dir, out_dir: string) {
	w := os.walker_create(content_dir)
	defer os.walker_destroy(&w)
	for info in os.walker_walk(&w) {
		if info.type == .Directory { continue }
		ext := strings.to_lower(filepath.ext(info.name))
		if ext == ".md" || ext == ".markdown" || ext == ".json" { continue }
		full := info.fullpath
		marker := "/content/"
		idx := strings.index(full, marker)
		if idx < 0 {
			marker = "\\content\\"
			idx = strings.index(full, marker)
		}
		if idx < 0 { continue }
		rel := full[idx + len(marker):]
		out, _ := filepath.join({out_dir, rel}, context.allocator)
		_ = os.make_directory_all(filepath.dir(out))
		data, err := os.read_entire_file_from_path(info.fullpath, context.allocator)
		if err != nil { fmt.eprintln("content copy read failed:", info.fullpath, err); continue }
		_ = os.write_entire_file_from_bytes(out, data)
	}
}

copy_static_files :: proc(out_dir: string) {
	w := os.walker_create("static")
	defer os.walker_destroy(&w)
	for info in os.walker_walk(&w) {
		if info.type == .Directory { continue }
		rel: string
		idx := strings.index(info.fullpath, "/static/")
		if idx == -1 {
			idx = strings.index(info.fullpath, "\\static\\")
		}
		if idx == -1 {
			rel = filepath.base(info.fullpath)
		} else {
			rel = info.fullpath[idx + 8:]
		}
		out, _ := filepath.join({out_dir, rel}, context.allocator)
		_ = os.make_directory_all(filepath.dir(out))
		data, err := os.read_entire_file_from_path(info.fullpath, context.allocator)
		if err != nil { fmt.eprintln("static read failed:", info.fullpath, err); continue }
		_ = os.write_entire_file_from_bytes(out, data)
	}
}

flatten_images :: proc(content_dir, out_dir: string) {
	w := os.walker_create(content_dir)
	defer os.walker_destroy(&w)
	for info in os.walker_walk(&w) {
		if info.type == .Directory { continue }
		ext := strings.to_lower(filepath.ext(info.name))
		if ext != ".png" && ext != ".jpg" && ext != ".jpeg" && ext != ".webp" && ext != ".svg" && ext != ".gif" { continue }
		if !strings.contains(info.fullpath, "projects") { continue }
		out, _ := filepath.join({out_dir, filepath.base(info.fullpath)}, context.allocator)
		data, err := os.read_entire_file_from_path(info.fullpath, context.allocator)
		if err != nil { continue }
		os.make_directory_all(filepath.dir(out))
		_ = os.write_entire_file_from_bytes(out, data)
	}
}

// ======================== Main ========================

main :: proc() {
	fmt.println("microfolio (Odin) building site")
	content_dir := "content"
	out_dir := "dist"
	os.remove_all(out_dir)
	os.make_directory_all(out_dir)
	site := load_content(content_dir)
	fmt.println("projects:", len(site.projects), "pages:", len(site.pages), "tags:", len(site.all_tags))

	// render projects index
	proj_idx := fmt.aprintf("%s/projects/index.html", out_dir)
	os.make_directory_all(fmt.aprintf("%s/projects", out_dir))
	_ = os.write_entire_file_from_string(proj_idx, render_index(&site))

	// render project pages
	for p in site.projects {
		pdir := fmt.aprintf("%s/projects/%s/", out_dir, p.id)
		os.make_directory_all(pdir)
		ppath := fmt.aprintf("%s/index.html", pdir)
		_ = os.write_entire_file_from_string(ppath, render_project(p, &site))
	}

	// render pages
	for pg in site.pages {
		pgpath := fmt.aprintf("%s/%s.html", out_dir, pg.slug)
		_ = os.write_entire_file_from_string(pgpath, render_page(pg, &site))
	}

	// render tag pages
	tags_dir := fmt.aprintf("%s/tags/", out_dir)
	os.make_directory_all(tags_dir)
	for tag in site.all_tags {
		matching := make([dynamic]Project, 0, context.allocator)
		for p in site.projects { for t in p.tags { if t == tag { append(&matching, p); break } } }
		tpath := fmt.aprintf("%s%s.html", tags_dir, tag)
		_ = os.write_entire_file_from_string(tpath, render_tag_page(tag, matching[:], &site))
	}

	// render type pages
	types_dir := fmt.aprintf("%s/types/", out_dir)
	os.make_directory_all(types_dir)
	types_map := make(map[string][dynamic]Project)
	for p in site.projects {
		typ := p.typ
		if typ != "" {
			if types_map[typ] == nil {
				types_map[typ] = make([dynamic]Project, 0, context.allocator)
			}
			append(&types_map[typ], p)
		}
	}
	for typ, projs in types_map {
		typ_path := fmt.aprintf("%s%s.html", types_dir, typ)
		_ = os.write_entire_file_from_string(typ_path, render_type_page(typ, projs[:], &site))
	}

	// copy content assets and static
	copy_content_assets(content_dir, out_dir)
	copy_static_files(out_dir)

	// flatten project images
	imdir := fmt.aprintf("%s/images", out_dir)
	flatten_images(content_dir, imdir)

	// generate atom feed
	generate_atom(&site, out_dir)

	fmt.println("done")
}
