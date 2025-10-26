//@ts-check

import { LightningElement, api, track } from 'lwc';
import { services } from 'c/globalService';

const { idGeneratorService } = services;

export default class ErrorsAlert extends LightningElement {
  @api error = '';
  /**
   * @type {string[]}
   */
  @api errors = [];
  @api closeable = false;

  get hasErrors() {
    if (this.error) {
      return true;
    }
    return Array.isArray(this.errors) && this.errors.length > 0;
  }

  get errorsList() {
    if (!Array.isArray(this.errors)) {
      return [];
    }
    return this.errors.map((errMessage) => {
      return {
        key: idGeneratorService.guid(),
        message: errMessage
      };
    });
  }

  closeClickHandler() {
    this.dispatchEvent(new CustomEvent('close'));
  }
}