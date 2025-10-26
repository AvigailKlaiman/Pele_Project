import { LightningElement } from 'lwc';
import { FlowNavigationFinishEvent } from "lightning/flowSupport";
import { FlowNavigationBackEvent } from "lightning/flowSupport";
import nextlabel from '@salesforce/label/c.Next';
import finishlabel from '@salesforce/label/c.Finish';
import backlabel from '@salesforce/label/c.Back';

export default class FlowNextAndRefresh extends LightningElement {

    labels = {
        nextlabel,
        finishlabel,
        backlabel
    }

    handleFinish(){
        const navigateFinishEvent = new FlowNavigationFinishEvent();
        this.dispatchEvent(navigateFinishEvent);
        window.location.reload();
    }

    handleBack(){
        const navigateBackEvent = new FlowNavigationBackEvent();
        this.dispatchEvent(navigateBackEvent);
    }



}