# frozen_string_literal: true

module ::DiscourseCustomDictionary
  class Entry < ActiveRecord::Base
    self.table_name = "custom_dictionary_entries"

    belongs_to :dictionary,
               class_name: "DiscourseCustomDictionary::Dictionary",
               inverse_of: :entries,
               touch: true

    validates :key,
              presence: true,
              length: { maximum: 120 },
              uniqueness: { scope: :dictionary_id, case_sensitive: false }
    validates :value_type, inclusion: { in: Value::TYPES }
    validates :position,
              numericality: { only_integer: true, greater_than_or_equal_to: 0 }

    scope :ordered, -> { order(:position, :key) }

    before_validation :normalize_key
    before_validation :normalize_value,
                      if: -> { new_record? || will_save_change_to_value? || will_save_change_to_value_type? }

    def value_text
      Value.to_text(value_type, value)
    end

    private

    def normalize_key
      self.key = key.to_s.strip
    end

    def normalize_value
      self.value = Value.normalize(value_type, value)
    rescue Value::Error => e
      errors.add(:value, I18n.t("custom_dictionary.errors.#{e.reason}", default: e.message))
    end
  end
end

# == Schema Information
#
# Table name: custom_dictionary_entries
#
#  id            :bigint           not null, primary key
#  key           :string           not null
#  position      :integer          default(0), not null
#  value         :jsonb            not null
#  value_type    :string           default("string"), not null
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  dictionary_id :bigint           not null
#
# Indexes
#
#  index_cd_entries_on_dictionary_and_position                    (dictionary_id,position)
#  index_custom_dictionary_entries_on_dictionary_id               (dictionary_id)
#  index_custom_dictionary_entries_on_dictionary_id_and_key       (dictionary_id,key) UNIQUE
#
