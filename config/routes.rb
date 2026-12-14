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

Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "home#index"

  resources :registrations, only: %i[new create]
  resource :sign_in, only: %i[new create destroy]
  resource :credentials, only: %i[edit update]
  resource :account_deletion, only: %i[new create]
  resource :profile, only: %i[show update]
  resource :shortcut_preference, only: %i[update]
  resource :tunebook, only: %i[show]
  resource :tunebook_import, only: %i[new create]
  resources :tunes, only: %i[new create edit update destroy]
  resource :suggestion, only: %i[show]
  resource :dots, only: %i[show]
  resource :practice, only: %i[create]
  resource :skip, only: %i[create]
  resource :administration, only: %i[show] do
    # UC18: :id is the use case, as "UC09" or "Unattributed"; an Error Report is found by its number.
    resources :errors, only: %i[index show], controller: "error_overviews"
    resources :error_reports, only: %i[show]
    # UC19.
    resource :cache_performance, only: %i[show]
  end
end
