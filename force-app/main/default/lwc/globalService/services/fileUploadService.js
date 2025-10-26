//@ts-check
import { executeService } from './executeService';
import { utils } from '../utils';

const NAMESPACE = '[FILE_UPLOAD]';

class FileUploadService {
  events = {};

  isInited = false;

  _state = {};

  get state() {
    return this._state;
  }

  init() {
    this.isInited = true;
  }

  /**
   *
   * @param {string[]} documentIds
   */
  getFileDetails(documentIds) {
    const params = {
      actionName: 'getFileDetails',
      contentDocumentIdsJSON: JSON.stringify(documentIds)
    };
    return this.request(params);
  }

  /**
   *
   * @param {string} fileParentId
   * @param {string[]} documentIds
   */
  changeFilesParentId(fileParentId, documentIds) {
    if (documentIds.length === 0) {
      return Promise.resolve();
    }
    const params = {
      actionName: 'moveDocumentLink',
      contentDocumentIdsJSON: JSON.stringify(documentIds),
      newParentId: fileParentId
    };
    return this.request(params);
  }

  /**
   *
   * @param {string[]} documentIds
   */
  removeFiles(documentIds) {
    const params = {
      actionName: 'removeContentDocument',
      contentDocumentIdsJSON: JSON.stringify(documentIds)
    };
    return this.request(params);
  }

  /**
   *
   * @param {string} fileParentId
   * @param {any[]} files
   */
  updateFiles(fileParentId, files) {
    var params = {
      actionName: 'updateContentDocumentDescription',
      documentsJSON: JSON.stringify(files),
      caseId: fileParentId
    };
    return this.request(params);
  }

  /**
   *
   * @param {any[]} files
   * @returns {string[]}
   */
  buildDocumentIdsFromFiles(files) {
    return files.map((file) => file.documentId);
  }

  /**
   *
   * @param {*} params
   */
  request(params) {
    return executeService.execute('SimpleFileUploadController', params);
  }
}

export const fileUploadService = new FileUploadService();