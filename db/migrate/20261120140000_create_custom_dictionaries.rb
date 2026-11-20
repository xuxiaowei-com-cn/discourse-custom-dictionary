# frozen_string_literal: true

class CreateCustomDictionaries < ActiveRecord::Migration[8.0]
  def change
    create_table :custom_dictionaries do |t|
      t.string :name, null: false
      t.text :description, null: false, default: ""
      t.boolean :is_public, null: false, default: true
      t.timestamps
    end

    add_index :custom_dictionaries, :name, unique: true

    create_table :custom_dictionary_entries do |t|
      t.bigint :dictionary_id, null: false
      t.string :key, null: false
      t.string :value_type, null: false, default: "string"
      t.jsonb :value, null: false
      t.timestamps
    end

    add_index :custom_dictionary_entries, :dictionary_id
    add_index :custom_dictionary_entries, %i[dictionary_id key], unique: true
  end
end
