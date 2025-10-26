public with sharing class ScriptBatch implements Database.Batchable<sObject>{
    public String objectName;
    public ScriptBatch(String objectName){
        this.objectName = objectName;
    }
    
    public Database.QueryLocator start(Database.BatchableContext BC){

        String query = 'SELECT Id, Supplier__c,OwnerId FROM '+this.objectName;

        return Database.getQueryLocator(query);

    }

    public void execute(Database.BatchableContext BC, List<SObject> scope){

        //Map<Id,String> accountQueueMap = new Map<Id,String>();
        Map<String,String> supplierQueueIDMap = Utils_Global_Functions.assginOwnerQueueUtils(scope);
        Set<Id> supplierIdsSet = new Set<Id>();
        List<SObject> sObjectToUpdate = new List<SObject>();

        for(SObject obj : scope){
            supplierIdsSet.add((String)obj.get('Supplier__c'));
        }

        for(SObject obj : scope){
           if((String)obj.get('Supplier__c')==null || (String)obj.get('Supplier__c')== '001JX00000izACtYAM' ){
                obj.put('OwnerId',Label.PELE_Automation_ID);
            }
            else{
                obj.put('OwnerId',supplierQueueIDMap.get((String)obj.get('Supplier__c')));
            }
            sObjectToUpdate.add(obj);
        }

        Database.update(sObjectToUpdate);
    }

    public void finish(Database.BatchableContext bc){
        
    }
}