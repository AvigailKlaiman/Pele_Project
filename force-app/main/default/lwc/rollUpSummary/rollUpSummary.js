import { LightningElement,track,wire,api} from 'lwc';
import { columns } from './rollUpSummaryHelper';
import deleteRecord from "@salesforce/apex/RollUpSummaryControler.deleteRecord";
import isActivateRecord from '@salesforce/apex/RollUpSummaryControler.isActivateRecord';
import getDatatableRow from '@salesforce/apex/RollUpSummaryControler.getDatatableRow';





export default class RollUpSummary extends LightningElement {

    @track isModalOpen = false;
    //@track datatableRow;



    get tableColumns(){
        return columns;
    }

    @wire(getDatatableRow)
    datatableRow;

    handleRowAction(event){
        const actionName = event.detail.action.name;
        const row = event.detail.row;
        console.log('actionName : '+actionName + 'row: '+row);
        switch (actionName){
            case 'Active':
                this.isActivate(true,row);
                break;
            case 'deActive':
                this.isActivate(false,row);
                break;
            case 'delete':
                this.deleteRecordFromDB(row);
                break;

        }
    }


    isActivate(isActv,row){
        console.log(isActv +' : '+ row);
        isActivateRecord({isActive: isActv ,recordId:row.Id })
        .then(data => {
            console.log(data);
            if(data = 'SUCCESS'){
                this.dispatchEvent(new CloseActionScreenEvent());
                eval("$A.get('e.force:refreshView').fire();")
            }
        }).catch(error => {
            console.log();
        });

    }

    deleteRecordFromDB(row){
        deleteRecord({recordId : row.Id })
        .then(data => {
            console.error("data" + data);
        }).catch(error => {
            console.error("Problem Occurred in getJobProducts:\n" + error);
        });

    }

    openModal() {
        // to open modal set isModalOpen tarck value as true
        this.isModalOpen = true;
    }
    closeModal() {
        // to close modal set isModalOpen tarck value as false
        this.isModalOpen = false;
    }
    submitDetails() {
        // to close modal set isModalOpen tarck value as false
        //Add your code to call apex method or do some processing
        this.isModalOpen = false;
    }
    saveStep(){
        const objChild = this.template.querySelector('c-roll-up-summary-modal');
        objChild.saveRecordToDB(this.strContactName);
        this.closeModal();
    }




    
}