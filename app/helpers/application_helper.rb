# SessionReady: keep up regular practice on the tunes you play in sessions.
# Copyright (C) 2026 Graham Lee
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU Affero General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU Affero General Public License for more details.
#
# You should have received a copy of the GNU Affero General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

module ApplicationHelper
  DEFAULT_DESCRIPTION = "Keep up regular practice on the tunes you play in sessions."

  # Link-preview metadata. Pages override the defaults with content_for :title and :description.
  def open_graph_tags
    title = content_for(:title).presence || "SessionReady"
    description = content_for(:description).presence || DEFAULT_DESCRIPTION

    safe_join([
      tag.meta(name: "description", content: description),
      tag.meta(property: "og:type", content: "website"),
      tag.meta(property: "og:site_name", content: "SessionReady"),
      tag.meta(property: "og:locale", content: "en_GB"),
      tag.meta(property: "og:title", content: title),
      tag.meta(property: "og:description", content: description),
      # Leave the query string out, so every variant of a page shares one preview
      tag.meta(property: "og:url", content: "#{request.base_url}#{request.path}"),
      # Crawlers need an absolute URL for the image
      tag.meta(property: "og:image", content: "#{request.base_url}/og-image.png"),
      tag.meta(property: "og:image:type", content: "image/png"),
      tag.meta(property: "og:image:width", content: "1200"),
      tag.meta(property: "og:image:height", content: "630"),
      tag.meta(property: "og:image:alt", content: "SessionReady: #{DEFAULT_DESCRIPTION}"),
      tag.meta(name: "twitter:card", content: "summary_large_image")
    ], "\n")
  end

  def nav_link_to(label, path, section:)
    link_to label, path, aria: { current: ("page" if section.include?(controller_name)) }
  end

  # Decorative three-block gauge; always accompany it with the Confidence in words.
  def confidence_pips(confidence)
    tag.span(safe_join(Array.new(3) { tag.i }), class: "pips pips-#{confidence}", aria: { hidden: true })
  end
end
