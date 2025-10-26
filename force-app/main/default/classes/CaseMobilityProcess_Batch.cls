/*
Task: R-02829
Last Modified By: Avigail Klaiman
Last Modified Date: 27/07/2025
Created By: Gal Zuck
*/
public with sharing class CaseMobilityProcess_Batch implements Database.Batchable<sObject>, Database.Stateful, Schedulable {

    public Datetime lastMobilityProcessRun;
    public Datetime lastApproveMobilityForBasicMetersRun;

    public CaseMobilityProcess_Batch(){
    }

    public CaseMobilityProcess_Batch(Datetime lastApproveMobilityForBasicMetersRun){
        this.lastApproveMobilityForBasicMetersRun = lastApproveMobilityForBasicMetersRun;
    }

    public Database.QueryLocator start(Database.BatchableContext bc){
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
        Date today = Date.today();
        String status = 'Approved';
        // String statusForBasicMeters = 'In Process';

        String queryStr = 'SELECT Id, Status, StatusReason__c, Supplier_in_Settlement__c, Customer_Contract__c, Date_Mobility_Updated_in_Pele__c, Requested_Mobility_Date__c,' +
                          'Customer_Contract__r.Future_Mobility_Date__c, SupplierDeclaration__c, POASignatureDateTime__c, X103_Request__c, Power_of_Attorney__r.Signature_Date__c,'+
                          'Customer_Contract__r.Supplier_License__c, Customer_Contract__r.Status__c, Mobility_Due_Customer_Exchange__c, PreviousContract__c,PreviousContract__r.Supplier_License__c ' +
                          'FROM Case '+
                          'WHERE RecordTypeId =: mobilityRecordTypeId';

        if (lastApproveMobilityForBasicMetersRun != null) { // for Cases from ApproveMobillityProcess with basic meters
            queryStr += ' AND Status =: status'+
                        ' AND Requested_Mobility_Date__c <=: today'+
                        ' AND LastModifiedDate >=: lastApproveMobilityForBasicMetersRun';
        }else{
            queryStr += ' AND Status =: status'+
                        ' AND Today_is_Mobility_Date__c = true';
        }

        return Database.getQueryLocator(queryStr);
    }

    public void execute(Database.BatchableContext bc, List<Case> caseList){
        List<Special_arrangement__c> specArrangementToUpdateList = new List<Special_arrangement__c>();
        List<Case> casesToUpdateList = new List<Case>();
        List<Request_Per_Meter__c> rPMToUpdateList = new List<Request_Per_Meter__c>();
        List<Power_of_Attorney__c> poaList = new List<Power_of_Attorney__c>();
        Set<Id> caseIdSet = new Set<Id>();
        Set<Id> contractFromCaseIdSet = new Set<Id>();
        Map<Id, Contract__c> contractIdToContractMap = new Map<Id, Contract__c>();
        Map<Id, Contract__c> contractIdToContractToUpdateMap = new Map<Id, Contract__c>();
        Map<Id, List<Request_Per_Meter__c>> caseIdToRPMListMap = new Map<Id, List<Request_Per_Meter__c>>();
        Map<Id, List<Special_arrangement__c>> contractIdToSpecArrangementListMap = new Map<Id, List<Special_arrangement__c>>();
        Set<Id> previousContractIdsSet = new Set<Id>();
        Map<Id, Contract__c> previousContractsToUpdate = new Map<Id, Contract__c>();

        System.debug('###caseList==> ' + caseList);

        for (Case cs : caseList){
            caseIdSet.add(cs.Id);
            contractFromCaseIdSet.add(cs.Customer_Contract__r.Id);
            if(cs.Mobility_Due_Customer_Exchange__c == true) {
                previousContractIdsSet.add(cs.PreviousContract__c);
            }
        }
        //Check if contract already has this supplier


        System.debug('###caseIdSet==> ' + caseIdSet);
        System.debug('###contractFromCaseIdSet==> ' + contractFromCaseIdSet);
        
        if(!contractFromCaseIdSet.isEmpty()) {
            for (Contract__c contr : [SELECT Id, Future_Mobility_Date__c, ID_BN_of_Future_Supplier__c, Last_Mobility_Date__c, Supplier_License__c, POASignatureDateTime__c, Mobility_Application_Date_To_IEC__c
                                    FROM Contract__c
                                    WHERE Id IN: contractFromCaseIdSet]){
                contractIdToContractMap.put(contr.Id, contr);
                }
            
            for (Request_Per_Meter__c rpm : [SELECT Id, Status_Reason__c, Request__c, Status__c 
            FROM Request_Per_Meter__c 
            WHERE Request__c IN: caseIdSet]){
            if (!caseIdToRPMListMap.containsKey(rpm.Request__c)){
            caseIdToRPMListMap.put(rpm.Request__c, new List<Request_Per_Meter__c>());
            }
            caseIdToRPMListMap.get(rpm.Request__c).add(rpm);
            }
        }
        
        if(!previousContractIdsSet.isEmpty()) {
            for (Contract__c prevContract : [SELECT Id, CustomerExchCompleted__c 
                                           FROM Contract__c 
                                           WHERE Id IN :previousContractIdsSet]) {
                previousContractsToUpdate.put(prevContract.Id, prevContract);
            }
        }


        for (Special_arrangement__c specArr : [SELECT Id, Customer_Contract__c, Type__c, Created_For_Future_Mobile_Date__c, End_date__c
                                               FROM Special_arrangement__c
                                               WHERE Customer_Contract__c IN: contractFromCaseIdSet
                                               AND Type__c = 'Nearness Deal']){
            if (!contractIdToSpecArrangementListMap.containsKey(specArr.Customer_Contract__c)){
                contractIdToSpecArrangementListMap.put(specArr.Customer_Contract__c, new List<Special_arrangement__c>());
            }
            contractIdToSpecArrangementListMap.get(specArr.Customer_Contract__c).add(specArr);
        }

        System.debug('###contractIdToContractMap==> ' + contractIdToContractMap);
        System.debug('###caseIdToRPMListMap==> ' + caseIdToRPMListMap);
        System.debug('###contractIdToSpecArrangementListMap==> ' + contractIdToSpecArrangementListMap);

        for (Case cs : caseList){
            if(cs.Mobility_Due_Customer_Exchange__c == true && cs.Supplier_in_Settlement__c != cs.PreviousContract__r.Supplier_License__c){
                cs.Status = 'Close';
                cs.StatusReason__c = 'Invalid Supplier';
                System.debug('###Invalidsupplier: ' + cs.Id );
            }else if (cs.Supplier_in_Settlement__c == cs.Customer_Contract__r.Supplier_License__c) {
                cs.Status = 'Close';
                cs.StatusReason__c = 'Contract exists for this supplier';
                System.debug('###contractsupplier: ' + cs.Id );
           }else if (cs.Customer_Contract__r.Status__c == 'Inactive'){
                cs.Status = 'Close';
                cs.StatusReason__c = 'Contract Is Inactive';
                System.debug('###contractinvalid: ' + cs.Id );
            }
            else{
                if (contractIdToSpecArrangementListMap.containsKey(cs.Customer_Contract__c)){
                    for (Special_arrangement__c specArr : contractIdToSpecArrangementListMap?.get(cs.Customer_Contract__c)){
                        if((specArr.Created_For_Future_Mobile_Date__c == null || specArr.Created_For_Future_Mobile_Date__c < cs.Requested_Mobility_Date__c) &&
                        (specArr.End_date__c == null || specArr.End_date__c > (cs.Requested_Mobility_Date__c).addDays(-1))){
                            specArr.End_date__c = (cs.Requested_Mobility_Date__c).addDays(-1);
                            specArrangementToUpdateList.add(specArr);             
                        }
                    }
                }
                if (contractIdToContractMap.containsKey(cs.Customer_Contract__c)){
                    Contract__c contr = contractIdToContractMap?.get(cs.Customer_Contract__c);
                        contr.Future_Mobility_Date__c = null;
                        contr.ID_BN_of_Future_Supplier__c = null;
                        contr.Last_Mobility_Date__c = cs.Requested_Mobility_Date__c;
                        contr.Supplier_License__c = cs.Supplier_in_Settlement__c;
                        if (cs.POASignatureDateTime__c != null){
                            contr.POASignatureDateTime__c = cs.POASignatureDateTime__c;
                            contr.Mobility_Application_Date_To_IEC__c = null;
                        }else if(cs.Power_of_Attorney__r.Signature_Date__c != null){
                            contr.POASignatureDateTime__c = cs.Power_of_Attorney__r.Signature_Date__c;
                        }
                        contractIdToContractToUpdateMap.put(contr.Id, contr);
                }
                //Update Old Contract For Customer Exchange
                if(cs.Mobility_Due_Customer_Exchange__c == true && cs.PreviousContract__c != null && cs.Supplier_in_Settlement__c == cs.PreviousContract__r.Supplier_License__c){
                    Contract__c prevContract = previousContractsToUpdate.get(cs.PreviousContract__c);
                    if(prevContract != null) {
                        prevContract.CustomerExchCompleted__c = true;
                        previousContractsToUpdate.put(prevContract.Id, prevContract);           
                    }
                }
                cs.Date_Mobility_Updated_in_Pele__c = System.Date.today();
                cs.Status = 'Mobility Completed';
                cs.StatusReason__c = 'Mobility Process Completed';
            }
            if (caseIdToRPMListMap.containsKey(cs.Id)){
                for (Request_Per_Meter__c rpm : caseIdToRPMListMap?.get(cs.Id)){
                    if(cs.status =='Close'){
                        rpm.Status_Reason__c = 'Contract Request Failed';
                        rpm.Status__c = 'Rejected';
                    }else{
                        rpm.Status_Reason__c = null;
                        rpm.Status__c = 'Moved Successfully';
                    }
                    rPMToUpdateList.add(rpm);
                }
            }
            casesToUpdateList.add(cs);
        }   

        System.debug('###specArrangementToUpdateList==> ' + specArrangementToUpdateList);
        System.debug('###contractIdToContractToUpdateMap==> ' + contractIdToContractToUpdateMap);
        System.debug('###rPMToUpdateList==> ' + rPMToUpdateList);
        System.debug('###casesToUpdateList==> ' + casesToUpdateList);
        if (!specArrangementToUpdateList.isEmpty()){
            Utils_Global_Functions.dmlOnObjectListWithLog(specArrangementToUpdateList, 'Special_arrangement__c', 'update', 'CaseMobilityProcess_Batch', 'Batch');
        }
        if (!contractIdToContractToUpdateMap.isEmpty()){
            Utils_Global_Functions.dmlOnObjectListWithLog(contractIdToContractToUpdateMap.values(), 'Contract__c', 'update', 'CaseMobilityProcess_Batch', 'Batch');
        }
        // Update Old Contract For Customer Exchange - DML
        if (!previousContractsToUpdate.isEmpty()){
            Utils_Global_Functions.dmlOnObjectListWithLog(previousContractsToUpdate.values(), 'Contract__c', 'update', 'CaseMobilityProcess_Batch', 'Batch');
        }
        if (!rPMToUpdateList.isEmpty()){
            Utils_Global_Functions.dmlOnObjectListWithLog(rPMToUpdateList, 'Request_Per_Meter__c', 'update', 'CaseMobilityProcess_Batch', 'Batch');
        }
        if (!casesToUpdateList.isEmpty()){
            if (lastMobilityProcessRun == null) {
                lastMobilityProcessRun = System.now();
            }
            TriggerHandler.bypass('CaseTriggerHandler');
            Utils_Global_Functions.dmlOnObjectListWithLog(casesToUpdateList, 'Case', 'update', 'CaseMobilityProcess_Batch', 'Batch');
            TriggerHandler.clearBypass('CaseTriggerHandler');
        }
    }

    public void execute(SchedulableContext SC){
        Database.executeBatch(new CaseMobilityProcess_Batch());
    }

    public void finish(Database.BatchableContext bc){
        if (lastMobilityProcessRun != null) {
            Database.executeBatch(new ShovalUpdateDataBatch(lastMobilityProcessRun), 100);
        }
    }

}