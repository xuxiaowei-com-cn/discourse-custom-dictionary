# frozen_string_literal: true

module ::DiscourseCustomDictionary
  class Dictionary < ActiveRecord::Base
    self.table_name = "custom_dictionaries"

    has_many :entries,
             class_name: "DiscourseCustomDictionary::Entry",
             dependent: :destroy,
             inverse_of: :dictionary

    validates :name,
              presence: true,
              uniqueness: { case_sensitive: false },
              format: {
                with: /\A[a-z0-9][a-z0-9_-]{0,63}\z/,
                message: "只能包含小写字母、数字、下划线和连字符，且必须以字母或数字开头",
              }
    validates :description, length: { maximum: 2000 }

    scope :publicly_visible, -> { where(is_public: true) }

    before_validation :normalize_name

    def entry_map
      entries.ordered.each_with_object({}) { |entry, map| map[entry.key] = entry.value }
    end

    private

    def normalize_name
      self.name = name.to_s.strip.downcase
    end
  end
end

# == Schema Information
#
# Table name: custom_dictionaries
#
#  id                  :bigint           not null, primary key
#  description         :text             default(""), not null
#  include_description :boolean          default(TRUE), not null
#  is_public           :boolean          default(TRUE), not null
#  name                :string           not null
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#
# Indexes
#
#  index_custom_dictionaries_on_name  (name) UNIQUE
#
