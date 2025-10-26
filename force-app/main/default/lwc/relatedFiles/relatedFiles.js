import { LightningElement, track, api } from 'lwc';
import getContentDetails from '@salesforce/apex/RelatedFiles_LWC_Ctrl.getContentDetails';
import deleteContentDocument from '@salesforce/apex/RelatedFiles_LWC_Ctrl.deleteContentDocument';
import { NavigationMixin } from 'lightning/navigation';
import { columns, labels } from './relatedFilesHelper.js'

export default class RelatedFiles extends NavigationMixin(LightningElement){
    
    @api title;
    @api showDetails;
    @api showFileUpload;
    @api showsync;
    @api recordId;
    @api childObjApiName;
    @api lookupField;
    @api usedInCommunity;
    @api showFilters;
    @api accept = '.csv,.doc,.xsl,.pdf,.png,.jpg,.jpeg,.docx,.doc';
    @api isGetParentAndChildFiles = false;
    @api isGetChildFiles = false;
    @api displayDeleteOpt;

    @track dataList;
    @track fullDataList;
    @track row = [];
    @track columnsList = [];

    labels;
    message = '';
    originalMessage = '';
    name = '';
    title = '';
    isShowPopUp = false;
    isCloseButtons = false;
    isConfirmButtons = false;
    isLoading = false;
    isValidate = false;

    connectedCallback() {
        this.labels = labels;
        if(!this.displayDeleteOpt){
            this.columnsList = columns.filter(obj => obj.fieldName !== 'delete' );
        } else {
            this.columnsList = columns;
        }

        console.log('#columnsList  ',JSON.stringify( this.columnsList));

        if (this.isGetChildFiles || this.isGetParentAndChildFiles) {
            if (this.childObjApiName == null) {
                this.handlePopUpParams(true, 'Add Params To Design', 'Please add the child object api name', 'show-msg-to-user',
                    "Add Params", false, true);
                return;
            }
            if (this.lookupField == null) {
                this.handlePopUpParams(true, 'Add Params To Design', 'Please add the lookup field api name', 'show-msg-to-user',
                    "Add Params", false, true);
                this.isValidate = true;
                return;
            }
        }
        this.isValidate = false;
        this.handleSync();
    }

    getBaseUrl() {
        let baseUrl = 'https://' + location.host + '/';
        return baseUrl;
    }

    handleRowAction(event) {

        const actionName = event.detail.action.name;
        const row = event.detail.row;
        switch (actionName) {
            case 'Preview':
                this.previewFile(row);
                break;
            case 'Download':
                this.downloadFile(row);
                break;
            case 'Delete':
                this.handleDelete(row);
                break;
            default:
        }
    }

    previewFile(file) {

        if (!this.usedInCommunity) {

            this[NavigationMixin.Navigate]({
                type: 'standard__namedPage',
                attributes: {
                    pageName: 'filePreview'
                },
                state: {
                    selectedRecordId: file.ContentDocumentId
                }
            });
        } else if (this.usedInCommunity) {

            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: file.fileUrl
                }
            }, false);
        }

    }

    downloadFile(file) {
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: file.downloadUrl
            }
        }, false
        );
    }

    handleDelete(row) {
        this.row = row;
        this.isShowPopUp = true;
        this.handlePopUpParams(true, this.labels.confirmDeletelabel, this.labels.confirmDeleteBodylabel, "deleteFile",
            "confirmModal", true, false)
    }

    handleDeleteFiles(row) {
        deleteContentDocument({
            contentDocumentId: row.ContentDocumentId
        })
            .then(result => {
                this.dataList = this.dataList.filter(item => {
                    return item.ContentDocumentId !== row.ContentDocumentId;
                });
                this.fullDataList = this.dataList;
                this.isShowPopUp = true;
                this.handlePopUpParams(true, 'Success!',  this.labels.confirmDeleteAns,
                    "show-msg-to-user", "Success!", false, true);
            })
            .catch(error => {
                console.error('**** error **** \n ', error)
            })
            .finally(() => {
                this.isLoading = false;
                this.row = [];
            });
    }

    handleSync() {
        let imageExtensions = ['png', 'jpg', 'gif'];
        let supportedIconExtensions = ['ai', 'attachment', 'audio', 'box_notes', 'csv', 'eps', 'excel', 'exe',
            'flash', 'folder', 'gdoc', 'gdocs', 'gform', 'gpres', 'gsheet', 'html', 'image', 'keynote', 'library_folder',
            'link', 'mp4', 'overlay', 'pack', 'pages', 'pdf', 'ppt', 'psd', 'quip_doc', 'quip_sheet', 'quip_slide',
            'rtf', 'slide', 'stypi', 'txt', 'unknown', 'video', 'visio', 'webex', 'word', 'xml', 'zip'];

        this.isLoading = true;
        getContentDetails({
            recordId: this.recordId,
            retriveFromChild: this.isGetChildFiles,
            childObjName: this.childObjApiName,
            lookupField: this.lookupField,
            isGetParentAndChildFiles: this.isGetParentAndChildFiles
        })
            .then(result => {
                let parsedData = JSON.parse(result);
                let stringifiedData = JSON.stringify(parsedData);
                let finalData = JSON.parse(stringifiedData);
                let baseUrl = this.getBaseUrl();
                finalData.forEach(file => {
                    file.downloadUrl = baseUrl + 'sfc/servlet.shepherd/document/download/' + file.ContentDocumentId;
                    file.fileUrl = baseUrl + 'sfc/servlet.shepherd/version/renditionDownload?rendition=THUMB720BY480&versionId=' + file.Id;
                    file.CREATED_BY = file.ContentDocument.CreatedBy.Name;
                    file.Size = this.formatBytes(file.ContentDocument.ContentSize, 2);
                    file.createdDate = this.formatDate(file.ContentDocument.CreatedDate);
                    file.cssClass = 'files-table';

                    let fileType = file.ContentDocument.FileExtension.toLowerCase();
                    file.icon = 'doctype:attachment';
                    if (imageExtensions.includes(fileType)) {
                        file.icon = 'doctype:image';
                    } else {
                        if (supportedIconExtensions.includes(fileType)) {
                            file.icon = 'doctype:' + fileType;
                        }
                    }
                });
                
                this.fullDataList = finalData;
                this.dataList = finalData;
            })
            .catch(error => {
                console.error('**** error **** \n ', error)
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    handleUploadFinished() {
        this.handleSync();
        //eval("$A.get('e.force:refreshView').fire();");
    }

    formatBytes(bytes, decimals) {
        if (bytes == 0) return '0 Bytes';
        var k = 1024,
            dm = decimals || 2,
            sizes = ['Bytes', 'KB', 'MB', 'GB', 'TB', 'PB', 'EB', 'ZB', 'YB'],
            i = Math.floor(Math.log(bytes) / Math.log(k));
        return parseFloat((bytes / Math.pow(k, i)).toFixed(dm)) + ' ' + sizes[i];
    }

    handleSearch(event) {
        let value = event.target.value;
        let name = event.target.name;
        debugger;
        if (name === 'Title') {
            this.dataList = this.fullDataList.filter(file => {
                return file.Title.toLowerCase().includes(value.toLowerCase());
            });
        } else if (name === 'Created By') {
            this.dataList = this.fullDataList.filter(file => {
                return file.CREATED_BY.toLowerCase().includes(value.toLowerCase());
            });
        }
    }

    formatDate(date){
        let _date = date.split('T')[0]
        let _hour = date.split('T')[1].slice(0, 8);
        return `${_date} ${_hour}`;
    }

    handleClickFromPopUp(event) {
        //when user clicks outside of the dialog area, the event is dispatched with detail value  as 1
        if (event.detail !== 1) {
            //you can do some custom logic here based on your scenario
            if (event.detail.originalMessage == 'deleteFile') {
                if (event.detail.status === 'cancel') {
                    this.isShowPopUp = false;
                    this.isLoading = false;
                } else {
                    this.handleDeleteFiles(this.row);
                }
                this.isShowPopUp = false;
            } else if (event.detail.originalMessage == 'show-msg-to-user') {
                this.isShowPopUp = false;

            }
        }
    }

    handlePopUpParams(isShow, title, message, originalMessage, name, isConfirmButtons, isCloseButtons) {
        this.isShowPopUp = isShow;
        this.title = title;
        this.message = message;
        this.originalMessage = originalMessage;
        this.name = name;
        this.isConfirmButtons = isConfirmButtons;
        this.isCloseButtons = isCloseButtons;
    }
}