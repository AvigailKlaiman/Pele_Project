/*
 * @author Yulia Liberman <yliberman@deloitte.co.il>
 * @version 1.0
 * @created 05-01-2021
 * @modified DD-MM-YYYY
 *
 * @Description: Display input fields to add contacts for a partner in CSConnect.
 * Used by a login flow and a button on the community
 */

import { LightningElement, track, api } from 'lwc';
import getPickListValues from "@salesforce/apex/AddContactTable_LWC_Ctrl.getPickListValues";
import checkIfContactsExistsByEmail from "@salesforce/apex/AddContactTable_LWC_Ctrl.checkIfContactsExistsByEmail";
import checkIfContactsExistsByAccNum from "@salesforce/apex/AddContactTable_LWC_Ctrl.checkIfContactsExistsByAccNum";
import createCustomers from "@salesforce/apex/AddContactTable_LWC_Ctrl.createCustomers";
import { FlowNavigationNextEvent, FlowNavigationBackEvent } from 'lightning/flowSupport';
import {labels} from './addContactTableHelper.js';

export default class AddContactTable extends LightningElement {

    @api accountRecordId = '0013M000007AFZmQAO';
    @api skipped = false;
    @api isLoginFLow = false;
    @api isUtilityBar = false;
    @api rowsDataList = [];

    @track rowsList = [];
    @track counter = 1;
    @track isLast = false;
    @track error = false;
    @track allSet = false;
    @track isSuccsess = false;
    idTypePicklist = [];
    rolesPicklist = [];
    labels;
    tableClass;
    submitBtnClass;
    showErrors = [];

    /*initial the tables*/
    connectedCallback() {
        getPickListValues({object_name: 'Contact', field_name: 'TypeID__c'})
        .then(result => {
            Object.keys(result).forEach(key => {
                this.idTypePicklist = [...this.idTypePicklist, {label:result[key], value:key}];
            })
          })
        .catch(error => {
            console.error(error);
        });
        getPickListValues({object_name: 'Contact', field_name: 'Contact_Role__c'})
        .then(result => {
            Object.keys(result).forEach(key => {
                this.rolesPicklist = [...this.rolesPicklist, {label:result[key], value:key}];
            })
          })
        .catch(error => {
            console.error(error);
        });
        this.rowsList = [...this.rowsList,{
                            key: this.counter,
                            rowNum: this.counter,
                            isLast: true,
                            isDeleteShown: false}];
        this.labels = labels;
        this.tableClass = this.isUtilityBar ? 'slds-table slds-table--bordered slds-box' : 'slds-table slds-table--bordered slds-box table';
        this.submitBtnClass = this.isUtilityBar ? '' : 'submitBtn';
    }

    deleteCmp(event) {
        console.log('*** received delete');
        const deleteRowNum = event.detail;
        this.counter = this.counter - 1;
        for (let i = 0; i < this.rowsList.length; i++) {
            if (this.rowsList[i].key == deleteRowNum) {
                this.rowsList.splice(i, 1);
            }
        }
        for (let i = 0; i < this.rowsList.length; i++) {
            this.rowsList[i].key = i + 1;
            this.rowsList[i].rowNum = i + 1;
            this.rowsList[i].isLast = false;
            if (this.rowsList.length == i + 1) {
                this.rowsList[i].isLast = true;
            }
        }
    }

    addCmp() {
        this.template.querySelectorAll('c-add-contact-row').forEach(row => {
            row.isLast = false;
        });
        for (let i = 0; i < this.rowsList.length; i++) {
            this.rowsList[i].isLast = false;
        }
        this.counter = this.counter + 1;
        this.rowsList = [
            ...this.rowsList,
            {
                key: this.counter,
                rowNum: this.counter,
                isLast: true,
                isDeleteShown: true
            }
        ];
    }

    reset() {
        this.rowsList = [];
        this.counter = 1;
        this.rowsList = [{
            key: this.counter,
            rowNum: this.counter,
            isLast: true,
            isDeleteShown: false}];
        this.template.querySelector('c-add-contact-row').resetRow();
    }

    async submit() {
        const childRows = this.template.querySelectorAll('c-add-contact-row');
        this.rowsDataList = [];
        this.showErrors = [];
        let isValid = true;        
        let emails = [];
        let ids = [];
        let rows = [];
        this.template.querySelectorAll('c-add-contact-row').forEach(row => {
            let returnedRow = row.submitToParent();
            rows = [...rows, returnedRow];
            if(emails.includes(returnedRow.Email)){
                this.showErrors.push('\n' + this.labels.errorDuplicateContNewEmail + ' \n ' +returnedRow.Email);
                isValid = false;
            } else if(returnedRow.Email.length > 0){
                emails.push(returnedRow.Email);
            }
            if(ids.includes(returnedRow.IDNum)){
                this.showErrors.push('\n' + this.labels.errorDuplicateContNewId + ' \n ' +returnedRow.IDNum);
                isValid = false;
            } else if(returnedRow.IDNum.length > 0){
                ids.push(returnedRow.IDNum);
            }
            if(returnedRow.IDType == '' || returnedRow.IDNum == '' || returnedRow.FirstName == '' || 
                returnedRow.LastName == '' || returnedRow.Email == ''|| returnedRow.MobilePhone == ''|| returnedRow.Role == ''){
                    this.showErrors.push('\n' + this.labels.mandatoryFieldsError);
                    isValid = false;
            }
        });
        var resultByEmail = await checkIfContactsExistsByEmail({emailsList: emails});
        if(resultByEmail != null){
            isValid = false;
            this.showErrors.push('\n ' + this.labels.errorDuplicate + ' \n ' + resultByEmail);
        }
        var resultByAcc = await checkIfContactsExistsByAccNum({contNumList: ids});
        if(resultByAcc != null){
            isValid = false;
            this.showErrors.push('\n ' + this.labels.errorDuplicateId + ' \n ' + resultByAcc);
        }
        if (isValid == false) {
            this.error = this.showErrors;
        } else {
            console.log('final rowsDataList: ' + JSON.stringify(rows));
            createCustomers({accId: this.accountRecordId, customersList: JSON.stringify(rows)})
            .then(result => {
                if(result == 'SUCCESS'){
                    this.isSuccsess = true;
                    const navigateNextEvent = new FlowNavigationNextEvent();
                    this.dispatchEvent(navigateNextEvent);
                } else {
                    this.showErrors.push('\n ' + result);
                    this.error = this.showErrors;
                }
              })
            .catch(error => {
                this.showErrors.push('\n ' + error);
                this.error = this.showErrors;
            });
        }
    }

    closePopup() {
        this.error = false;
    }

    previous() {
        const navigateBackEvent = new FlowNavigationBackEvent();
        this.dispatchEvent(navigateBackEvent);
    }

    skip() {
        this.skipped = true;
        const navigateNextEvent = new FlowNavigationNextEvent();
        this.dispatchEvent(navigateNextEvent);
    }

}