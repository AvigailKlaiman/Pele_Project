import { LightningElement, track, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import USER_ID from '@salesforce/user/Id';
import CONTACTNAME_FIELD from '@salesforce/schema/User.Contact.Name';
import ACCOUNTNAME_FIELD from '@salesforce/schema/User.Account.Name';

export default class GreetingCommunityUser extends LightningElement {

    firstName;
    secondName;
    @track greeting;

    @wire(getRecord, {
        recordId: USER_ID,
        fields: [CONTACTNAME_FIELD, ACCOUNTNAME_FIELD]
    }) wireuser({
        error,
        data
    }) {
        if (error) {
           this.error = error ; 
        } else if (data) {
            this.firstName = data.fields.Contact.value != null ? data.fields.Contact.value.fields.Name.value : '';
            this.secondName = data.fields.Account.value != null ? data.fields.Account.value.fields.Name.value : '';
            this.greeting = `שלום ${this.firstName}, ${this.secondName}`;
        }
    }
}