//@ts-check
import { LightningElement, api, track } from 'lwc';
import { labels } from './labels';
import { services, utils } from 'c/globalService';

const { modalService, toastService, errorsService } = services;

export default class UploadCsvRequestButton extends LightningElement {
  connectedCallback() {}

  disconnectedCallback() {}

  get labels() {
    return labels;
  }

  uploadCsvClickHandler() {
    this.showCsvUploadModal();
  }

  showCsvUploadModal() {
    const modalParams = modalService.buildAuraModalParams(
      'uploadCsvRequestModal',
      {
        modalData: {}
      }
    );

    modalService
      .showModal(this, modalParams)
      .then(() => {})
      .catch((err) => {
        const errMessage = errorsService.buildServerErrorsString(err);
        toastService.error(this, { message: errMessage });
      });
  }
}