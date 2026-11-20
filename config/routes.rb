# frozen_string_literal: true

DiscourseCustomDictionary::Engine.routes.draw do
  resources :dictionaries, controller: "admin", only: %i[index create update destroy]
end

Discourse::Application.routes.draw do
  scope "/admin/plugins/discourse-custom-dictionary", constraints: AdminConstraint.new do
    get "/custom-dictionary(/*path)" => "discourse_custom_dictionary/admin#page"
  end

  mount ::DiscourseCustomDictionary::Engine,
        at: "/admin/plugins/discourse-custom-dictionary/api"

  # Read-only API for other plugins and clients. Public dictionaries are
  # readable without staff access; writes are admin-only under /admin.
  get "/custom-dictionaries" => "discourse_custom_dictionary/public#index"
  get "/custom-dictionaries/:name" => "discourse_custom_dictionary/public#show"
end
