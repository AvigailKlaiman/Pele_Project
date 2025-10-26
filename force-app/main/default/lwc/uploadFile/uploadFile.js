import { LightningElement, api } from 'lwc';
import {ShowToastEvent} from 'lightning/platformShowToastEvent';
//import startProcessing from '@salesforce/apex/GIM_CsvUploader.startProcessing';

export default class UploadFile extends LightningElement {

    @api recordId;

    get acceptedFormats() {
        return ['.xlsx'];
    }

    handleUploadFinished(event){
        debugger
        let strFileNames = '';
        // Get the list of uploaded files
        const uploadedFiles = event.detail.files[0];
        //startProcessing({ DocId: this.recordId, Name: 'test'}) 
        alert( event.detail.files[0].Name);
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success!!',
                message: ' Following files uploaded Successfully: ',
                variant: 'success',
            }),
        )
    }

}