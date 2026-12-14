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

# UC18: weave the ErrorAttributionAspect into the contexts, and record unhandled Errors.
#
# Weaving happens as Zeitwerk loads each context (and again when development reloads it), so nothing
# in the domain refers to error reporting beyond the USE_CASE each context declares. The constants
# are looked up when the callbacks run, not here, so that reloading picks up their new versions.
Rails.autoloaders.main.on_load do |constant_path, value, _absolute_path|
  if constant_path.include?("::Contexts::") && Monitoring::ErrorAttributionAspect.context_join_point?(constant_path, value)
    Monitoring::ErrorAttributionAspect.weave_context(value)
  end
end

Rails.error.subscribe(
  Class.new do
    def report(error, **)
      Monitoring::UnhandledErrorRecorder.default.report(error, **)
    end
  end.new
)
