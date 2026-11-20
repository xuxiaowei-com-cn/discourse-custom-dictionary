import { withPluginApi } from "discourse/lib/plugin-api";

export default {
  name: "custom-dictionary-admin-plugin-configuration-nav",

  initialize(container) {
    const currentUser = container.lookup("service:current-user");
    if (!currentUser?.admin) {
      return;
    }

    withPluginApi((api) => {
      api.setAdminPluginIcon("discourse-custom-dictionary", "book");
      api.addAdminPluginConfigurationNav("discourse-custom-dictionary", [
        {
          label: "custom_dictionary.nav_title",
          route: "adminPlugins.show.discourse-custom-dictionary",
          description: "custom_dictionary.nav_description",
        },
      ]);
    });
  },
};
