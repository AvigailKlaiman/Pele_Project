import { services, utils } from 'c/globalService';

const { executeService, errorsService, idGeneratorService } = services;
/**
 *
 * @param {any[]} uploads
*/
/**
 *
 * @param {*} data
 * @param {*} records
 * @param {string} applicationId
 */
function sortUploadsByIndex(uploads) {
  uploads.sort((a, b) => a.index - b.index);
}

class UploadCsvRequestService {
  getFormDetails() {
    const params = { actionName: 'getFormDetails'};
    return this.request(params);
  }
    /**
   *
   * @param {*} data
   */
    getApplicationId(data) { // פה מייצר רשומה
      const { requestType, settlement } = data;
      const params = {
        actionName: 'prepareApplication',
        requestType: requestType,
        settlementId: settlement
      };
      return this.request(params);
    }
  //  /**
  //  *
  //  * @param {*} data
  //  * @param {any[]} records
  //  * @param {*} progressCallback
  //  * @param {*} isConnectedFn
  //  */
//   async uploadRecords(data, records, progressCallback, isConnectedFn) {    
//     let applicationId = '';
//     let index = 1;
//     let chunkSize = 0;
//     let chunk;
//     const uploadedRecord = {
//       index,
//       recordNumber: index + chunkSize,
//       data,
//       chunk,
//       applicationId: applicationId,
//       res: null,
//       errors: []
//     };
//     return this.getApplicationId(data)
//     .then((appId) => {
//       applicationId = appId;
//       return this.uploadFile(data, applicationId);
//     })
//     .then(() => {

//       return this.chunkFunc(records,data, applicationId, 0,progressCallback);

//     })
//   }

//    chunkFunc(records,data, applicationId,i,progressCallback){
//     let index = 1;
//     let chunkSize = 0;
//     let chunk;
//     const result = {
//       successUploads: [],
//       errorUploads: [],
//       current: 0,
//       total: records.length
//     };
//     const uploadedRecord = {
//       index,
//       recordNumber: index + chunkSize,
//       data,
//       chunk,
//       applicationId: applicationId,
//       res: null,
//       errors: []
//     };
//     console.log('***i ==> '+i);
//     chunkSize =  records.length < 100 ? records.length : 100;
//     const totalChunkSize = Math.ceil(records.length / chunkSize);
//     const startIndex =  i ;
//     const endIndex = startIndex + chunkSize; 
//     chunk = records.slice(startIndex,endIndex);
//     const { requestType, settlement } = data;
    
//     console.log('***chunk.leghth ==> '+chunk.length);
//     console.log('***chunk ==> '+chunk); 
//      result.successUploads.push(uploadedRecord);
//      result.errorUploads.push(uploadedRecord);
//     this.uploadSingleRecord(data, chunk, applicationId )
//     .then(chunkResult => {
//       uploadedRecord.res = chunkResult;
//       result.successUploads.push(uploadedRecord);
//       console.log('***chunkResult ==> '+chunkResult);
//       result.current += chunkSize;
//       progressCallback(result);
//       if(i+chunkSize < records.length){
//         this.chunkFunc(records,data, applicationId,i+chunkSize);
//       }
      
//     })
//     .catch(error => {
//       // Handle errors if needed
//       console.error(error); 
//       const errors = errorsService
//                   .buildServerErrorsArray(error)
//                   .map((message, index) => {
//                     return { key: `error-${index}`, message: message };
//                   });
//                   uploadedRecord.errors = errors;
//                   result.errorUploads.push(uploadedRecord);
//                   result.current += chunkSize;
//                   progressCallback(result);
//     })
//     // .then(() => { 
//     //     result.current += chunkSize;
//     //     progressCallback(result);
//     //     return result;
//     // })
//     //return result;
// }
  
/**
 *
 * @param {*} data
 * @param {string} applicationId
*/
uploadFile(data, applicationId) {  
  const {base64,requestType } = data
  const params = {
    actionName: 'uploadFile',
    applicationId: applicationId, // supplier application Id
    base64Str: base64,
    requestType: requestType
  };
  return this.request(params);
}

uploadSingleRecord(data, records, applicationId) {
  if (records != []) {    
    const { requestType , requestTypeHD } = data;
    const params = {actionName: 'submitRecord', applicationId: applicationId, requestType: requestType, typeOfRequest: requestTypeHD, data: JSON.stringify(records)  };
    return this.request(params);
  } else {
      return Promise.reject(new Error("Promise obj is rejected in uploadSingleRecord"));
  }
}
  /**
   * @param {*} data
   * @param {string} applicationId
   */
  runJob(data, applicationId) {
    debugger;
    const { requestType } = data;
    console.log("179 runJob",requestType);
    const params = {
      actionName: 'runJob',
      applicationId: applicationId,
      requestType: requestType
    };
    return this.request(params);
  }
  /**
   * @param {*} params
   */
  request(params) {
    console.log("request 177       |     params",params);
    // if (params['data'] != []) {
      try {
        return executeService.execute( 'LCSupplierApplicationFormController', params);
      } catch (error) {
        console.log("request 200 err",error);
      }
    // } else {      
    // return;
  // }
}
}

export const uploadCsvRequestService = new UploadCsvRequestService();