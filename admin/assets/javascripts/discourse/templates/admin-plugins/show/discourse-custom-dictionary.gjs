import { fn } from "@ember/helper";
import { on } from "@ember/modifier";
import DPageSubheader from "discourse/ui-kit/d-page-subheader";
import dFormatDate from "discourse/ui-kit/helpers/d-format-date";
import { i18n } from "discourse-i18n";

export default <template>
  <section class="admin-detail custom-dictionary">
    <DPageSubheader
      @titleLabel={{i18n "custom_dictionary.title"}}
      @descriptionLabel={{i18n "custom_dictionary.description"}}
    >
      <:actions as |actions|>
        <actions.Default
          @action={{@controller.newDictionary}}
          @icon="plus"
          @label="custom_dictionary.new"
        />
        <actions.Default
          @action={{@controller.save}}
          @icon="check"
          @label="custom_dictionary.save"
        />
      </:actions>
    </DPageSubheader>

    <div class="custom-dictionary__api">
      <h3>{{i18n "custom_dictionary.api_title"}}</h3>
      <p class="control-instructions">
        {{i18n "custom_dictionary.api_description"}}
      </p>
      <div class="custom-dictionary__api-links">
        <a
          class="custom-dictionary__api-link"
          href="/custom-dictionaries.json"
          target="_blank"
          rel="noopener noreferrer"
        >
          <code>/custom-dictionaries.json</code>
          <span>{{i18n "custom_dictionary.api_all"}}</span>
        </a>
        {{#if @controller.selectedApiUrl}}
          <a
            class="custom-dictionary__api-link"
            href={{@controller.selectedApiUrl}}
            target="_blank"
            rel="noopener noreferrer"
          >
            <code>{{@controller.selectedApiUrl}}</code>
            <span>{{i18n "custom_dictionary.api_current"}}</span>
          </a>
        {{else}}
          <span class="custom-dictionary__api-pending">
            {{i18n "custom_dictionary.api_pending"}}
          </span>
        {{/if}}
      </div>
    </div>

    <div class="custom-dictionary__layout">
      <aside class="custom-dictionary__sidebar">
        {{#each @controller.dictionaries as |dictionary|}}
          <button
            type="button"
            class="custom-dictionary__item {{dictionary.cssClass}}"
            {{on "click" (fn @controller.selectDictionary dictionary)}}
          >
            <span class="custom-dictionary__item-name">
              {{if
                dictionary.name
                dictionary.name
                (i18n "custom_dictionary.untitled")
              }}
            </span>
            <span class="custom-dictionary__item-count">
              {{dictionary.entries.length}}
            </span>
          </button>
        {{/each}}
      </aside>

      {{#if @controller.selected}}
        <div class="custom-dictionary__editor">
          <div class="control-group">
            <label for="custom-dictionary-name">
              {{i18n "custom_dictionary.name"}}
            </label>
            <input
              id="custom-dictionary-name"
              class="custom-dictionary__input"
              type="text"
              value={{@controller.selected.name}}
              {{on "input" @controller.updateName}}
            />
            <div class="control-instructions">
              {{i18n "custom_dictionary.name_hint"}}
            </div>
          </div>

          <div class="control-group">
            <label for="custom-dictionary-description">
              {{i18n "custom_dictionary.description_label"}}
            </label>
            <textarea
              id="custom-dictionary-description"
              class="custom-dictionary__textarea"
              rows="3"
              value={{@controller.selected.description}}
              {{on "input" @controller.updateDescription}}
            ></textarea>
          </div>

          {{#if @controller.selected.createdAt}}
            <div class="custom-dictionary__meta">
              <span class="custom-dictionary__meta-label">
                {{i18n "custom_dictionary.created_at"}}
              </span>
              <span>{{dFormatDate @controller.selected.createdAt}}</span>
            </div>
          {{/if}}

          <div class="control-group custom-dictionary__checkbox">
            <label>
              <input
                type="checkbox"
                checked={{@controller.selected.isPublic}}
                {{on "change" @controller.updatePublic}}
              />
              {{i18n "custom_dictionary.public"}}
            </label>
            <div class="control-instructions">
              {{i18n "custom_dictionary.public_hint"}}
            </div>
          </div>

          <div class="control-group custom-dictionary__checkbox">
            <label>
              <input
                type="checkbox"
                checked={{@controller.selected.includeDescription}}
                {{on "change" @controller.updateIncludeDescription}}
              />
              {{i18n "custom_dictionary.include_description"}}
            </label>
            <div class="control-instructions">
              {{i18n "custom_dictionary.include_description_hint"}}
            </div>
          </div>

          <div class="custom-dictionary__entries-header">
            <h3>{{i18n "custom_dictionary.entries"}}</h3>
            <button
              type="button"
              class="btn btn-default"
              {{on "click" @controller.addEntry}}
            >
              {{i18n "custom_dictionary.add_entry"}}
            </button>
          </div>

          <p class="control-instructions">
            {{i18n "custom_dictionary.value_hint"}}
          </p>

          {{#if @controller.selected.entries.length}}
            <table class="d-table custom-dictionary__table">
              <thead>
                <tr>
                  <th>{{i18n "custom_dictionary.key"}}</th>
                  <th>{{i18n "custom_dictionary.type"}}</th>
                  <th>{{i18n "custom_dictionary.value"}}</th>
                  <th>{{i18n "custom_dictionary.actions"}}</th>
                </tr>
              </thead>
              <tbody>
                {{#each @controller.selected.entries as |entry|}}
                  <tr>
                    <td>
                      <input
                        class="custom-dictionary__input"
                        type="text"
                        value={{entry.key}}
                        {{on "input" (fn @controller.updateEntryKey entry)}}
                      />
                    </td>
                    <td>
                      <select
                        class="custom-dictionary__select"
                        {{on "change" (fn @controller.updateEntryType entry)}}
                      >
                        {{#each entry.typeOptions as |type|}}
                          <option
                            value={{type.id}}
                            selected={{type.selected}}
                          >{{type.label}}</option>
                        {{/each}}
                      </select>
                    </td>
                    <td>
                      <textarea
                        class="custom-dictionary__textarea"
                        rows="2"
                        value={{entry.valueText}}
                        {{on "input" (fn @controller.updateEntryValue entry)}}
                      ></textarea>
                    </td>
                    <td class="custom-dictionary__entry-actions">
                      <button
                        type="button"
                        class="btn btn-default custom-dictionary__move"
                        title={{i18n "custom_dictionary.move_up"}}
                        aria-label={{i18n "custom_dictionary.move_up"}}
                        {{on "click" (fn @controller.moveEntryUp entry)}}
                      >
                        ↑
                      </button>
                      <button
                        type="button"
                        class="btn btn-default custom-dictionary__move"
                        title={{i18n "custom_dictionary.move_down"}}
                        aria-label={{i18n "custom_dictionary.move_down"}}
                        {{on "click" (fn @controller.moveEntryDown entry)}}
                      >
                        ↓
                      </button>
                      <button
                        type="button"
                        class="btn btn-default"
                        {{on "click" (fn @controller.removeEntry entry)}}
                      >
                        {{i18n "custom_dictionary.delete_entry"}}
                      </button>
                    </td>
                  </tr>
                {{/each}}
              </tbody>
            </table>
          {{else}}
            <p class="custom-dictionary__empty">
              {{i18n "custom_dictionary.empty_entries"}}
            </p>
          {{/if}}

          <div class="custom-dictionary__footer">
            <button
              type="button"
              class="btn btn-danger"
              {{on "click" @controller.deleteDictionary}}
            >
              {{i18n "custom_dictionary.delete_dictionary"}}
            </button>
          </div>
        </div>
      {{/if}}
    </div>
  </section>
</template>
