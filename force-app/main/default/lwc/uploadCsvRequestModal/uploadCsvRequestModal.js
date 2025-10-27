import {LightningElement,	api,	track} from 'lwc';
import {labels} from './labels';
import {services,	utils} from 'c/globalService';
import {uploadCsvRequestService} from './uploadCsvRequestService';
import {ExcelParserIframe,	messageTypes} from './excelParserFrame';
import uploadCsvRequestResources from '@salesforce/resourceUrl/uploadCsvRequest';
import uploadCsvRequestResourcesHD from '@salesforce/resourceUrl/uploadCsvRequest_HD';


const {	modalService,	errorsService,	toastService,	idGeneratorService,	formsService,	iconService} = services;
const format = utils.formatTemplateTextWithNamedParams.bind(utils);
const formFieldNames = {	requestType: 'requestType',	settlement: 'settlement',	requestTypeHD: 'requestTypeHD',};
const icons = {	excel: iconService.getIconPath('doctype:excel')};
const sheetUrl = `${uploadCsvRequestResources}/application_template.xlsx`;
const sheetUrlHD = `${uploadCsvRequestResourcesHD}/HistoricalDistributor.xlsx`;
const maxFileSizeMB = 8; // was 3.5 until 15.7 
const maxFileSize = maxFileSizeMB * 1024 * 1024; //bytes
console.log('***maxFileSize ==> ' + maxFileSize);
//const maxFileSize = 3e6;

export default class UploadCsvRequestModal extends LightningElement {

	////////////////////////////////////////////////////////////////
	///////////////////////////// INIT /////////////////////////////
	////////////////////////////////////////////////////////////////

	@track requierdChecked = false;
	@track isChecked = false;
	@track requiredEndDealChecked = false;
	@track isAuthorizedSignature = false;
	@track requiredSignature = null;
	@track signatureStatus = '';
	@track isSignature = false;
	@track editData = { requestType: null, requestTypeHD: null, settlement: null };
	formDetails = { requestTypes: [], requestTypesMap: {}	};
	formDetailsHD = { requestTypesHD: [], requestTypesMapHD: {}	};
	recordsForUpload = [];
	uploadingProgress = null;
	isLoading = false;
	isNewSettlement = false;
	isInited = false;
	mobilityFutureError = '';
	uploadedFile = null;
	excelParserIframe = null;
	@track uploadResults = [{ isSuccess:false, successRecords: 0, failedRecords:0,errors: [],errorUploads:[],current:0, total: 0}];
	uploadResults2=null;
	isDone = false;
	errors = [];
	_isConnected = false;
	chunkSize = 0;
	@track errorsHML;
	isErrorUpload=false;
	connectedCallback() {
		this._isConnected = true;
		this.fetchFormDetails();
		console.log("HAHAHAHAHA ITS WORKING!");
	}
	disconnectedCallback() {
		this._isConnected = false;
		if (this.excelParserIframe) {
			this.excelParserIframe.dispose();
		}
		//location.reload(true);

	}

	renderedCallback() {
		if (this.excelParserIframe) {
			return;
		}
		this.configExcelParserIframe();
	}

	////////////////////////////////////////////////////////////////
	//////////////////////// HANDLERS && OTHERS ////////////////////
	////////////////////////////////////////////////////////////////

	async submitClickHandler() {
		let applicationId = '';
		this.resetErrors();
		const dd = {uploadedFile: this.uploadedFile, editData: this.editData, recordsForUpload: this.recordsForUpload};
		console.log('***this.recordsForUpload ==> ' + this.recordsForUpload);
		const isValid = this.validate();
		if (!isValid) { return; }
		// Add signatureStatus to each record before sending to Apex
		this.recordsForUpload.forEach(record => {
				record.signatureStatus = this.signatureStatus;
		});

		const data = Object.assign({}, this.editData, { base64: this.uploadedFile.base64, signatureStatus: this.signatureStatus });
		this.isLoading = true; 
		console.log('Submitting data:', data);

		return uploadCsvRequestService.getApplicationId(data)
				.then((appId) => {
						applicationId = appId;
						return uploadCsvRequestService.uploadFile(data, applicationId);
				})
				.then(() => {
						this.chunkFunc(this.recordsForUpload, data, applicationId, 0, 0);
				});
	}
	
	counter = 0;
	chunkLengthTotal=0;
	
	chunkFunc(records, data, applicationId, i, startInx) {
		this.counter++;
		console.log("chunkFunc all passed arguments", "records", records, "data", data, "applicationId", applicationId,"i",i ,"startInx", startInx,"this.counter",this.counter);	
		this.chunkSize = records.length > 100 ? 100 : records.length;	// add support to second round and more, more than 100 records + stop iteration correctly
		let startIndex = startInx;
		let endIndex = startIndex + this.chunkSize;
		let chunk = records.slice(startIndex, endIndex);
		this.chunkLengthTotal+=chunk.length;
		this.isLoading = true;
		const fullDate = new Date();
		const currentYear = fullDate.getFullYear().toString();		
		this.updateProgress(startIndex, records.length);
		this.uploadResults[0].total = records.length;		
		console.log("chunkFunc 104  this.chunkSize",this.chunkSize,"startIndex",startIndex,"endIndex",endIndex,"chunk",chunk,"chunkLengthTotal",this.chunkLengthTotal);		
		chunk.forEach(element => {
			if (element.POASignatureDate != null) {            
				let updatedPOAString = element.POASignatureDate.replaceAll('.', '/');
				let dateParts = updatedPOAString.split('/');
				let day = dateParts[0].length === 1 ? '0' + dateParts[0] : dateParts[0];
				let month = dateParts[1].length === 1 ? '0' + dateParts[1] : dateParts[1];
				let year = dateParts[2];
				if (year.length === 2) {
					year = currentYear.slice(0, 2) + year; 
				}		
				element.POASignatureDate = `${day}/${month}/${year}`;
			}
		});
		
		uploadCsvRequestService.uploadSingleRecord(data, chunk, applicationId)
		.then((chunkResult) => {
			this.uploadResults[0].successRecords += chunkResult.successRecords;
			this.updateProgress(startIndex, records.length);
			if (this.chunkLengthTotal <= records.length) {
				this.chunkFunc(records, data, applicationId, i + chunkResult, startIndex + this.chunkSize);
			} else {
				this.isLoading = false; 
				this.uploadingProgress = null;
				}
			})
			.catch((error) => {
				console.error("chunkFunc 112 ==> error:", error);
				this.errorsHML = errorsService.buildServerErrorsArray(error).map((message, index) => { return { key: `error-${index}`, message: message };});
				this.uploadResults[0].errors.push(this.errorsHML);
				this.uploadResults[0].errorUploads.push(this.uploadResults[0].errors);	
				//this.updateProgress(startIndex, records.length);
				this.updateProgress(startIndex, records.length);
				// if (Math.ceil(this.counter) == (Math.ceil(records.length/100))) {
				// 	console.log("FINALLY!    |   failedRecords",this.uploadResults[0].failedRecords,"   |   successRecords",this.uploadResults[0].successRecords,"   |   total:",this.uploadResults[0].total);
				// 	this.isLoading = false;
				// 	this.uploadResults[0].failedRecords=this.uploadResults[0].total - this.uploadResults[0].successRecords; // Or, 17.7.24: because not all failed records being sent from server, I include all cases here. for instanse, duplicate records just not being save. 
				// 	this.isDone = true;
				// 	setTimeout(this.chunkFunc, 1);	
				// }
				this.isLoading = false;
				this.isDone = true;
			})
			.finally(() => {
				this.updateProgress(startIndex, records.length);
				if (this.chunkLengthTotal == records.length) {
					console.log("FINALLY!    |   Math.ceil(this.counter)",Math.ceil(this.counter),"   |   (Math.ceil(records.length/100))",(Math.ceil(records.length/100)));
					this.isLoading = false;
					this.uploadResults[0].failedRecords = this.uploadResults[0].total - this.uploadResults[0].successRecords; // Or, 17.7.24: because not all failed records being sent from server, I include all cases here. for instanse, duplicate records just not being save. 
					this.isDone = true;
					// setTimeout(this.chunkFunc, 1);	
				}
		});
	}

	preventDuplicateRecords(chunk) {
		return chunk.filter((obj, index, self) =>
			index == self.findIndex((t) =>
				t.Code === obj.Code && t.ShortNumber === obj.ShortNumber && t.CaseID === obj.CaseID
			))
	}

	buildRecordsForUpload(fileData) {
		const { aoa } = fileData;
		const headerRowIndex = 0;
		const dataRowsStartIndex = 2;
		const headerRow = aoa[headerRowIndex].map((fieldName) => fieldName.trim());
		const dataRows = aoa.slice(dataRowsStartIndex);
		const rows = dataRows.reduce((acc, rowValues) => { // accumulator,current cell value
			const row = {};
			rowValues.forEach((value, index) => { // inside each array inside the array of all values
				const fieldName = headerRow[index];
				if (fieldName && value !== undefined && value !== null) {
					if (fieldName == 'POASignatureTime' && value.includes('Israel')) {
						try {
							value = value.split(' ')[4];
						} catch (error) {
							console.error('Error processing POASignatureTime:', error);
							value = null;
						}
					}
					row[fieldName] = value;
				}
			});
			acc.push(row);
			return acc;
		}, []);
		return rows;
	}

	configExcelParserIframe() {
		const container = this.getIframeContainer();
		this.excelParserIframe = new ExcelParserIframe(container);
		this.excelParserIframe.on(messageTypes.fileSelected, (file) => {
			this.uploadedFile = file;
			this.recordsForUpload = [];
			if (this.isFileSizeError) {
				return;
			}
			this.isLoading = true;
			this.excelParserIframe.postMessage({
				type: messageTypes.parseSelectedFile
			});
		});
		this.excelParserIframe.on(messageTypes.fileParsed, (file) => {
			this.isLoading = false;
			this.uploadedFile = file;
			this.recordsForUpload = this.buildRecordsForUpload(file.data);
		});

		this.excelParserIframe.on(messageTypes.error, (err) => {
			this.isLoading = false;
			const errMessage = errorsService.buildServerErrorsString(err);
			toastService.error(this, { message: errMessage });
		});
	}

	formFieldChangeHandler(event) {
		const { target } = event;
		const fieldData = formsService.fieldChangedHandler(target);
		// if(formFieldNames.requestType)
		if ((fieldData.requestType == 'information' || fieldData.requestType == 'mobility') && this.isAuthorizedSignature) { //&& this.hasSettlements
			this.requierdChecked = true;
			this.requiredEndDealChecked = false;
			this.requiredSignature = false;
		} else if (fieldData.requestType == 'endDeal' && this.isAuthorizedSignature) {
			this.requierdChecked = false;
			this.requiredEndDealChecked = true;
			this.requiredSignature = true;
		}else if(!this.isAuthorizedSignature){
			this.requierdChecked = false;
			this.requiredEndDealChecked = false;
			this.requiredSignature = false;
		}
		this.editData = Object.assign(this.editData, fieldData);
		switch (target.name) {
			case formFieldNames.requestTypeHD: {
				this.requestTypeTitleChangeHandler();
				break;
			}
			case formFieldNames.requestType: {
				this.requestTypeChangeHandler();
				break;
			}
			case formFieldNames.settlement: {
				this.settlementOptions.forEach(set => {
					if (set.value == fieldData.settlement) {
						if (set.recordTypeName == 'New Settlement' && this.editData.requestType == 'mobility') {
							this.isNewSettlement = true;
						} else {
							this.isNewSettlement = false;
						}
					}
				});
				this.settlementChangeHandler();
				break;
			}
			default: {}
		}
		// this.logEditData();
	}

	configFormDetails(data) {
		const requestTypes = data.requestTypes.map((item) => { return Object.assign({}, item, { isDisabled: !item.isActive }); });
		const formDetails = { requestTypes, requestTypesMap: utils.buildMapFromArray(requestTypes, 'value') };
		const requestTypesHD = data.typeRequests;
		const formDetailsHD = { requestTypesHD, requestTypesMapHD: utils.buildMapFromArray(requestTypesHD, 'value') };
		this.formDetails = formDetails;
		if (this.formDetails) { this.isAuthorizedSignature = formDetails.requestTypes[0].isAuthorizedSignature; }
		this.formDetailsHD = formDetailsHD;
		this.isInited = true;
	}

	uploadClickHandler(event) {		
		this.excelParserIframe.postMessage({ type: messageTypes.triggerInputClick });
	}

	updateProgress(current, total) {
		this.uploadingProgress = { current: current, total: total, percent: Math.floor((current / total) * 100) };
	}

	validate() {
		let isValid = true;
		const { requestType, settlement } = this.editData;
		if (!requestType) {
			return false;
		}
		if (this.hasSettlements && !settlement) {
			return false;
		}
		if (this.isLimitReached) {
			return false;
		}

		if (!this.hasRecordsForUpload) {
			return false;
		}

		return isValid;
	}

	handleClickCheckbox(event) {
		if (event.target.checked) {
			this.isChecked = true;
		} else {
			this.isChecked = false;
		}
	}
	


    requestTypeTitleChangeHandler() {
		this.resetRequestType();
		this.resetSettlment();
		this.resetUploadedData();
	}

	requestTypeChangeHandler() {
		this.resetSettlment();
		this.resetUploadedData();
	}

	settlementChangeHandler() {
		this.resetUploadedData();
	}

	resetRequestType() {
		this.editData.requestType = null;
	}

	resetSettlment() {
		this.editData.settlement = null;
	}

	resetUploadedData() {
		this.uploadedFile = null;
		this.recordsForUpload = [];
	}

	fetchFormDetails() {
		this.resetErrors();
		this.isLoading = true;
		uploadCsvRequestService.getFormDetails().then((res) => {
			this.isLoading = false;
			this.configFormDetails(res);
		}).catch((err) => {
			this.isLoading = false;
			this.errors = errorsService.buildServerErrorsArray(err);
		});
	}

	cancelClickHandler() {
		console.log("cancelClickHandler 310");
		this.emitClose();
		//this.isDone = true;
		this.isLoading = false;
	 	this.uploadResults = [{ isSuccess:false, successRecords: 0, failedRecords:0,errors: [],errorUploads:[],current:0, total: 0}];
		this.resetErrors();
		setTimeout(this.chunkFunc, 1);
	}

	closeErrorsHandler() {
		this.resetErrors();
	}

	resetErrors() {
		this.errors = [];
	}

	emitClose(result) {
		modalService.emitCloseModal(this, result);
	}

	logEditData() {
		console.log(utils.unproxyData(this.editData));
	}


	////////////////////////////////////////////////////////////////
	///////////////////////////// GETTERS //////////////////////////
	////////////////////////////////////////////////////////////////

	
	get uploadCompletedText() {
		// if (this.isErrorUpload) {
		// 	return format('תהליך העלאת קובץ האקסל נכשל. אנא בדקו את גודל הקובץ, ו/או הפורמט בו עלה.', {allRecordsNumber: this.uploadResults[0].total,succeededRecordsNumber: this.uploadResults[0].successRecords,failedRecordsNumber: this.uploadResults[0].failedRecords });
		// } else {
			// if (this.uploadResults.failedRecords != 0) {
			// 	return '';
			// } else {
				return format(labels.UploadCompletedText, {allRecordsNumber: this.uploadResults[0].total,succeededRecordsNumber: this.uploadResults[0].successRecords,failedRecordsNumber: this.uploadResults[0].failedRecords });	
			//}
		//}
	}

	get uploadingProgressText() {
		console.log("uploadingProgressText line 525",this.uploadingProgress);
		if (!this.uploadingProgress) {
			return '';
		}
		return `${this.uploadResults[0].total}/${this.uploadResults[0].successRecords} (${this.uploadingProgress.percent}%)`;
	}

	get labels() {
		return labels;
	}

	get icons() {
		return icons;
	}

	get formFieldNames() {
		return formFieldNames;
	}

	
get isSubmitButtonDisabled() {
		if (!this.isAuthorizedSignature && this.isLoading && !this.validate()) {
			return false;
		} else if (this.isAuthorizedSignature && this.requierdChecked && this.isChecked && this.isLoading && !this.validate()) {
			return false;
		} else if (this.requierdChecked && !this.isChecked) {
			return true;
		}
		return this.isLoading || !this.validate();
	}

	get hasSettlements() {
		const { requestType } = this.editData;
		const option = this.formDetails.requestTypesMap[requestType];
		if (option) {
			const { settlements } = option;
			return settlements && settlements.length > 0;
		}
		return false;
	}

	get hasRequestType() {
		const {requestTypeHD} = this.editData;
		const option = this.formDetailsHD.requestTypesMapHD[requestTypeHD];
		if (option) {
			//const { requestType } = option;
			return true; //requestType && requestType.length > 0;
		}
		return false;
	}

	get requestTypeOptions() {
		const options = this.formDetails.requestTypes;
		const { requestType} = this.editData;
		if (Array.isArray(options)) {
			return options.map((option) => {
				return Object.assign({}, option, { isChecked: requestType === option.value, key: `radio-${idGeneratorService.guid()}`});
			});
		}
		return [];
	}

	get requestTypeTitleOptions() {
		const optionTitle = this.formDetailsHD.requestTypesHD;
		const {requestTypeHD} = this.editData;
		if (Array.isArray(optionTitle)) {
			return optionTitle.map((option) => {
				return Object.assign({}, option, {isChecked: requestTypeHD === option.value, key: `radio-${idGeneratorService.guid()}`});
			});
		}
		return [];
	}

	get documentUrl() {
		const { requestTypeHD } = this.editData;
		if (requestTypeHD == 'HistoricalDistributor') { // מחלק
			return sheetUrlHD;
		}
		return sheetUrl;
		// const { requestType } = this.editData;
		// const option = this.formDetails.requestTypesMap[requestType];
		// if (option) {
		//   return option.documentUrl;
		// }
		// return null;
	}

	get settlementOptions() {
		const {requestType, settlement} = this.editData;
		const option = this.formDetails.requestTypesMap[requestType];

		if (option) {
			const {settlements} = option;
			if (Array.isArray(settlements)) {
				return settlements.map((option) => {
					return Object.assign({}, option, {isChecked: settlement === option.value, key: `radio-${idGeneratorService.guid()}`});});
			}
		}
		return [];
	}

	get isLimitReached() {
		const { settlement } = this.editData;
		const settlementOption = this.settlementOptions.find((item) => item.value === settlement);
		return settlementOption && settlementOption.isLimitReached;
	}

	get isCsvContainerVisible() {
		const {requestType, settlement} = this.editData;
		this.mobilityFutureError = '';
		if (requestType) {
			if (!this.hasSettlements) {
				this.mobilityFutureError = this.labels.MobilityFutureSupplierError;
				return false;
			}
			if (settlement) {
				return true;
			}
		}
		return false;
	}

	get isCsvUploadVisible() {
		const {requestType,settlement} = this.editData;
		return !this.isLimitReached;
	}

	get hasRecordsForUpload() { // return true/false, responsible on submit btn disable (true=disable)
		return this.recordsForUpload.length > 0;
	}

	get hasFailedUploadRecords() {
		// if (!this.uploadResults) {
		// 	return false;
		// }
		// return this.uploadResults[0].errorUploads.length > 0;
		return false; // according to Dana, hide it at the moment 15.7
	}

	get numberOfRecordsText() {
		return format(labels.NumberOfRecords, {number: this.recordsForUpload.length});
	}


	get isFileSizeError() {
		 return this.uploadedFile && this.uploadedFile.size > maxFileSize;
	}

	get uploadedFileName() {
		return this.uploadedFile && this.uploadedFile.name;
	}

	getIframeContainer() {
		return this.template.querySelector('[data-iframe-container]');
	}

	getFormFields() {
		return [...this.template.querySelectorAll('[data-form-field]')];
	}
		// uploadCsvRequestService
	//   .uploadRecords(
	//     data, 
	//     this.recordsForUpload,
	//     (progressInfo) => {
	//       const { current, total } = progressInfo;

	//       this.uploadingProgress = {
	//         current: current,
	//         total: total,
	//         percent: Math.floor((current / total) * 100)
	//       };
	//     },
	//     () => this._isConnected
	//   )
	//   .then((result) => {
	//     this.isLoading = false; 
	//     //this.isProggressBar = true;
	//     this.uploadResults = result;  
//     this.uploadingProgress = null;
//     this.isDone = true;
//   })
//   .catch((err) => {
//     this.isLoading = false;
//     this.errors = errorsService.buildServerErrorsArray(err);
//   });

}