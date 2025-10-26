public with sharing class RollUpSummaryControler {
    

    @AuraEnabled(cacheable=true)
    public static List<string> getAllObjects(){
        List<String> sobjectName = new List<String>();
        for(SObjectType objectType : Schema.getGlobalDescribe().values()) {
            DescribeSObjectResult sObjectDescribe = objectType.getDescribe();
            if(sObjectDescribe.isAccessible() && sObjectDescribe.isQueryable() && sObjectDescribe.isCreateable()) {
                sobjectName.add(sObjectDescribe.getName());
            }
        }        
        return sobjectName;
    }

    @AuraEnabled(cacheable=true)
    public static List<Roll_Up_Summary_Settings__c> getDatatableRow() {
        return [SELECT Name, Active__c, OperationType__c, SourceObject__c, SourceField__c, TargetObject__c,TargetField__c,TargetObjectRelationField__c,FilterCriteria__c  FROM Roll_Up_Summary_Settings__c LIMIT 10];
    }

    @AuraEnabled(cacheable=true)
    public static List<String> getfieldsName(String objectName,String operationType ,Boolean isSource){
        if(objectName.contains('-')){
            objectName = objectName.substringBefore('-');
        }
        
        List<String> fieldsName = new List<String>();
        Schema.SObjectType targetType = Schema.getGlobalDescribe().get(objectName);
        Map<String, Schema.SObjectField> fieldMap = targetType.getDescribe().fields.getMap();
        System.debug('****fieldMap : '+fieldMap);
            for (Schema.SObjectField field : fieldMap.values()) {
                String fieldType = String.valueOf(field.getDescribe().getType());
                if(isSource){
                    if(operationType == 'COUNT'){
                        fieldsName.add('Id');
                        break;
                    }else {
                        if(fieldType == 'DOUBLE'){
                            fieldsName.add((String)field.getDescribe().getName());
                        }
                    }
                }else{
                    if(fieldType == 'DOUBLE' || fieldType == 'STRING'){
                        fieldsName.add((String)field.getDescribe().getName());
                    }
                }
                
             }
             System.debug('***fieldsName : '+fieldsName);
        return fieldsName;
    }

    @AuraEnabled
    public static List<String> getChildReferenceObject(string parentObjectName){
        List<String> objects = new List<String>();
            Set<String> childObject = new Set<String>();
        try {
            Map<String, Schema.SObjectType> schemaMap = Schema.getGlobalDescribe();
            Schema.SObjectType objToken=schemaMap.get(parentObjectName);
            Schema.DescribeSObjectResult objDescribe=objToken.getdescribe();
            List<Schema.ChildRelationship> childRelationshipList = objDescribe.getChildRelationships();
            system.debug('******childRelationshipList: '+childRelationshipList);
            for(Schema.ChildRelationship ss:childRelationshipList){
                childObject.add(string.valueof(ss.getChildSObject())+'-'+string.valueof(ss.getField()));
            }
            objects.addAll(childObject);
            system.debug('******childObject:'+childObject);
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return objects;
    }

    @AuraEnabled(cacheable=true)
    public static List<String> getrelationFieldsName(String objectName){
        List<String> relationFieldsName = new List<String>();
        Schema.SObjectType targetType = Schema.getGlobalDescribe().get(objectName);
        Map<String, Schema.SObjectField> fieldMap = targetType.getDescribe().fields.getMap();
            for (Schema.SObjectField field : fieldMap.values()) {
                Schema.DisplayType fieldTYP = field.getDescribe().getType();
                if(String.valueOf(fieldTYP) == 'REFERENCE')
                    relationFieldsName.add(String.valueOf(field.getDescribe().getName()));
             }
        return relationFieldsName;
    }

    @AuraEnabled(cacheable=false)
    public static Boolean saveToDB(String sourceObj,String targetObj,String sourceField,String targetField, String operationTyp, String filter){
        System.debug('****filter : '+filter);
        try {
            String[] splitStr = sourceObj.split('-');
            System.debug('*****splitStr : '+splitStr);
            Roll_Up_Summary_Settings__c rollup = new Roll_Up_Summary_Settings__c();
            rollup.Active__c = true;
            rollup.OperationType__c = operationTyp;
            rollup.Name = splitStr[1]+'___'+targetField;
            rollup.SourceField__c = sourceField;
            rollup.SourceObject__c = splitStr[0];
            rollup.TargetField__c = targetField;
            rollup.TargetObjectRelationField__c = splitStr[1];
            rollup.TargetObject__c = targetObj;
            if(filter != null){
                rollup.FilterCriteria__c = filter;
            }
            insert rollup;
            return true;

        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled(cacheable=false)
    public static Boolean deleteRecord(String recordId){
        try {

            Roll_Up_Summary_Settings__c deleteRecord = [SELECT Id, Name FROM Roll_Up_Summary_Settings__c WHERE Id =: recordId];
            if(deleteRecord != null){
                delete deleteRecord;
                
            }
            return true;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static string isActivateRecord(Boolean isActive, String recordId){
        String response ;
        List<Roll_Up_Summary_Settings__c> toUpdate = new List<Roll_Up_Summary_Settings__c>();
        try {
        List<Roll_Up_Summary_Settings__c> updateRecord = [SELECT Id,Name, Active__c FROM Roll_Up_Summary_Settings__c WHERE Id =: recordId];
            System.debug('****updateRecord => '+updateRecord);
            if(updateRecord.size() > 0){
                for(Roll_Up_Summary_Settings__c rec: updateRecord){
                    if(rec.Active__c != isActive){
                        rec.Active__c = isActive;
                        toUpdate.add(rec); 
                        response = 'SUCCESS';
                    }
                }
               update toUpdate;
            }
            
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return response;
    }
}