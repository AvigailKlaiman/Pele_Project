//@ts-check
import { executeService } from './executeService';

class ComponentConfigService {
  useCache = true;
  /**
   * @type {Object.<string,*>}
   */
  configCache = {};

  /**
   *
   * @param {string} configDevName
   * @param {boolean} [forceFetch]
   * @returns {Promise}
   */
  getConfig(configDevName, forceFetch = false) {
    if (forceFetch) {
      return this.fetchConfig(configDevName);
    }
    if (this.useCache && this.configCache[configDevName]) {
      return Promise.resolve(JSON.parse(this.configCache[configDevName]));
    }
    return this.fetchConfig(configDevName);
  }

  /**
   * @private
   * @param {string} configDevName
   */
  fetchConfig(configDevName) {
    const params = {
      actionName: 'getConfig',
      devName: configDevName
    };
    return this.request(params).then((config) => {
      if (this.useCache) {
        this.configCache[configDevName] = JSON.stringify(config);
      }
      return config;
    });
  }
  /**
   *
   */
  clearCache() {
    this.configCache = {};
  }
  /**
   * @private
   * @param {*} params
   */
  request(params) {
    return executeService.execute('NC_ComponentConfigController', params);
  }
}

export const componentConfigService = new ComponentConfigService();