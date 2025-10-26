import { LightningElement, api, track, wire } from 'lwc';
import gerRecords from '@salesforce/apex/CustomDataTable_LWCController.getRecords';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';

export default class CustomDataTable extends LightningElement {

    @api cmpTitle;
    @api cmpIcon;
    @api soqlQuery;
    @api fieldsToDisplay;
    @api isReturnSelected;
    @api isSortable;
    @api isFilterAvailable;
    @api selectedIds;
    @api selectedIdsNum;

    @track tableData = [];
    @track columns = [];
    @track filteredTableData = [];
    @track fieldsToDisplayMap = [];
    sObjectType
    isShowFilter = false;
    isHideCheckBox = false;
    filterValue
    sortedBy;
    defaultSortDirection = 'asc';
    sortDirection = 'asc';
    colNames = [];
    dateFieldsArr = [];
    checkboxFieldsArr = [];

    @wire(getObjectInfo, { objectApiName: '$sObjectType' }) 
    objectInfo({ data, error }) {
        if (data) {
            this.fetchTableData(data);  
        } else {
            console.error(error);
        }
    }

    connectedCallback(){
        let fromIndex = this.soqlQuery.toLowerCase().search('from');
        let toIndex = this.soqlQuery.toLowerCase().search('where');
        this.sObjectType = this.soqlQuery.slice(fromIndex + 4, toIndex > 0 ? toIndex : this.soqlQuery.length).trim();
        this.isHideCheckBox = !this.isReturnSelected;
    }

    fetchTableData(objectInfo){
        let nestedObj = [];
        this.fieldsToDisplay = this.fieldsToDisplay.split(',');
        this.fieldsToDisplay.forEach(key => {
            key = key.trim();
            let keyForLabel;
            let keyForKey;
            if(key.includes('.')){
                keyForLabel = key.split('.')[0];
                keyForKey = `${key.split('.')[1]}.${key.split('.')[2]}`;
                nestedObj = [...nestedObj, key.split('.')[1]];
            } else{
                keyForLabel = key;
                keyForKey = key;
            }

            this.fieldsToDisplayMap = [...this.fieldsToDisplayMap, {'key': keyForKey, 
                                                                    'label': objectInfo.fields[keyForLabel].label, 
                                                                    'type': objectInfo.fields[keyForLabel].dataType}];
            if (objectInfo.fields[keyForLabel].dataType == 'DateTime') {
                this.dateFieldsArr = [...this.dateFieldsArr, keyForLabel];
            } else if(objectInfo.fields[keyForLabel].dataType == 'Boolean'){
                this.checkboxFieldsArr = [...this.checkboxFieldsArr, keyForLabel];
            }
        })
        if(this.soqlQuery != '' && this.soqlQuery != undefined){
            gerRecords({ searchquery: this.soqlQuery})
            .then(data => {   
                let _data = JSON.parse(JSON.stringify(data)); 
                let cols = [];   
                if(_data.length > 0){
                    nestedObj.forEach(field=>{
                        _data.forEach(col=>{
                            if(col[field]){
                                col[`${field}.Name`] = col[field].Name;
                            }
                        })
                    })

                    this.dateFieldsArr.forEach(datefield=>{
                        _data.forEach(col=>{
                            if(col[datefield]){
                                col[datefield] = col[datefield].replace('.000Z', '').replace('T', ' ');
                            }
                        })
                    })

                    let isFirst = true;
                    this.fieldsToDisplayMap.forEach(item => {
                        this.colNames = [...this.colNames, item.key];
                        let colData = {label: item.label,
                                       fieldName: item.key,
                                       type: 'text',
                                       sortable: this.isSortable,
                                    };
                        if(isFirst){
                            colData.fieldName = 'nameURL';
                            colData.type = 'url';
                            colData.typeAttributes = {label: { fieldName: item.key }, target: '_self'};
                        }
                        if(this.isFilterAvailable){
                            colData.actions = [
                                { label: 'Filter', checked: false, name: 'filter' }, 
                                { label: 'Show All', checked: false, name: 'showAll' }
                            ]
                        }
                        if(this.checkboxFieldsArr.includes(item.key)){
                            colData.type = 'boolean';
                        }
                        cols.push(colData);
                        isFirst = false;
                    }) 
                }
                this.columns = cols;
                this.tableData = _data;
                this.tableData.forEach(row=>{
                    row.nameURL = `/${row.Id}`;
                })
                this.filteredTableData = this.tableData;
            }).catch(err=>{
                console.error(err);
            })  
        }
    }

    handleFilterCol(event){        
        const actionName = event.detail.action.name;
        if(actionName == 'filter'){            
            this.isShowFilter = true;
        } else if (actionName == 'showAll'){
            this.filteredTableData = this.tableData;
        }
    }

    handleCancelFilter(){
        this.isShowFilter = false;
    }

    handleConfirmFilter(){
        this.filteredTableData = this.tableData;
        this.filteredTableData = this.filteredTableData.filter(row => this.checkRow(row));
        this.isShowFilter = false;
    }

    handleFilterValueChange(event){
        this.filterValue = event.target.value;
    }

    checkRow(row){
        let isMatch = false;
        this.colNames.forEach(col => {
            if(row[col] != undefined && row[col].toString().includes(this.filterValue)){
                isMatch = true;
            }
        })
        return isMatch;
    }

    getSelectedRows(event) {        
        const selectedRows = event.detail.selectedRows;
        this.selectedIds = '';
        // Display that fieldName of the selected rows
        for (let i = 0; i < selectedRows.length; i++) {
            this.selectedIds = this.selectedIds+','+selectedRows[i].Id;
        }
        this.selectedIdsNum = selectedRows.length;
    }

    handleSort(event){
        const { fieldName: sortedBy, sortDirection } = event.detail;
        const cloneData = [...this.filteredTableData];

        cloneData.sort( this.sortBy( sortedBy, sortDirection === 'asc' ? 1 : -1 ) );
        this.filteredTableData = cloneData;
        this.sortDirection = sortDirection;
        this.sortedBy = sortedBy;
    }

    sortBy( field, reverse, primer ) {
        const key = primer
            ? function( x ) {
                  return primer(x[field]);
            }
            : function( x ) {
                  return x[field];
            };

        return function( a, b ) {
            a = key(a);
            b = key(b);
            return reverse * ( ( a > b ) - ( b > a ) );
        };
    }

}