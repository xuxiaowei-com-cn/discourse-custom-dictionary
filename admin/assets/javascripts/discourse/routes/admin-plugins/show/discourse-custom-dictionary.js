import { ajax } from "discourse/lib/ajax";
import DiscourseRoute from "discourse/routes/discourse";
import { i18n } from "discourse-i18n";

export default class AdminPluginsShowDiscourseCustomDictionaryRoute extends DiscourseRoute {
  model() {
    return ajax(
      "/admin/plugins/discourse-custom-dictionary/api/dictionaries.json"
    );
  }

  titleToken() {
    return i18n("custom_dictionary.title");
  }

  setupController(controller, model) {
    super.setupController(controller, model);
    controller.setup(model.dictionaries || []);
  }
}
