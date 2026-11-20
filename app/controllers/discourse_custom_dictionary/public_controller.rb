# frozen_string_literal: true

module ::DiscourseCustomDictionary
  class PublicController < ::ApplicationController
    requires_plugin "discourse-custom-dictionary"

    skip_before_action :check_xhr, raise: false
    skip_before_action :preload_json, raise: false
    skip_before_action :verify_authenticity_token, raise: false
    # Public dictionaries are readable without login when the setting allows
    # it; do not let the site-wide login_required filter swallow the API.
    skip_before_action :redirect_to_login_if_required, raise: false
    skip_before_action :block_if_requires_login, raise: false
    skip_before_action :redirect_to_profile_if_required, raise: false

    before_action :ensure_readable

    def index
      dictionaries = visible_dictionaries.includes(:entries).order(:name)
      render json: {
               dictionaries:
                 dictionaries.map do |dictionary|
                   result = {
                     name: dictionary.name,
                     entry_count: dictionary.entries.size,
                     created_at: dictionary.created_at.iso8601,
                     updated_at: dictionary.updated_at.iso8601,
                   }
                   result[:description] = dictionary.description if dictionary.include_description
                   result
                 end,
             }
    end

    def show
      dictionary = visible_dictionaries.find_by(name: params[:name].to_s.downcase)
      raise Discourse::NotFound if dictionary.nil?

      result = {
        name: dictionary.name,
        created_at: dictionary.created_at.iso8601,
        entries:
          dictionary
            .entries
            .order(:key)
            .map { |entry| { key: entry.key, value_type: entry.value_type, value: entry.value } },
        updated_at: dictionary.updated_at.iso8601,
      }
      result[:description] = dictionary.description if dictionary.include_description
      render json: result
    end

    private

    # Normally only dictionaries with their own "public" flag are readable.
    # The site-wide switch is an explicit admin opt-in that exposes every
    # dictionary, including ones whose per-dictionary flag is off.
    def visible_dictionaries
      if SiteSetting.custom_dictionary_public_all
        Dictionary.all
      else
        Dictionary.publicly_visible
      end
    end

    # A dictionary marked "public" is still hidden from anonymous visitors when
    # the site has turned off public reads. The flag is about discoverability,
    # not about bypassing the site's login requirement.
    def ensure_readable
      return if SiteSetting.custom_dictionary_public_read
      return if current_user.present?

      raise Discourse::InvalidAccess
    end
  end
end
