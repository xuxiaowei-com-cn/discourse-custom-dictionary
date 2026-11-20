export default {
  resource: "admin.adminPlugins.show",

  path: "/plugins",

  map() {
    this.route("discourse-custom-dictionary", { path: "custom-dictionary" });
  },
};
