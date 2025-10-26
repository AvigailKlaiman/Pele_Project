//@ts-check
import execute from '@salesforce/apex/LCBaseController.execute';
import { loggerService } from './loggerService';
import { utils } from '../utils';

// const execute = (params) => {
//   return Promise.resolve();
// };

/**
 * @callback ControllerMethod
 * @param {...any} params
 * @returns {Promise}
 */

class ExecuteService {
  showLogs = true;

  enableLogs() {
    this.showLogs = true;
  }

  disableLogs() {
    this.showLogs = false;
  }
  /**
   *
   * @param {string} controllerName
   * @param {*} params
   * @returns {Promise}
   */
  execute(controllerName, params) {    
      const requestParams = utils.unproxyData({controllerName,params});
      return this.runControllerMethod(execute, requestParams).then((res) => {
        return this.checkResponse(res);
      });
  }
  /**
   * @param {ControllerMethod} method
   * @param {*} requestParams
   * @returns {Promise}
   */
  runControllerMethod(method, requestParams) {
    const { controllerName } = requestParams;
    const logParams = {
      controllerName,
      requestParams
    };
    const now = Date.now();
    this.logBlue(`REQUEST`, logParams);

    return method(requestParams).then((res) => { // NTS/OR/LCController
      const tookTime = Date.now() - now;
      this.logGreen(`RESPONSE (${tookTime}ms)`, logParams, res);
      return res;});
  }
  /**
   *
   * @param {*} res
   */
  checkResponse(res) {
    if (res.isSuccess && !res.successRecords) {
      return res.responseObj;
    }else if(res.isSuccess && res.successRecords){
      return res;
    // }else{
     } 
     throw res;
    // }
  }
  /**
   *
   * @param {string} logName
   * @param  {...any} args
   */
  logGreen(logName, ...args) {
    const styles = this.buildLogTitleStyles('green');
    this.colorLog(logName, styles, ...args);
  }
  /**
   *
   * @param {string} logName
   * @param  {...any} args
   */
  logBlue(logName, ...args) {
    const styles = this.buildLogTitleStyles('blue');
    this.colorLog(logName, styles, ...args);
  }
  /**
   *
   * @param {string} logName
   * @param {string} styles
   * @param  {...any} args
   */
  colorLog(logName, styles, ...args) {
    this.log(`%c ${logName} `, styles, ...args);
  }
  /**
   *
   * @param  {...any} args
   */
  log(...args) {
    if (!this.showLogs) {
      return;
    }
    loggerService.log(...args);
  }
  /**
   *
   * @param {string} bgColor
   * @param {string} color
   * @returns {string}
   */
  buildLogTitleStyles(bgColor = 'blue', color = 'white') {
    return `background: ${bgColor}; color: ${color};font-weight:bold;border-radius:4px`;
  }
}

export const executeService = new ExecuteService();