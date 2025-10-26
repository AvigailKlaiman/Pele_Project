import { LightningElement, api } from 'lwc';
import { FlowAttributeChangeEvent } from "lightning/flowSupport";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import removeContentDocument from '@salesforce/apex/StandartFileUploader_LWCController.removeContentDocument';
import updateFilesNames from '@salesforce/apex/StandartFileUploader_LWCController.updateFilesNames';
import searchFile from '@salesforce/apex/StandartFileUploader_LWCController.searchFile';
import checkIfIsInFileUpload from '@salesforce/apex/StandartFileUploader_LWCController.checkIfIsInFileUpload';

export default class StandartFileUploader extends LightningElement {
    @api parentId = '';
    @api acceptedFormats;
    @api forbiddenFormats;
    @api forbiddenFileMessage = '';
    @api isRequired;
    @api missingValueMessage = 'Please upload a file!';
    @api contentId;
    @api contentIds = [];
    @api maxFileSize = 2000; //2GB, like Salesforce's limit
    @api fileNameInSalesforce = undefined;   
    @api title;
    uploadSuccess = false;
    successMessage = '';
    error = false;
    allowMultiple = false;

    //Validates that a file was uploaded/found and returns isValid true/false accordingly
    @api validate() {
        if (this.uploadSuccess) {
            console.log('VALID!');
            return {
                isValid: true,
            };
        } else if (!this.isRequired && !this.uploadSuccess) {
            console.log('VALID!');
            return {
                isValid: true,
            };
        } else if (this.isRequired && !this.uploadSuccess) {
            console.log('INVALID!');
            return {
                isValid: false,
                errorMessage: this.missingValueMessage
            };
        }
    }


    isInFileUpload() {
        return checkIfIsInFileUpload({
            idParent: this.parentId
        })
            .then(result => {
                return result;
            })
            .catch(error => {
                console.log('isInFileUpload: Error occurred' + JSON.stringify(error));
                return;
            });
    }

    async connectedCallback() {
        var promise = this.isInFileUpload();
        let bool = await promise;
        console.log('bool --> ' + bool);
        if (bool == true) {
            //this.searchForExistingFile();
        }
    }

    searchForExistingFile() {
        console.log('in SearchFile');
        searchFile({
            idParent: this.parentId
        })
            .then(result => {
                if (result != null) {
                    console.log('searchFile result --> ' + JSON.stringify(result));
                    this.uploadSuccess = true;
                    this.contentId = result.ContentDocumentId;
                    this.contentIds.push(this.contentId);                    
                    console.log('searchForExistingFile this.contentId --> ' + this.contentId);
                    console.log('searchForExistingFile result.Title --> ' +  result.Title);
                    this.fileNameInSalesforce = result.Title;
                    this.successMessage = this.fileNameInSalesforce;
                    this.dispatchContentVersionId();
                } else {
                    console.log('SearchFile: None Found');
                }
            })
            .catch(error => {
                console.log('SearchFile: Error occurred: ' + JSON.stringify(error));
            });
    }

    dispatchContentVersionId() {
        let attributeChangeEvent = new FlowAttributeChangeEvent('contentId', this.contentId);
        this.dispatchEvent(attributeChangeEvent);
    }

    handleUploadFinished(event) {
        this.uploadedFiles = event.detail.files;
        if(this.uploadedFiles.length> 0){
            this.uploadSuccess = true;
            this.contentId = this.uploadedFiles[0].documentId;
            this.contentIds = [this.contentId];
            if(this.fileNameInSalesforce != undefined){
                this.renameFiles();
            } else { 
                this.fileNameInSalesforce = this.uploadedFiles[0].Title;
            }
            this.successMessage =  this.fileNameInSalesforce;
            this.dispatchContentVersionId();
        }
        else {
            alert('No files were uploaded! ');
        }
    }

    renameFiles(){
        updateFilesNames({
            idsList: this.contentIds,
            fileName : this.fileNameInSalesforce
        })
            .then(result => {
                console.log('rename: ' + result);
            })
            .catch(error =>{
                console.error('Failed to rename files: ' + JSON.stringify(error));
            })
    }
    

    //removes the uploaded/found file by the contentId 
    removeFiles() {
        removeContentDocument({
            idsList: this.contentIds
        })
            .then(result => {
                if (result == 'SUCCESS') {
                    this.uploadSuccess = false;
                    this.uploadedFiles = [];
                    this.contentId = null;
                    this.contentIds = null;
                    this.dispatchContentVersionId();
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'File(s) removed successfully',
                            variant: 'success'
                        })
                    );
                } else {
                    console.error('Error occurred:' + result);
                }
            })
            .catch(error => {
                this.uploadSuccess = false;
                let errorMessage = JSON.stringify(error);
                console.error('Error deleting file: ' + errorMessage);
                this.error = errorMessage;
            });
    }
}