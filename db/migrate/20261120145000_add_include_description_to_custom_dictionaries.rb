# frozen_string_literal: true

class AddIncludeDescriptionToCustomDictionaries < ActiveRecord::Migration[8.0]
  def change
    add_column :custom_dictionaries,
               :include_description,
               :boolean,
               null: false,
               default: true
  end
end
