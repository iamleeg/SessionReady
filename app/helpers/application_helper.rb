module ApplicationHelper
  def nav_link_to(label, path, section:)
    link_to label, path, aria: { current: ("page" if section.include?(controller_name)) }
  end

  # Decorative three-block gauge; always accompany it with the Confidence in words.
  def confidence_pips(confidence)
    tag.span(safe_join(Array.new(3) { tag.i }), class: "pips pips-#{confidence}", aria: { hidden: true })
  end
end
