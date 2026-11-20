# discourse-custom-dictionary

在 Discourse 后台管理**带类型的自定义字典**，供其他插件、主题或客户端通过只读 JSON API 读取。

每个字典由若干「键 → 值」组成，值可以是：

| 类型 | 存储 / API 返回 | 后台填写示例 |
| --- | --- | --- |
| `string` | 字符串 | `hello` |
| `number` | 数字（整数或小数） | `42` / `3.14` |
| `boolean` | `true` / `false` | `true` |
| `array` | JSON 数组（元素为字符串 / 数字 / 布尔） | `["a", "b"]`，也可以每行一个 / 逗号分隔 |
| `json` | 任意 JSON 对象或数组 | `{"limit": 10, "tags": ["a"]}` |

## 功能

- 后台「插件 → 自定义字典」页面：新建 / 编辑 / 删除字典，条目可上移 / 下移排序。
- 每个字典有独立的标识、说明、「公开读取」和「返回说明」开关。
- 值按选择的类型校验并保存为 `jsonb`，API 返回真实类型，不是字符串。
- 只读公共 API：列出公开字典、按标识读取一个字典的全部键值。
- 支持多个字典，键在同一个字典内唯一。
- 所有写操作只允许管理员；读取按「公开」开关和站点设置控制。

## 安装

把插件放进 Discourse 的 `plugins` 目录，例如：

```bash
cd /var/www/discourse/plugins
git clone https://cnb.cool/xuxiaowei.com.cn/discourse-custom-dictionary.git
```

重建镜像或重启 web 进程，然后：

1. 后台 → 插件 → `discourse-custom-dictionary` → 打开 `custom_dictionary_enabled`。
2. 后台 → 插件 → 自定义字典（或直接访问 `/admin/plugins/discourse-custom-dictionary/custom-dictionary`）。

## 后台使用

1. 点「新建字典」，填写：
   - **标识**：用于 API 路径，只能包含小写字母、数字、`_`、`-`，例如 `homepage`、`moderation_words`。
   - **说明**：可选，管理后台始终可见；是否通过公共 API 返回由「返回说明」控制。
   - **公开读取**：打开后公共 API 详情才能读到；关闭后只有管理员在后台能看到。
   - **返回说明**：打开时公共 API 返回 `description`；关闭时省略该字段，后台仍显示。
2. 点「添加条目」，填写键、选择类型、填写值；用条目右侧的 ↑ / ↓ 调整顺序。
3. 点「保存」。保存时会整体替换这个字典的条目；空键的行会被忽略。
4. 删除字典会连同全部条目一起删除，无法撤销。

## 设置

| 设置 | 默认值 | 说明 |
| --- | --- | --- |
| `custom_dictionary_enabled` | 关闭 | 插件总开关。关闭后 API 与后台页面不可用 |
| `custom_dictionary_public_read` | 开启 | 是否允许未登录用户读取字典；关闭后需要登录 |
| `custom_dictionary_public_all` | **关闭** | 控制 `/custom-dictionaries.json` 是否返回数据；关闭时返回空列表，开启后仍只列出「公开读取」的字典 |

## 只读 API

### 列出公开字典

```http
GET /custom-dictionaries.json
```

```json
{
  "dictionaries": [
    {
      "name": "homepage",
      "description": "首页展示配置",
      "entry_count": 3,
      "created_at": "2026-11-20T00:00:00Z",
      "updated_at": "2026-11-21T00:00:00Z"
    }
  ]
}
```

### 读取一个字典

```http
GET /custom-dictionaries/homepage.json
```

```json
{
  "name": "homepage",
  "description": "首页展示配置",
  "entries": [
    { "key": "title", "value_type": "string", "value": "欢迎" },
    { "key": "limit", "value_type": "number", "value": 10 },
    { "key": "enabled", "value_type": "boolean", "value": true },
    { "key": "tags", "value_type": "array", "value": ["a", "b"] },
    { "key": "layout", "value_type": "json", "value": { "columns": 2 } }
  ],
  "created_at": "2026-11-20T00:00:00Z",
  "updated_at": "2026-11-21T00:00:00Z"
}
```

- `/custom-dictionaries.json` 受站点设置 `custom_dictionary_public_all` 控制：默认关闭时返回 `{"dictionaries":[]}`；开启后只列出「公开读取」的字典。
- `/custom-dictionaries/<标识>.json` 始终只返回「公开读取」的字典；非公开字典返回 404，不受列表开关影响。
- 关闭某个字典的「返回说明」后，公共 API 的 `description` 字段会被省略（不是空字符串）。
- 字典不存在、插件未启用或标识为空时返回 404。
- `custom_dictionary_public_read` 关闭且当前未登录时返回 403。
- 条目按后台设置的顺序（`position`）返回，新条目追加到末尾；值保持 `jsonb` 里的真实类型。
- `created_at` / `updated_at` 都是 UTC ISO 8601 时间。

## 管理 API（仅管理员）

后台页面使用下面的接口；写操作需要管理员登录与 CSRF token（Discourse 后台 AJAX 已处理）。

| 方法 | 路径 | 说明 |
| --- | --- | --- |
| `GET` | `/admin/plugins/discourse-custom-dictionary/api/dictionaries.json` | 全部字典（含非公开）与条目 |
| `POST` | `/admin/plugins/discourse-custom-dictionary/api/dictionaries.json` | 新建；请求体 `dictionary[...]` |
| `PATCH` | `/admin/plugins/discourse-custom-dictionary/api/dictionaries/{id}.json` | 更新；条目整体替换 |
| `DELETE` | `/admin/plugins/discourse-custom-dictionary/api/dictionaries/{id}.json` | 删除字典及其条目 |

保存请求里的条目格式：

```json
{
  "dictionary": {
    "name": "homepage",
    "description": "首页展示配置",
    "public": true,
    "include_description": true,
    "entries": [
      { "key": "title", "value_type": "string", "value": "欢迎" },
      { "key": "limit", "value_type": "number", "value": "10" }
    ]
  }
}
```

`value` 是后台编辑器里的文本，服务端按 `value_type` 解析；数组 / JSON 也可以直接传数组 / 对象。

## 数据表

- `custom_dictionaries`：`name`（唯一）、`description`、`is_public`、`include_description`、时间戳。
- `custom_dictionary_entries`：`dictionary_id`、`key`、`value_type`、`value`（jsonb）、`position`、时间戳；`[dictionary_id, key]` 唯一。

删除字典会级联删除条目。

## 开发

```bash
# Ruby 语法
for f in plugin.rb lib/**/*.rb app/**/*.rb db/migrate/*.rb; do ruby -c "$f"; done

# YAML
ruby -ryaml -e 'ARGV.each { |f| YAML.safe_load(File.read(f)) }' config/settings.yml config/locales/*.yml
```

插件包含 Discourse 的 RSpec 用例时可放在 `spec/` 下，按 Discourse 插件测试方式运行。

## 已知边界

- 只提供「键 → 单个值」，不提供嵌套字典类型；需要嵌套时用 `json` 类型。
- 数组元素只允许字符串 / 数字 / 布尔，不允许嵌套对象或数组；复杂结构请用 `json`。
- 保存时整体替换条目；没有逐条增删的独立 API。
- 值大小限制：数组最多 1000 项，JSON 最多 64 KB。
- 非公开字典不会出现在公共 API；管理员页面始终能看到全部。

## License

[Apache License 2.0](LICENSE)
