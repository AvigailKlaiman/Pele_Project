import { LightningElement } from 'lwc';
import { loadStyle } from 'lightning/platformResourceLoader';
import ux_src  from '@salesforce/resourceUrl/cssGlobal';

export default class CssGlobal extends LightningElement {

    init = false;

    renderedCallback() {
        if(!this.init) {
            this.init = true;
            Promise.all([
                loadStyle(this, ux_src + "/cssGlobal.css"),
            ]).then(()=> console.log("header container: style loaded") ); 
        }
    }

}