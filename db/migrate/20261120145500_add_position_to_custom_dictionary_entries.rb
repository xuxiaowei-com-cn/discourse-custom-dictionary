# frozen_string_literal: true

class AddPositionToCustomDictionaryEntries < ActiveRecord::Migration[8.0]
  def up
    add_column :custom_dictionary_entries, :position, :integer, null: false, default: 0
    add_index :custom_dictionary_entries,
              %i[dictionary_id position],
              name: "index_cd_entries_on_dictionary_and_position"

    # Preserve the previous alphabetical order for existing rows.
    execute <<~SQL
      WITH ranked AS (
        SELECT id,
               ROW_NUMBER() OVER (PARTITION BY dictionary_id ORDER BY key) - 1 AS new_position
        FROM custom_dictionary_entries
      )
      UPDATE custom_dictionary_entries
      SET position = ranked.new_position
      FROM ranked
      WHERE custom_dictionary_entries.id = ranked.id
    SQL
  end

  def down
    remove_index :custom_dictionary_entries, name: "index_cd_entries_on_dictionary_and_position"
    remove_column :custom_dictionary_entries, :position
  end
end
