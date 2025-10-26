/*
 * @author Yulia Liberman <yliberman@deloitte.co.il>
 * @version 1.0
 * @created 05-01-2021
 * @modified DD-MM-YYYY
 *
 * @Description: Represents an input row for contact details.
 * Used by lwc addContactTable 
 */
import { LightningElement, api } from 'lwc';

export default class AddContactRow extends LightningElement {

    @api labels;
    @api idTypePicklist;
    @api rolesPicklist;
    @api rowNum=1;
    @api isDeleteShown=false;
    @api isLast = false;
    @api isRowDefined=false;
    @api submitToParent(){
        let rowData={'key':this.rowNum, 
                    'IDType':this.idtype,
                    'IDNum':this.idnum,
                    'FirstName':this.firstName,
                    'LastName' : this.lastName,
                    'Email' : this.email,
                    'Phone' : this.phone,
                    'Role' : this.role,
                    'MobilePhone':this.mobilePhone,
                    'Fax':this.fax,
                    'MailinApproved':this.mailingApproved,
                    'PortalUser':this.isPortalUser,
                    'Name' : this.lastName +' ' + this.firstName,
                }
        return rowData;        
    }
    @api resetRow(){
        this.idnum = '';
        this.firstName = '';
        this.lastName = '';
        this.email = '';
        this.phone = '';
        this.mobilePhone = '';
        this.fax = '';
        this.role = '';
        this.idtype = '';
        this.mailingApproved = false;
        this.isPortalUser = false;
    }

    rowDataSet=[];
    idnum = '';
    firstName = '';
    lastName = '';
    email = '';
    phone = '';
    mobilePhone = '';
    fax = '';
    role = '';
    idtype = '';
    mailingApproved = false;
    isPortalUser = false;

    connectedCallback(){
        this.isDeleteShown = this.rowNum > 1 ? true : false;
        this.rowNumbmer=this.rowNum;
        this.isRowDefined= true;
    }

    handleInputChange(event){
        if (event.target.name == "mailingApproved" || event.target.name == "isPortalUser"){
            this[event.target.name] = event.target.checked;
        }else{
            this[event.target.name] = event.detail.value;
        }
    }

    /*Handle delete row action. Dispatch an event to parent*/
    deleterow() {
        let selectedEvent = new CustomEvent("deletecmp", { detail: this.rowNum });
        this.dispatchEvent(selectedEvent);
        console.log("dispached delete");
    }

    /*Handle add row action. Dispatch an event to parent*/
    add() {
        let selectedEvent = new CustomEvent("addcmp", /*{ detail: table }*/);
        this.dispatchEvent(selectedEvent);
        console.log("dispached add" + JSON.stringify(selectedEvent));
    }

}