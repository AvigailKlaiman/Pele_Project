public with sharing class CheckMobilityRequestAfterSign_Batch implements Database.Batchable<sObject>, Database.Stateful, Schedulable {

    public Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
    public String status = 'In Process';
    public String statusReason = 'In POA process';
    public List<String> relevantPOAStatusList = new List<String>();
    
    public CheckMobilityRequestAfterSign_Batch() {
        this.relevantPOAStatusList = System.Label.Relevant_POA_Status_Set.split(',');
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc){
    System.debug('##relevantPOAStatusList==> ' + relevantPOAStatusList);

        String queryStr = 'SELECT Id, CaseNumber, Comments__c, Status, StatusReason__c, Customer_Contract__c, Supplier_in_Settlement__c, PowerOfAttorneyStatus__c, Mobility_Sign_Check__c, POA_Sign_Date__c, Customer_Contract__r.POASignatureDateTime__c '+
                          'FROM Case '+
                          'WHERE RecordTypeId =: mobilityRecordTypeId '+
                          'AND PowerOfAttorneyStatus__c IN: relevantPOAStatusList '+
                          'AND Status =: status '+
                          'AND StatusReason__c =: statusReason '+
                          'AND Mobility_Sign_Check__c = null';

        return Database.getQueryLocator(queryStr);
    }

    public void execute(Database.BatchableContext bc, List<Case> caseList){
        Set<Id> notSignedCaseIdsSet = new Set<Id>();
        List<Case> loseCasesToUpdateList = new List<Case>();
        List<Case> closeCasesToUpdateList = new List<Case>();
        List<Case> inReviewCasesToUpdateList = new List<Case>();
        List<Request_Per_Meter__c> rPMToUpdateList = new List<Request_Per_Meter__c>();
        Map<Id, Case> customerContractToWonCasesMap = new Map<Id, Case>();
        Map<Id, List<Case>> customerContractToCasesListMap = new Map<Id, List<Case>>();
        
        for (Case cs : caseList) {
            if (!customerContractToCasesListMap.containsKey(cs.Customer_Contract__c)) {
                customerContractToCasesListMap.put(cs.Customer_Contract__c, new List<Case>());
            }
            customerContractToCasesListMap.get(cs.Customer_Contract__c).add(cs);
            notSignedCaseIdsSet.add(cs.Id);
        }

        System.debug('###customerContractToCasesListMap_START==> ' + customerContractToCasesListMap);
        for (Case cs : [SELECT Id, CaseNumber, Comments__c, Status, StatusReason__c, Customer_Contract__c, Supplier_in_Settlement__c, PowerOfAttorneyStatus__c,
                               Mobility_Sign_Check__c, POA_Sign_Date__c, Customer_Contract__r.POASignatureDateTime__c
                        FROM Case
                        WHERE RecordTypeId =: mobilityRecordTypeId
                        AND PowerOfAttorneyStatus__c IN: relevantPOAStatusList
                        AND Status =: status
                        AND StatusReason__c =: statusReason
                        AND Customer_Contract__c IN: customerContractToCasesListMap.keySet()
                        AND Id NOT IN: notSignedCaseIdsSet]) {
            customerContractToCasesListMap.get(cs.Customer_Contract__c)?.add(cs);
        }

        for (String key : customerContractToCasesListMap.keySet()) {
            Case winnerCase = new Case();
            if (customerContractToCasesListMap.get(key).size() == 1) {
                for (Case cs : customerContractToCasesListMap.get(key)) {
                    if(cs.POA_Sign_Date__c < cs.Customer_Contract__r.POASignatureDateTime__c){
                        cs.Status = 'close';
                        cs.StatusReason__c = 'Later POA Was Signed to Another Supplier';
                        cs.Mobility_Sign_Check__c = 'Lose';
                        closeCasesToUpdateList.add(cs);
                    }
                    else if(cs.POA_Sign_Date__c == cs.Customer_Contract__r.POASignatureDateTime__c){
                        cs.Status = 'In review';
                        cs.StatusReason__c = 'Signed with two suppliers at the same date';
                        cs.Mobility_Sign_Check__c = 'Lose';
                        inReviewCasesToUpdateList.add(cs); 
                    }
                    else{
                        cs.Mobility_Sign_Check__c = 'Win';
                        customerContractToWonCasesMap.put(cs.Id, cs);
                    }
                    System.debug('###winnerCase1==> ' + cs);
                }
            }else {
                for (Case cs : customerContractToCasesListMap.get(key)) {
                    if (winnerCase.POA_Sign_Date__c == null || (winnerCase.POA_Sign_Date__c < cs.POA_Sign_Date__c) ||
                    (winnerCase.POA_Sign_Date__c == cs.POA_Sign_Date__c && Integer.valueOf(winnerCase.CaseNumber) < Integer.valueOf(cs.CaseNumber))) {
                        winnerCase = cs;
                    }
                }
            }
            System.debug('###winnerCase==> ' + winnerCase);
            if(winnerCase.Id != null){
                if(winnerCase.POA_Sign_Date__c < winnerCase.Customer_Contract__r.POASignatureDateTime__c){
                winnerCase.Status = 'close';
                winnerCase.StatusReason__c = 'Later POA Was Signed to Another Supplier';
                winnerCase.Mobility_Sign_Check__c = 'Lose';
                closeCasesToUpdateList.add(winnerCase);
                }
                else if(winnerCase.POA_Sign_Date__c == winnerCase.Customer_Contract__r.POASignatureDateTime__c){
                        winnerCase.Status = 'In review';
                        winnerCase.StatusReason__c = 'Signed with two suppliers at the same date';
                        winnerCase.Mobility_Sign_Check__c = 'Lose';
                        inReviewCasesToUpdateList.add(winnerCase); 
                }
                else{
                    customerContractToWonCasesMap.put(winnerCase.Id, winnerCase);
                    System.debug('###customerContractToWonCasesMap==> ' + customerContractToWonCasesMap);
                }
            }
            System.debug('###winnerCase2==> ' + winnerCase);
        }

        for (Case wonCase : customerContractToWonCasesMap.values()) {
            wonCase.Mobility_Sign_Check__c = 'Win';
        }
        System.debug('###customerContractToWonCasesMap==> ' + customerContractToWonCasesMap);
        
        for (Request_Per_Meter__c rpm : [SELECT Id, Status_Reason__c, Request__c, Status__c 
                                         FROM Request_Per_Meter__c 
                                         WHERE Request__c IN: inReviewCasesToUpdateList]){
            rpm.Status__c = 'in review';
            rpm.Status_Reason__c = 'Contract Request Failed';
            rPMToUpdateList.add(rpm);
            }

        for (String key : customerContractToCasesListMap.keySet()) {
            for (Case cs : customerContractToCasesListMap.get(key)) {
                if (!customerContractToWonCasesMap.containsKey(cs.Id)) {
                    System.debug('###csLose==> ' + cs);
                    cs.Mobility_Sign_Check__c = 'Lose';
                    loseCasesToUpdateList.add(cs);
                }
            }
        }
        System.debug('###customerContractToCasesListMap_START&EXECUTE==> ' + customerContractToCasesListMap);
        System.debug('###customerContractToWonCasesMap==> ' + customerContractToWonCasesMap);
        System.debug('###loseCasesToUpdateList==> ' + loseCasesToUpdateList);
        System.debug('###closeCasesToUpdateList==> ' + closeCasesToUpdateList);
        System.debug('###inReviewCasesToUpdateList==> ' + inReviewCasesToUpdateList);
        System.debug(' ###rPMToUpdateList==> ' + rPMToUpdateList);

        if (!loseCasesToUpdateList.isEmpty()) {
            Utils_Global_Functions.dmlOnObjectListWithLog(loseCasesToUpdateList, 'Case', 'update', 'CheckMobilityRequestAfterSign_Batch', 'Batch');
        }
        if (!closeCasesToUpdateList.isEmpty()) {
            Utils_Global_Functions.dmlOnObjectListWithLog(closeCasesToUpdateList, 'Case', 'update', 'CheckMobilityRequestAfterSign_Batch', 'Batch');
        }
        if (!inReviewCasesToUpdateList.isEmpty()) {
            Utils_Global_Functions.dmlOnObjectListWithLog(inReviewCasesToUpdateList, 'Case', 'update', 'CheckMobilityRequestAfterSign_Batch', 'Batch');
        }
        if (!customerContractToWonCasesMap.isEmpty()) {
            Utils_Global_Functions.dmlOnObjectListWithLog(customerContractToWonCasesMap.values(), 'Case', 'update', 'CheckMobilityRequestAfterSign_Batch', 'Batch');
        }
        if (!rPMToUpdateList.isEmpty()) {
            Utils_Global_Functions.dmlOnObjectListWithLog(rPMToUpdateList, 'Request_Per_Meter__c', 'update', 'CheckMobilityRequestAfterSign_Batch', 'Batch');
        }
    }
    
    public void execute(SchedulableContext SC){
        Database.executeBatch(new CheckMobilityRequestAfterSign_Batch());
    }

    public void finish(Database.BatchableContext bc){
    }
}