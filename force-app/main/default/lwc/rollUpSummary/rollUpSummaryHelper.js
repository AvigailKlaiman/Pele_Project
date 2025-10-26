const actions = [
    { label: 'Activate', name: 'Active' },
    { label: 'De-Activate', name: 'deActive' },
    { label: 'Delete', name: 'delete' },
]; 

export const columns = [
    { label: 'Name', fieldName: 'Name' },
    { label: 'Active', fieldName: 'Active__c', type: 'boolean' },
    { label: 'Operation Type', fieldName: 'OperationType__c', type: 'text' },
    { label: 'Source Object', fieldName: 'SourceObject__c', type: 'text' },
    { label: 'Source Field', fieldName: 'SourceField__c', type: 'text' },
    { label: 'Target Object Relation', fieldName: 'TargetObjectRelationField__c', type: 'text' },
    { label: 'Target Object', fieldName: 'TargetObject__c', type: 'text' },
    { label: 'Target Field', fieldName: 'TargetField__c', type: 'text' },
    { label: 'Filter Criteria', fieldName: 'FilterCriteria__c', type: 'text' },
    {
        type: 'action',
        typeAttributes: { rowActions: actions},
    },
];