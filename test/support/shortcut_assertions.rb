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

# The markup by which a view offers Shortcuts to the practice-shortcuts Stimulus
# controller (data-*) and to assistive technology (aria-keyshortcuts).
module ShortcutAssertions
  ANY_SHORTCUT = "[aria-keyshortcuts], [data-shortcut], [data-controller='practice-shortcuts']"

  def assert_shortcut(key, on: nil, **equality)
    assert_select(
      "#{on}[data-practice-shortcuts-target='action'][data-shortcut=?][aria-keyshortcuts=?]",
      key, key, { count: 1, **equality }
    )
  end

  def assert_no_shortcut(key)
    assert_select("[data-shortcut=?], [aria-keyshortcuts=?]", key, key, count: 0)
  end

  def assert_handles_shortcuts
    assert_select(
      "[data-controller='practice-shortcuts'][data-action='keydown@window->practice-shortcuts#handleKeydown']",
      count: 1
    )
  end

  def assert_no_shortcuts
    assert_select(ANY_SHORTCUT, count: 0)
  end
end
