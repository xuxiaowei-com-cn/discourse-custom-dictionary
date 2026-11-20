import Controller from "@ember/controller";
import { action } from "@ember/object";
import { tracked } from "@glimmer/tracking";
import { service } from "@ember/service";
import { ajax } from "discourse/lib/ajax";
import { popupAjaxError } from "discourse/lib/ajax-error";
import { i18n } from "discourse-i18n";

const API_BASE = "/admin/plugins/discourse-custom-dictionary/api";
const VALUE_TYPES = ["string", "number", "boolean", "array", "json"];

function typeOptions(selectedType) {
  return VALUE_TYPES.map((id) => ({
    id,
    label: i18n(`custom_dictionary.types.${id}`),
    selected: id === selectedType,
  }));
}

function toDraft(dictionary) {
  return {
    id: dictionary.id,
    name: dictionary.name,
    description: dictionary.description || "",
    isPublic: dictionary.public,
    selected: false,
    cssClass: "",
    entries: (dictionary.entries || []).map((entry) => ({
      id: entry.id,
      key: entry.key,
      valueType: entry.value_type,
      valueText: entry.value_text ?? "",
      typeOptions: typeOptions(entry.value_type),
    })),
  };
}

export default class AdminPluginsShowDiscourseCustomDictionaryController extends Controller {
  @service dialog;
  @service router;

  @tracked dictionaries = [];
  @tracked selectedId = null;
  @tracked saving = false;

  get selected() {
    return this.dictionaries.find((dictionary) => dictionary.selected);
  }

  setup(dictionaries) {
    this.dictionaries = dictionaries.map(toDraft);

    if (this.dictionaries.length === 0) {
      this.addDraft();
      return;
    }

    this.selectedId = this.dictionaries[0].id;
    this.markSelected();
  }

  markSelected() {
    this.dictionaries = this.dictionaries.map((dictionary) => {
      const selected = dictionary.id === this.selectedId;
      return {
        ...dictionary,
        selected,
        cssClass: selected ? "is-selected" : "",
      };
    });
  }

  addDraft() {
    const id = `new-${Date.now()}`;
    const draft = {
      id,
      name: "",
      description: "",
      isPublic: true,
      selected: false,
      cssClass: "",
      entries: [],
    };

    this.dictionaries = [draft, ...this.dictionaries];
    this.selectedId = id;
    this.markSelected();
  }

  patchSelected(patch) {
    this.dictionaries = this.dictionaries.map((dictionary) =>
      dictionary.selected ? { ...dictionary, ...patch } : dictionary
    );
  }

  patchEntry(entry, patch) {
    const selected = this.selected;
    if (!selected) {
      return;
    }

    this.patchSelected({
      entries: selected.entries.map((candidate) =>
        candidate === entry ? { ...candidate, ...patch } : candidate
      ),
    });
  }

  @action
  selectDictionary(dictionary) {
    this.selectedId = dictionary.id;
    this.markSelected();
  }

  @action
  newDictionary() {
    this.addDraft();
  }

  @action
  updateName(event) {
    this.patchSelected({ name: event.target.value });
  }

  @action
  updateDescription(event) {
    this.patchSelected({ description: event.target.value });
  }

  @action
  updatePublic(event) {
    this.patchSelected({ isPublic: event.target.checked });
  }

  @action
  addEntry() {
    const selected = this.selected;
    if (!selected) {
      return;
    }

    this.patchSelected({
      entries: [
        ...selected.entries,
        {
          key: "",
          valueType: "string",
          valueText: "",
          typeOptions: typeOptions("string"),
        },
      ],
    });
  }

  @action
  removeEntry(entry) {
    const selected = this.selected;
    if (!selected) {
      return;
    }

    this.patchSelected({
      entries: selected.entries.filter((candidate) => candidate !== entry),
    });
  }

  @action
  updateEntryKey(entry, event) {
    this.patchEntry(entry, { key: event.target.value });
  }

  @action
  updateEntryType(entry, event) {
    const valueType = event.target.value;
    this.patchEntry(entry, {
      valueType,
      typeOptions: typeOptions(valueType),
    });
  }

  @action
  updateEntryValue(entry, event) {
    this.patchEntry(entry, { valueText: event.target.value });
  }

  @action
  async save() {
    const selected = this.selected;
    if (!selected || this.saving) {
      return;
    }

    this.saving = true;

    const isNew = String(selected.id).startsWith("new-");
    const payload = {
      name: selected.name,
      description: selected.description,
      public: selected.isPublic,
      entries: selected.entries
        .filter((entry) => entry.key.trim().length > 0)
        .map((entry) => ({
          key: entry.key,
          value_type: entry.valueType,
          value: entry.valueText,
        })),
    };

    try {
      await ajax(
        isNew ? `${API_BASE}/dictionaries.json` : `${API_BASE}/dictionaries/${selected.id}.json`,
        {
          type: isNew ? "POST" : "PATCH",
          data: { dictionary: payload },
        }
      );
      this.router.refresh();
    } catch (error) {
      popupAjaxError(error);
    } finally {
      this.saving = false;
    }
  }

  @action
  deleteDictionary() {
    const selected = this.selected;
    if (!selected) {
      return;
    }

    if (String(selected.id).startsWith("new-")) {
      this.dictionaries = this.dictionaries.filter(
        (dictionary) => dictionary !== selected
      );
      if (this.dictionaries.length === 0) {
        this.addDraft();
      } else {
        this.selectedId = this.dictionaries[0].id;
        this.markSelected();
      }
      return;
    }

    this.dialog.yesNoConfirm({
      message: i18n("custom_dictionary.confirm_delete", {
        name: selected.name,
      }),
      didConfirm: async () => {
        try {
          await ajax(`${API_BASE}/dictionaries/${selected.id}.json`, {
            type: "DELETE",
          });
          this.router.refresh();
        } catch (error) {
          popupAjaxError(error);
        }
      },
    });
  }
}
