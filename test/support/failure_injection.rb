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

# Makes one method of a shared object fail for the length of a block, to provoke an unexpected Error
# in a use case (UC18). Tests run in separate processes, so the change is never seen by another test.
module FailureInjection
  def failing(object, method_name, error)
    object.define_singleton_method(method_name) do |*args, **kwargs|
      raise(error.respond_to?(:call) ? error.call(*args, **kwargs) : error)
    end
    yield
  ensure
    object.singleton_class.remove_method(method_name) if object.singleton_methods(false).include?(method_name)
  end
end
