# frozen_string_literal: true

require "nokogiri"

module MailerSvgHelper
  ALLOWED_SVG_TAGS = %w[
    svg g path circle ellipse rect line polyline polygon
    defs lineargradient radialgradient stop clippath mask title
  ].freeze

  ALLOWED_SVG_ATTRIBUTES = %w[
    xmlns viewbox width height fill fill-opacity fill-rule
    stroke stroke-width stroke-linecap stroke-linejoin stroke-dasharray stroke-opacity
    opacity d cx cy r rx ry x y x1 y1 x2 y2 points transform
    offset stop-color stop-opacity id style
  ].freeze

  STAMP_CATEGORY_COLORS = {
    "small-things" => { primary: "#8C4A2F", accent: "#6B3722" },
    "places-i-inhabit" => { primary: "#2D5A4C", accent: "#1F3E34" },
    "stored-thoughts" => { primary: "#4A3E6D", accent: "#352C4E" },
    "passage-of-time" => { primary: "#7C5329", accent: "#5B3D1E" }
  }.freeze

  DEFAULT_STAMP_COLORS = { primary: "#8C4A2F", accent: "#5C2C16" }.freeze

  def render_email_svg(raw_svg, size: 44, stroke_color: nil)
    root = parse_and_sanitize_svg(raw_svg, stroke_color: stroke_color)
    return nil unless root

    root["xmlns"] = "http://www.w3.org/2000/svg" if root.namespace.nil? && root["xmlns"].blank?
    root["width"] = size.to_s
    root["height"] = size.to_s
    root["style"] = "display: block; width: #{size}px; height: #{size}px;"

    ActiveSupport::SafeBuffer.new(
      root.to_xml(encoding: "UTF-8", save_with: Nokogiri::XML::Node::SaveOptions::AS_XML)
    )
  end

  def render_email_stamp(stamp, locale: I18n.locale, width: 84, height: 105)
    return nil if stamp.blank?

    category_slug = stamp.stamp_category&.slug.to_s
    colors = STAMP_CATEGORY_COLORS.fetch(category_slug, DEFAULT_STAMP_COLORS)
    primary = colors[:primary]
    accent = colors[:accent]
    stamp_name = stamp.localized_name(locale).to_s.strip.presence || stamp.slug.to_s
    display_name = stamp_name.length > 16 ? "#{stamp_name[0, 15]}…" : stamp_name

    icon_root = parse_and_sanitize_svg(stamp.svg_content, stroke_color: primary)
    return nil unless icon_root

    view_w = 120
    view_h = 150
    perf_path = stamp_perforation_path(view_w, view_h)

    doc = Nokogiri::XML::Document.new
    svg = Nokogiri::XML::Node.new("svg", doc)
    svg["xmlns"] = "http://www.w3.org/2000/svg"
    svg["viewBox"] = "0 0 #{view_w} #{view_h}"
    svg["width"] = width.to_s
    svg["height"] = height.to_s
    svg["role"] = "img"
    svg["aria-label"] = stamp_name
    svg["style"] = "display: block; width: #{width}px; height: #{height}px;"
    doc.root = svg

    title_node = Nokogiri::XML::Node.new("title", doc)
    title_node.content = stamp_name
    svg.add_child(title_node)

    # Outer scalloped perforated stamp paper matching StampPerforationFrame.tsx
    paper = Nokogiri::XML::Node.new("path", doc)
    paper["d"] = perf_path
    paper["fill"] = "#FAF9F5"
    paper["stroke"] = "#D8D2C2"
    paper["stroke-width"] = "1"
    svg.add_child(paper)

    # Double inner border colored by category primary
    outer_inner = Nokogiri::XML::Node.new("rect", doc)
    outer_inner["x"] = "8"
    outer_inner["y"] = "8"
    outer_inner["width"] = (view_w - 16).to_s
    outer_inner["height"] = (view_h - 16).to_s
    outer_inner["fill"] = "none"
    outer_inner["stroke"] = primary
    outer_inner["stroke-width"] = "1.2"
    outer_inner["opacity"] = "0.5"
    svg.add_child(outer_inner)

    inner_inner = Nokogiri::XML::Node.new("rect", doc)
    inner_inner["x"] = "11"
    inner_inner["y"] = "11"
    inner_inner["width"] = (view_w - 22).to_s
    inner_inner["height"] = (view_h - 22).to_s
    inner_inner["fill"] = "none"
    inner_inner["stroke"] = primary
    inner_inner["stroke-width"] = "0.6"
    inner_inner["opacity"] = "0.3"
    svg.add_child(inner_inner)

    # Top header row: TIME ECHO / POST
    brand_text = Nokogiri::XML::Node.new("text", doc)
    brand_text["x"] = "16"
    brand_text["y"] = "23"
    brand_text["font-family"] = "'Courier New', Courier, monospace"
    brand_text["font-size"] = "7.5"
    brand_text["font-weight"] = "600"
    brand_text["letter-spacing"] = "0.8"
    brand_text["fill"] = "#7A7268"
    brand_text.content = "TIME ECHO"
    svg.add_child(brand_text)

    post_text = Nokogiri::XML::Node.new("text", doc)
    post_text["x"] = "104"
    post_text["y"] = "23"
    post_text["text-anchor"] = "end"
    post_text["font-family"] = "'Courier New', Courier, monospace"
    post_text["font-size"] = "7.5"
    post_text["font-weight"] = "700"
    post_text["fill"] = primary
    post_text.content = "POST"
    svg.add_child(post_text)

    # Nested sanitized icon SVG centered inside the frame
    nested_icon = icon_root.dup(1)
    nested_icon["x"] = "28"
    nested_icon["y"] = "38"
    nested_icon["width"] = "64"
    nested_icon["height"] = "64"
    nested_icon.delete("style")
    svg.add_child(nested_icon)

    # Bottom divider line + localized stamp name in category accent
    divider = Nokogiri::XML::Node.new("line", doc)
    divider["x1"] = "16"
    divider["y1"] = "121"
    divider["x2"] = "104"
    divider["y2"] = "121"
    divider["stroke"] = primary
    divider["stroke-width"] = "0.7"
    divider["opacity"] = "0.25"
    svg.add_child(divider)

    caption = Nokogiri::XML::Node.new("text", doc)
    caption["x"] = "60"
    caption["y"] = "132"
    caption["text-anchor"] = "middle"
    caption["font-family"] = "'Courier New', Courier, monospace"
    caption["font-size"] = "7.5"
    caption["font-weight"] = "700"
    caption["fill"] = accent
    caption.content = display_name.upcase
    svg.add_child(caption)

    ActiveSupport::SafeBuffer.new(
      svg.to_xml(encoding: "UTF-8", save_with: Nokogiri::XML::Node::SaveOptions::AS_XML)
    )
  end

  private

  def parse_and_sanitize_svg(raw_svg, stroke_color: nil)
    return nil if raw_svg.blank?

    svg_str = raw_svg.to_s.strip
    return nil unless svg_str.start_with?("<svg") && svg_str.end_with?("</svg>")
    return nil if svg_str.match?(SvgMarkupValidator::FORBIDDEN_PATTERN)

    svg_str = svg_str.gsub("currentColor", stroke_color) if stroke_color.present?

    doc = Nokogiri::XML::Document.parse(svg_str) do |config|
      config.nonet.noent
    end
    root = doc.root
    return nil unless root && root.name.downcase == "svg"

    sanitize_svg_node(root)
    root
  rescue Nokogiri::XML::SyntaxError
    nil
  end

  def stamp_perforation_path(width, height, radius = 2.8, corner = 6.5, spacing = 12.0)
    top_width = width - (2 * corner)
    num_top = [ 1, (top_width / spacing).round ].max
    top_step = top_width / num_top

    path = +"M #{corner} 0"
    num_top.times do |i|
      center = corner + ((i + 0.5) * top_step)
      path << format(" L %.2f 0 A %.2f %.2f 0 0 0 %.2f 0", center - radius, radius, radius, center + radius)
    end
    path << " L #{width} 0"

    right_height = height - (2 * corner)
    num_right = [ 1, (right_height / spacing).round ].max
    right_step = right_height / num_right
    num_right.times do |i|
      center = corner + ((i + 0.5) * right_step)
      path << format(" L %d %.2f A %.2f %.2f 0 0 0 %d %.2f", width, center - radius, radius, radius, width, center + radius)
    end
    path << " L #{width} #{height}"

    num_top.times do |i|
      center = width - corner - ((i + 0.5) * top_step)
      path << format(" L %.2f %d A %.2f %.2f 0 0 0 %.2f %d", center + radius, height, radius, radius, center - radius, height)
    end
    path << " L 0 #{height}"

    num_right.times do |i|
      center = height - corner - ((i + 0.5) * right_step)
      path << format(" L 0 %.2f A %.2f %.2f 0 0 0 0 %.2f", center + radius, radius, radius, center - radius)
    end
    path << " Z"
  end

  def sanitize_svg_node(node)
    node.children.each do |child|
      next unless child.element?

      unless ALLOWED_SVG_TAGS.include?(child.name.downcase)
        child.remove
        next
      end

      sanitize_svg_attributes(child)
      sanitize_svg_node(child)
    end

    sanitize_svg_attributes(node)
  end

  def sanitize_svg_attributes(node)
    node.attribute_nodes.each do |attr|
      name = attr.name.downcase
      value = attr.value.to_s

      if !ALLOWED_SVG_ATTRIBUTES.include?(name) ||
         name.start_with?("on") ||
         value.match?(/(?:javascript|data):|https?:\/\//i)
        attr.remove
      end
    end
  end
end
