# frozen_string_literal: true

module ::DiscourseCustomDictionary
  class AdminController < ::Admin::AdminController
    requires_plugin "discourse-custom-dictionary"

    # Serves the Ember admin route. The route map and template live in
    # admin/assets/javascripts; this action only makes the URL addressable.
    def page
      respond_to do |format|
        format.html { render body: nil }
        format.json { raise Discourse::NotFound }
      end
    end

    def index
      dictionaries = Dictionary.includes(:entries).order(:name)
      render json: { dictionaries: dictionaries.map { |dictionary| serialize_dictionary(dictionary) } }
    end

    def create
      persist(Dictionary.new)
    end

    def update
      dictionary = Dictionary.find(params[:id])
      persist(dictionary)
    rescue ActiveRecord::RecordNotFound
      raise Discourse::NotFound
    end

    def destroy
      dictionary = Dictionary.find(params[:id])
      dictionary.destroy!
      render json: { success: true }
    rescue ActiveRecord::RecordNotFound
      raise Discourse::NotFound
    end

    private

    def dictionary_params
      params.require(:dictionary).permit(
        :name,
        :description,
        :public,
        :include_description,
        entries: %i[key value_type value],
      )
    end

    def persist(dictionary)
      attributes = dictionary_params
      entries = normalized_entries(attributes[:entries])

      Dictionary.transaction do
        dictionary.name = attributes[:name]
        dictionary.description = attributes[:description].to_s
        dictionary.is_public = ActiveModel::Type::Boolean.new.cast(attributes[:public])
        unless attributes[:include_description].nil?
          dictionary.include_description =
            ActiveModel::Type::Boolean.new.cast(attributes[:include_description])
        end
        dictionary.save!

        dictionary.entries.destroy_all
        entries.each_with_index do |entry, index|
          dictionary.entries.create!(
            key: entry["key"],
            value_type: entry["value_type"],
            value: entry["value"],
            position: index,
          )
        end
      end

      render json: { dictionary: serialize_dictionary(dictionary.reload) }
    rescue ActiveRecord::RecordInvalid => e
      render_json_error(e.record.errors.full_messages.join("；"), status: 422)
    rescue ActionController::ParameterMissing
      render_json_error(I18n.t("custom_dictionary.errors.invalid_payload"), status: 400)
    end

    # The admin UI sends an array of objects. Strong Parameters returns
    # ActionController::Parameters for each object; convert them to plain
    # hashes and drop empty rows (the editor always starts a new row blank).
    def normalized_entries(raw_entries)
      # jQuery (used by the admin UI) serializes an array of objects as
      # dictionary[entries][0][key]=..., so Rails gives us a Hash keyed by
      # "0", "1", ... instead of an Array. Accept both shapes.
      entries =
        if raw_entries.respond_to?(:values) && !raw_entries.is_a?(Array)
          raw_entries.values
        else
          Array(raw_entries)
        end

      entries
        .filter_map do |entry|
          hash = entry.respond_to?(:to_unsafe_h) ? entry.to_unsafe_h : entry
          hash if hash.is_a?(Hash)
        end
        .select { |entry| entry["key"].to_s.strip.present? }
    end

    def serialize_dictionary(dictionary)
      {
        id: dictionary.id,
        name: dictionary.name,
        description: dictionary.description,
        public: dictionary.is_public,
        include_description: dictionary.include_description,
        entries_count: dictionary.entries.size,
        entries:
          dictionary
            .entries
            .ordered
            .map do |entry|
              {
                id: entry.id,
                key: entry.key,
                value_type: entry.value_type,
                value: entry.value,
                value_text: entry.value_text,
              }
            end,
        created_at: dictionary.created_at.iso8601,
        updated_at: dictionary.updated_at.iso8601,
      }
    end
  end
end
