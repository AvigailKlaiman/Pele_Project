/**@type {import("AuraLwcBridge").Helper} */
({
  init: function (cmp) {},
  render: function (cmp) {
    var isRendered = this.isRendered(cmp);
    if (isRendered) {
      return;
    }
    this.isRendered(cmp, true);
    this.registerAuraBridgeService(cmp);
  },
  destroy: function (cmp) {
    this.unregisterAuraBridgeService(cmp);
  },

  overlayLibCmp: function (cmp) {
    return cmp.find('overlayLib');
  },

  auraBridgeServiceRegistration: function (cmp, value) {
    return this.property(cmp, '_auraBridgeServiceRegistration', value);
  },

  registerAuraBridgeService: function (cmp) {
    var that = this;
    var services = that.globalServices(cmp);
    var auraLwcBridgeService = services.auraLwcBridgeService;

    var bridgeConfig = {
      id: cmp.getGlobalId(),
      showModal: $A.getCallback(that.showModal.bind(that, cmp)),
      showToast: $A.getCallback(that.showToast.bind(that))
    };

    var registration = auraLwcBridgeService.addAuraBridge(bridgeConfig);
    that.auraBridgeServiceRegistration(cmp, registration);
  },

  unregisterAuraBridgeService: function (cmp) {
    var auraBridgeServiceRegistration = this.auraBridgeServiceRegistration(cmp);
    if (auraBridgeServiceRegistration) {
      auraBridgeServiceRegistration.unregister();
    }
  },

  showModal: function (cmp, params) {
    var that = this;
    var overlayLibCmp = that.overlayLibCmp(cmp);
    var services = that.globalServices(cmp);
    var componentFactoryService = services.componentFactoryService;

    var cssClass = params.cssClass || '';
    var resolvers = params.resolvers;
    var showCloseButton = true;
    if (params.showCloseButton === false) {
      showCloseButton = false;
    }
    var cmpDefinition = componentFactoryService.buildComponentDefinition(
      'AuraModalDynamicLwc'
    );
    componentFactoryService
      .createComponent($A, cmpDefinition.name, {
        modalParams: params
      })
      .then(
        $A.getCallback(function (modalCmp) {
          overlayLibCmp
            .showCustomModal({
              body: modalCmp,
              cssClass: cmpDefinition.className + ' modal ' + cssClass,
              closeCallback: $A.getCallback(function () {
                resolvers.close();
              }),
              showCloseButton: showCloseButton
            })
            .then(function (modalRef) {});
        })
      )
      .catch(
        $A.getCallback(function (err) {
          console.log(err);
        })
      );
  }
});