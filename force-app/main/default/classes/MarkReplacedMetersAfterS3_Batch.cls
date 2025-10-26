/*
Task: R-02977
Last Modified By: Chana Erlich
Last Modified Date: 28/09/2025
Created By: ?
*/
public with sharing class MarkReplacedMetersAfterS3_Batch implements Database.Batchable<sObject>, Database.Stateful, Schedulable{
   
     String status = 'Active';
     String supplierLicense = 'IECIL';

     public Database.QueryLocator start(Database.BatchableContext bc){
       
        
        String queryStr = 'SELECT Id, Name, LastModifiedDate,Last_S3_Run__c, Status__c, Meters_Removed_Indication__c, Last_Meter_Updated__c '+
                          'FROM Contract__c '+
                          'WHERE (Hanam_ID__c =: supplierLicense OR Supplier_License__c = null) '+
                          'AND Status__c =: status '+
                          'AND Sync_Error_Formula__c = true';
        
        return Database.getQueryLocator(queryStr);
    }
    
    public void execute(Database.BatchableContext bc, List<Contract__c> contractsList){
        System.debug('###contractsList==> ' + contractsList);
        List<Contract__c> contractToUpdateList = new List<Contract__c>();
        List<Meter__c> meterToUpdateList = new List<Meter__c>();
        Map<Id, Contract__c> contractIdToContractMap = new Map<Id, Contract__c>();

        for (Contract__c contr : contractsList) {
            if (contr.Meters_Removed_Indication__c.date() < contr.LastModifiedDate.Date() && contr.Last_Meter_Updated__c.date() == contr.LastModifiedDate.Date()) {
                System.debug('###contrIf==> ' + contr.Name);
                contractIdToContractMap.put(contr.Id, contr);
            }else if (contr.Last_Meter_Updated__c.date() < contr.LastModifiedDate.Date()) {
                System.debug('###contrElseIf==> ' + contr.Name);
                contr.Sync_Error__c = System.Label.Meter_Sync_Error;
                contractToUpdateList.add(contr);
            }
        }
        for (Meter__c meter : [SELECT Id, Name, Customer_Contract__c, Previous_date_s3__c, Status__c 
                               FROM Meter__c 
                               WHERE Customer_Contract__c IN: contractIdToContractMap.keySet()
                               AND Status__c != 'Removed/Replaced' 
                               AND (Supplier_in_Settlement__r.Hanam_ID__c =: supplierLicense OR Supplier_in_Settlement__c = null)]) {
        System.debug('###meter==> ' + meter.Name); 
           System.debug('###meter.Customer_Contract__c==> ' + meter.Customer_Contract__c);                    
           if(contractIdToContractMap.get(meter.Customer_Contract__c).Last_S3_Run__c.addHours(-3) > meter.Previous_date_s3__c){
                System.debug('###meterIf==> ' + meter.Name);
                meter.Status__c = 'Removed/Replaced';
                meterToUpdateList.add(meter);
           }
        }
        System.debug('###meterToUpdateList==> ' + meterToUpdateList);
        if (!meterToUpdateList.isEmpty()) {
            Utils_Global_Functions.dmlOnObjectListWithLog(meterToUpdateList, 'Meter__c', 'update', 'MarkReplacedMetersAfterS3_Batch', 'Batch');
        }
        if (!contractToUpdateList.isEmpty()) {
            Utils_Global_Functions.dmlOnObjectListWithLog(contractToUpdateList, 'Contract__c', 'update', 'MarkReplacedMetersAfterS3_Batch', 'Batch');
        }
    }

    public void execute(SchedulableContext SC){
        Database.executeBatch(new MarkReplacedMetersAfterS3_Batch());
    }

    public void finish(Database.BatchableContext bc){
    
    }
}