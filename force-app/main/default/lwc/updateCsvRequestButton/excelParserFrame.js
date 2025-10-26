//@ts-check
import dataFileUploaderSource from '@salesforce/resourceUrl/dataFileUploader';
import { classUtils, services } from 'c/globalService';

const { idGeneratorService } = services;

const dataFileUploaderPageUrl = `${dataFileUploaderSource}/public/index.html?testkey=123`;
// console.log("ExcelParserIframe/init/line #8/dataFileUploaderPageUrl:",dataFileUploaderPageUrl);

export const messageTypes = {
  fileSelected: 'fileSelected',
  parseSelectedFile: 'parseSelectedFile',
  fileParsed: 'fileParsed',
  startRead: 'startRead',
  stopRead: 'stopRead',
  error: 'error',
  triggerInputClick: 'triggerInputClick'
};

export class ExcelParserIframe {
  iframeKey = idGeneratorService.guid(); // מייצר מס' אידי כלשהו
  eventEmitter = new classUtils.EventEmitter();
  /**
   * @type {HTMLIFrameElement}
   */
  iframeEl;
  /**
   * @type {HTMLElement}
   */
  iframeContainer;
  subs = [];

  /**
   *
   * @param {*} iframeContainer
   */
  constructor(iframeContainer) {
    console.log("iframeContainer  / excelParserFrame  -->     ",iframeContainer,JSON.stringify(iframeContainer));
    
    this.iframeContainer = iframeContainer;

    this.appendIframeElement();
    this.attachMessageHandler();
  }

  getContentWindow() {
    return this.iframeEl.contentWindow;
  }

  attachMessageHandler() {
    window.addEventListener('message', this.messageHandler);
  }

  clearMessageHandler() {
    window.removeEventListener('message', this.messageHandler);
  }

  messageHandler = (event) => {
    const { data } = event;
    if (typeof data !== 'string') {
      return;
    }
    const messageData = this.parseMessageData(data);
    if (!messageData) {
      return;
    }
    this.eventEmitter.emit(messageData.type, messageData.data);
  };

  /**
   *
   * @param {string} actionName
   * @param {*} cb
   */
  on(actionName, cb) {
    const sub = this.eventEmitter.on(actionName, cb);
    this.subs.push(sub);
    return this;
  }

  /**
   *
   * @param {*} message
   */
  postMessage(message) {
    const contentWindow = this.getContentWindow();
    const data = {iframeKey: this.iframeKey, message: message};
    contentWindow.postMessage(JSON.stringify(data), '*');
  }

  dispose() {
    this.subs.forEach((sub) => {
      sub.unsubscribe();
    });
    this.subs = [];
    this.clearMessageHandler();
  }

  /**
   *
   * @param {string} serializedData
   */
  parseMessageData(serializedData) {

    try {
      const parsedData = JSON.parse(serializedData);
      if (typeof parsedData !== 'object') {
        return null;
      }

      const { iframeKey, message } = parsedData;
      if (iframeKey !== this.iframeKey) {
        return null;
      }
      return message;
    } catch (err) {
      return null;
    }
  }

  appendIframeElement() {
    const iframeEl = document.createElement('iframe');
    iframeEl.setAttribute('scrolling', 'no');
    iframeEl.setAttribute('frameborder', '0');
    iframeEl.dataset.iframeKey = this.iframeKey;
    iframeEl.className = 'slds-hide';
    iframeEl.src = dataFileUploaderPageUrl;
    this.iframeContainer.appendChild(iframeEl);
    this.iframeEl = iframeEl;
  }
}