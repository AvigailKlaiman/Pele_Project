//@ts-check
import { classUtils } from '../classUtils';

/**
 * @typedef {Object} BridgeConfig
 * @property {string} id
 * @property {Function} showModal
 * @property {Function} showToast
 */

class AuraLwcBridgeService {
  eventEmitter = new classUtils.EventEmitter();
  events = {};
  /**
   * @type {BridgeConfig[]}
   */
  auraBridges = [];

  /**
   *
   * @param {*} service
   * @returns {any}
   */
  addAuraBridge(service) {
    this.auraBridges.push(service);
    return {
      unregister: () => this.removeAuraBridge(service.id)
    };
  }

  /**
   *
   * @param {string} serviceId
   */
  removeAuraBridge(serviceId) {
    this.auraBridges = this.auraBridges.filter((item) => item.id !== serviceId);
  }

  /**
   *
   * @param {*} params
   */
  showToast(params) {
    const bridge = this.getFirstAuraBridge();
    if (!bridge) {
      return;
    }
    bridge.showToast(params);
  }

  /**
   *
   * @param {*} params
   */
  showModal(params) {
    const bridge = this.getFirstAuraBridge();
    if (!bridge) {
      return;
    }
    bridge.showModal(params);
  }

  getFirstAuraBridge() {
    return this.auraBridges[0];
  }
}

export const auraLwcBridgeService = new AuraLwcBridgeService();