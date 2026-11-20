# frozen_string_literal: true

# name: discourse-custom-dictionary
# about: 在后台管理带类型的自定义字典（字符串、数字、布尔、数组、JSON），并提供只读 JSON API。
# version: 0.1.0
# authors: 徐晓伟
# url: https://cnb.cool/xuxiaowei.com.cn/discourse-custom-dictionary
# required_version: 3.2.0

enabled_site_setting :custom_dictionary_enabled

add_admin_route "custom_dictionary.title", "discourse-custom-dictionary", use_new_show_route: true

register_svg_icon "book" if respond_to?(:register_svg_icon)

register_asset "stylesheets/admin/custom-dictionary.scss", :admin

module ::DiscourseCustomDictionary
  PLUGIN_NAME = "discourse-custom-dictionary"
end

require_relative "lib/discourse_custom_dictionary/engine"
require_relative "lib/discourse_custom_dictionary/value"

after_initialize do
  require_relative "app/models/discourse_custom_dictionary/dictionary"
  require_relative "app/models/discourse_custom_dictionary/entry"
  require_relative "app/controllers/discourse_custom_dictionary/admin_controller"
  require_relative "app/controllers/discourse_custom_dictionary/public_controller"
end
