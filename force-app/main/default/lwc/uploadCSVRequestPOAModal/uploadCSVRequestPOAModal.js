//@ts-check
// @ts-ignore
import { LightningElement, api, track } from 'lwc';
import { labels } from './labels';
// @ts-ignore
import { services, utils } from 'c/globalService';
//import { uploadCsvRequestService } from './uploadCsvRequestService';
//import { ExcelParserIframe, messageTypes } from './excelParserFrame';
// @ts-ignore
import uploadCsvRequestResources from '@salesforce/resourceUrl/uploadCsvRequestPOA';

export default class UploadCSVRequestPOAModal extends LightningElement {}