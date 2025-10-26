import { LightningElement,track,wire,api } from 'lwc';
import { operationOption,options } from './rollUpSummaryModalHelper';
import getAllObjects from "@salesforce/apex/RollUpSummaryControler.getAllObjects";
import getChildReferenceObject from "@salesforce/apex/RollUpSummaryControler.getChildReferenceObject";
import getfieldsName from "@salesforce/apex/RollUpSummaryControler.getfieldsName";
import saveToDB from "@salesforce/apex/RollUpSummaryControler.saveToDB";

export default class RollUpSummaryModal extends LightningElement {

   
    objectOptions;
    childObjectOptions;
    fieldsRelationOption;
    sourcefieldsOption;
    targetFieldsOption;
    sourceObjectValue;
    targetObjectValue;
    operationFieldValue;
    sourcefieldValue;
    targetFieldValue;
    @track filterCriteriaValue;
    isSelectedObj = false;
    isSelectedTargetObj = false;
    isSelectedRelationField = false;
    isOperationField = false;
    isSourceValue = false;
    isTargetField = false;
    isFilter= false;
    value;
    returnVal = [];

    get operationOption(){
        return operationOption;
    }

    get options(){
        return options;
    }
    

    @wire(getAllObjects,{} )
    WiredObjects_Type({ error, data }) {
        if (data) {
            try {
                //this.l_All_Types = data; 
                let options = [];
                for (var key in data) {
                    options.push({ label: data[key], value: data[key] });
                }
                this.objectOptions = options;
        }catch (error) {
            console.error('check error here', error);
        }
    }else if (error) {
        console.error('check error here', error);
    }
}

handleChange_getchildObj(event){
    //let param = [];
   // const actionName = event.detail.action.name;
    this.targetObjectValue = event.detail.value;
    this.isSelectedTargetObj = true;
    //param.push({parentObjectName:this.targetObjectValue});
    //console.log('param : '+param);
    //this.callApexMethod(actionName,param);
    this.getChildObject(this.targetObjectValue);
}
getChildObject(targetObjectValue){
    getChildReferenceObject({parentObjectName: targetObjectValue})
    .then(data => {
        if(data){
            let options = [];
            for (var key in data) {
                options.push({ label: data[key], value: data[key] });
                this.childObjectOptions = options;
            }
        }else{
            console.error('no object found');
        }
    }).catch(error => {
        console.error("Problem Occurred in getJobProducts:\n" + error);
    });

}
handleSourceObjectChange(event){
    this.sourceObjectValue = event.detail.value;
    this.isSelectedObj = true;
}

handleOperationFieldChange(event){
    this.operationFieldValue = event.detail.value;
    this.isOperationField = true;
    this.getfieldsObjectName(this.sourceObjectValue,this.operationFieldValue,true);
}
handleSourceFieldChange(event){
    this.sourcefieldValue = event.detail.value;
    this.isSourceValue = true;
    this.getfieldsObjectName(this.targetObjectValue,this.operationFieldValue,false);
}
handleTargetFieldChange(event){
    this.targetFieldValue = event.detail.value;
    this.isTargetField = true;
}

getfieldsObjectName(objName,operationFieldValue,issrc){

    getfieldsName({objectName : objName,operationType:operationFieldValue,isSource:issrc})
        .then(data => {
            if (data) {
                let options = [];
                for (var key in data) {
                    options.push({ label: data[key], value: data[key] });
                }
                if(!this.isSourceValue){
                    this.sourcefieldsOption = options;
                }else{
                    this.targetFieldsOption = options;
                }
                
            } else {
                console.error('no fields found');
            }

        }).catch(error => {
            console.error("Problem Occurred " + error);
        });
        
    }

    handleChange(event){
        this.value = event.detail.value;
        this.isFilter = this.value == 'filter' ? true : false;
    }

    handleFilterCriteria(event){
        this.filterCriteriaValue = event.detail.value;
    }

    @api
    saveRecordToDB(){
        console.log(this.filterCriteriaValue);
        saveToDB({sourceObj:this.sourceObjectValue,targetObj:this.targetObjectValue,sourceField:this.sourcefieldValue,targetField:this.targetFieldValue,operationTyp:this.operationFieldValue,filter:this.filterCriteriaValue})
        .then(data => {
            if(data == 'SUCCESS'){
                alert('Your details saved succesfuly');
            }

        }).catch(error=>{
            console.error("Problem Occurred " + error);
        });
    }

   
}