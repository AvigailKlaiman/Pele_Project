import { LightningElement,track,api } from 'lwc';
import { NavigationMixin,CurrentPageReference  } from 'lightning/navigation';
import {options,ActionOptions,ActionOption} from './navigationEverywhereHelper'
//import JigsawImportLimitOverride from '@salesforce/schema/User.JigsawImportLimitOverride';

export default class NavigateEverywhereAction extends NavigationMixin(LightningElement) {


    @api DestinationType;
    @api DestinationName;
    @api RecordId;
    @api RelatedObject;
    @api ObjectApiName;
    @api URLvalue;
    @api Action;
    @api DestinationType2;
    @api usedInCommunity;
   
   // @api isDisabled = false;
   /*@api value;
   @api destinationNameVal;
   @api desRecordIdVal;
   @api relationshipVal;
   @api desObjApiVal;
   @api desURLval;
   @api desActionValue;*/
    
    isDestinationName = false;
    isDestinationAction = false;
    isDestinationActionFilter = false;
    isDestinationRecordId = false;
    isDestinationURL = false;
    isRelationshipName = false;
    isApp = false;
    DestinationNamePH;
    DestinationActionPH;
    DestinationActionFilterPH;
    DestinationRecordIdPH;
    RelationshipPH;
    buttonClicked;
    isShow = false;

    @track cssClass = 'slds-button slds-button_neutral';
    @track iconName = 'utility:close';

    get options() {
        return options;
    }

    get ActionOptions() {    
        return this.DestinationType2 == 'Object' ? ActionOption : ActionOptions;
    }

    getBaseUrl() {
        let baseUrl = location.href.substring(0, location.href.indexOf("/s")) + '/';
        return baseUrl;
    }

    connectedCallback(){
        console.log('****here => ');
        if(this.DestinationType2 != null){
            this.navigationToActions();
        }
        let basUrl = this.getBaseUrl();
        console.log('****basUrl => '+basUrl);
        
    }

    navigationToActions(event){
        switch (this.DestinationType2){
            case 'Object':
                console.log('****Object => ');
                this.navigateToNewObjectPage();
                break;
            case 'Record':
                this.navigateToRecordPage();
                break;
            case 'relatedList':
                this.navigateToRelatedList();
                break;
            case 'namedPage':
                this.navigateToNamedPage();
                break;
            case 'customTab':
                this.navigateToTab();
                break;
            case 'URL':
                this.navigateToWebPage();
                break;
            case 'appPage':
                this.navigateToApp();
                break;
        }
    }

    navigateToNewObjectPage() {
        //if(!this.usedInCommunity){
            if(this.Action == 'new'){
                this[NavigationMixin.Navigate]({
                    type: 'standard__objectPage',
                    attributes: {
                        objectApiName: this.DestinationName,
                        actionName: this.Action,
                    },               
                });
            }else if(this.Action == 'list'){
                this.navigateToList();
            }
            
        /*}/*else if(this.usedInCommunity){
            let baseUrl = this.getBaseUrl();
            baseUrl += 'o/'+this.DestinationName+'/'+this.Action;
            console.log(baseUrl);
            this.navigateInCommunity(baseUrl);
        }*/
        
    }

    navigateToList(){
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: this.DestinationName,
                actionName: this.Action,
            },
            state:{
                filterName: this.ObjectApiName
            },
        });
    }

    navigateToRecordPage() {
        if(!this.usedInCommunity){
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.RecordId,
                objectApiName: this.DestinationName,
                actionName: this.Action
            },
           
        });
    }else if(this.usedInCommunity){
            let baseUrl = this.getBaseUrl();
            console.log(this.RecordId);
            baseUrl +='s/'+this.DestinationName+'/'+this.RecordId;
            console.log(baseUrl);
            this.navigateInCommunity(baseUrl);
            }
    }

    navigateToRelatedList() {
        if(!this.usedInCommunity){
        this[NavigationMixin.Navigate]({
            type: 'standard__recordRelationshipPage',
            attributes: {
                recordId: this.RecordId,
                objectApiName:  this.DestinationName,
                relationshipApiName: this.RelatedObject,
                actionName: this.Action
            },
        });
    }else if(this.usedInCommunity){
        this[NavigationMixin.Navigate]({
            type: "comm__externalRecordRelationshipPage",
            attributes: {
                recordId: this.RecordId,
                objectType:this.DestinationName,
            },
        });
        }
    }
    navigateToNamedPage() {
        if (!this.usedInCommunity) {
        this[NavigationMixin.Navigate]({
            type: 'standard__namedPage',
            attributes: {
                pageName: this.DestinationName
            },
        });
    }else if(this.usedInCommunity){
        this[NavigationMixin.Navigate]({
            type: "comm__namedPage",
            attributes: {
                name: this.DestinationName
            }
        });
       
        }
    }

    navigateInCommunity(baseUrl){
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                                    ///sfc/servlet.shepherd/version/renditionDownload?rendition=THUMB720BY480&versionId=	
                    url: baseUrl,// + `sfsites/c/sfc/servlet.shepherd/version/renditionDownload?rendition=SVGZ&versionId=${this.RecordId}&operationContext=${this.DestinationName}&page=0`,
                }
                
            }, false);
    }

    navigateToTab() {
        this[NavigationMixin.Navigate]({
            type: 'standard__navItemPage',
            attributes: {
                //Name of any CustomTab. Visualforce tabs, web tabs, Lightning Pages, and Lightning Component tabs
                apiName: this.DestinationName,
            },
        });
    }

    navigateToWebPage() {
        this[NavigationMixin.Navigate]({
            "type": "standard__webPage",
            "attributes": {
                "url": this.URLvalue
            }
        });
    }

    navigateToApp() {
        if(this.buttonClicked){
            this.navigateToRecordPageApp();
        }else{
            this[NavigationMixin.Navigate]({
                type : "standard__app",
                attributes: {
                appTarget: this.DestinationName,
                }
            });
        }
        
      }

    navigateToRecordPageApp() {
        this[NavigationMixin.Navigate]({
            type : "standard__app",
            attributes: {
              appTarget: this.DestinationName,
              pageRef: {
                type: "standard__recordPage",
                attributes: {
                  recordId: this.RecordId,
                  objectApiName: this.ObjectApiName,
                  actionName: this.Action
                }
              }
            }
          });
    }


    handleDesName(event){
        this.DestinationName = event.target.value;
    }

    handleActionChange(event){
        this.Action = event.detail.value;
    }

    handleChange(event) {
        this.resetFields();
        this.DestinationType2 = event.detail.value;
        this.showFields(); 
    }
    handleDesRecordId(event){
        this.RecordId = event.target.value;
    }
    handleRelationShip(event){
        this.RelatedObject = event.target.value;
    }
    handleDesURLval(event){
        this.URLvalue = event.target.value;
    }
    handledesObjApiVal(event){
        this.ObjectApiName = event.target.value;
    }
    handleToggleClick() {
        this.buttonClicked = !this.buttonClicked; //set to true if false, false if true.
        this.cssClass = this.buttonClicked ? 'slds-button slds-button_outline-brand' : 'slds-button slds-button_neutral';
        this.iconName = this.buttonClicked ? 'utility:check' : 'utility:close';
        if(this.buttonClicked){
            this.isDestinationRecordId = true;
            this.isDestinationAction = true;
        }else{
            this.isDestinationRecordId = false;
            this.isDestinationAction = false;
        }
    }
    
    showFields(){
        switch(this.DestinationType2){
            case 'Object':
                this.isDestinationName = true;
                this.isDestinationAction = true;
                this.DestinationNamePH = 'Destination Object Name';
                this.setActionOptionsDefult('Object');
                break;
            case 'Record':
                this.isDestinationAction = true;
                this.isDestinationRecordId = true;
                this.DestinationRecordIdPH = 'RecordId';
                break;
            case 'appPage':
                this.isDestinationName = true;
                this.isApp = true;
                this.DestinationNamePH = 'Destination appId OR appDeveloperName';
                this.handleToggleClick();
                break;
            case 'URL':
                this.isDestinationURL = true;
                break;
            case 'namedPage':
                this.isDestinationName = true;
                this.DestinationNamePH = 'specific Named Page';
                break;
            case 'customTab':
                this.isDestinationName = true;
                this.DestinationNamePH = 'unique name of a CustomTab';
                break;
            case 'knowledgePage':
                this.isDestinationURL = true;
                this.isDestinationName = true;
                this.DestinationNamePH = 'ArticleType API name of the Knowledge Article record';
                break;
            case 'relatedList':
                this.isDestinationRecordId = true;
                this.isDestinationName = true;
                this.isRelationshipName = true;
                this.isDestinationAction = true;
                this.DestinationNamePH = 'Object Name';
                this.RelationshipPH = 'Relationship Object Name';
                this.DestinationRecordIdPH = 'RecordId';
                this.setActionOptionsDefult('relatedList');
                break;
        }
    }

    setActionOptionsDefult(actionName){
        this.Action = actionName == 'Object' ? this.ActionOptions[0].value : this.ActionOptions[1].value;
        this.isDisabled = true;
    }

    resetFields(){
        this.isDestinationName = false;
        this.isDestinationAction = false;
        this.isDestinationActionFilter = false;
        this.isDestinationRecordId = false;
        this.isDestinationURL = false;
        this.isRelationshipName = false;
        this.isDisabled = false;
        this.isApp = false;
        this.DestinationName= '';
        this.Action = '';
        this.RecordId = '';
        this.buttonClicked = false;
        this.ObjectApiName = '';
    }
}