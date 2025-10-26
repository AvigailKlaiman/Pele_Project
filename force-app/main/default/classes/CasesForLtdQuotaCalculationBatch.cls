/* 
    * @author         Andrei Trakhtenberg   <atrakhtenberg@deloitte.co.il> 
    * @created        11-01-2021    
*/ 
public with sharing class CasesForLtdQuotaCalculationBatch implements Database.Batchable<sObject>, Database.Stateful {
    private Date mobilityDate;
    private Decimal totalPrivateLimit;
    private Decimal totalBusinessLimit;
    private Settlement__c settlement = new Settlement__c();
    private List<Case> caseToUpdateList = new List<Case>();

    public CasesForLtdQuotaCalculationBatch() {

    }

    public Database.QueryLocator start(Database.BatchableContext bc){
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
        String status = 'In Process';
        String statusReason = 'Tests 7 Days Before Mobility Completed Successfully';

        String queryStr = 'SELECT Id, Status, StatusReason__c, Requested_Mobility_Date__c, Consumer_Type__c, Customer_Contract__r.Total_KVA__c, Customer_Contract__r.Private__c, Supplier_in_Settlement__r.Settlement__c ' +
                          'FROM Case '+
                          'WHERE RecordTypeId =: mobilityRecordTypeId '+
                          'AND Status =: status '+
                          'AND StatusReason__c =: statusReason '+
                          'AND Request_for_Old_Settlement__c = false ' +
//                          'AND Requested_Mobility_Date__c =: mobilityDate ' +
                          'ORDER BY CreatedDate ASC';

        return Database.getQueryLocator(queryStr);
    }

    public void execute(Database.BatchableContext bc, List<Case> caseList){
        List<Case> casesToUpdateList = new List<Case>();
        Map<Id, Id> caseToSettlementMap = new Map<Id, Id>();
        Set<Id> caseIdSet = new Set<Id>();

        System.debug('@@@CASELIST: ' + caseList);

        for(Case cs : caseList){
            caseToSettlementMap.put(cs.Id, cs.Supplier_in_Settlement__r.Settlement__c);
            caseIdSet.add(cs.Id);
        }
        Map<Id, Settlement__c> settlementMap = new Map<Id, Settlement__c>([SELECT Id, Private_Limit__c, Private_Limit_in_Use__c, Business_Limit__c, Business_Limit_in_Use__c, Reached_the_General_limit__c, Reached_the_home_limit__c 
                                                                           FROM Settlement__c 
                                                                           WHERE Id IN: caseToSettlementMap.values()]);

        List<Request_Per_Meter__c> rpmList = [SELECT Id, Status__c, Status_Reason__c, Request__c 
                                              FROM Request_Per_Meter__c 
                                              WHERE Request__c IN: caseIdSet];
        System.debug('rpmList: ' + rpmList);

        Map<Id, List<Request_Per_Meter__c>> caseIdToRMPListMap= new Map<Id, List<Request_Per_Meter__c>>();
        for(Request_Per_Meter__c rpm : rpmList){
            if(!caseIdToRMPListMap.containsKey(rpm.Request__c)){
                caseIdToRMPListMap.put(rpm.Request__c, new List<Request_Per_Meter__c>());
            }
            caseIdToRMPListMap.get(rpm.Request__c).add(rpm);
        }
        System.debug('caseIdToRMPListMap: ' + caseIdToRMPListMap);

        List<Request_Per_Meter__c> rpmToUpdateList = new List<Request_Per_Meter__c>();
        List<Settlement__c> settlementToUpdateList = new List<Settlement__c>();
        Map<Id, Decimal> privateMaxLimitStlm = new Map<Id, Decimal>();
        Map<Id, Decimal> businessMaxLimitStlm = new Map<Id, Decimal>();                        
        for(Case cs : caseList){
            Settlement__c setlmnt = settlementMap.get(caseToSettlementMap.get(cs.Id));

            if(cs.Customer_Contract__r.Private__c == true){
                if(!privateMaxLimitStlm.containsKey(setlmnt.Id)){
                    privateMaxLimitStlm.put(setlmnt.Id, setlmnt.Private_Limit_in_Use__c);
                }
                    Decimal totalKVA = privateMaxLimitStlm.get(setlmnt.Id) + cs.Customer_Contract__r.Total_KVA__c;
                    privateMaxLimitStlm.put(setlmnt.Id, totalKVA);
                if((privateMaxLimitStlm.get(setlmnt.Id) - cs.Customer_Contract__r.Total_KVA__c) < setlmnt.Private_Limit__c){

                    cs.Status = 'Approved';
                    cs.StatusReason__c = 'Approved to mobility';
                    for(Request_Per_Meter__c rpm : caseIdToRMPListMap.get(cs.Id)){
                        rpm.Status__c = 'Approved';
                        rpm.Status_Reason__c = 'Coverage Check Succeeded';
                        rpmToUpdateList.add(rpm);
                    }
                } else {
                    cs.Status = 'Close';
                    cs.StatusReason__c = 'quota reached to maximum';
                    setlmnt.Reached_the_home_limit__c = true;
                    for(Request_Per_Meter__c rpm : caseIdToRMPListMap.get(cs.Id)){
                        rpm.Status__c = 'Rejected';
                        rpm.Status_Reason__c = 'Contract Request Failed';
                        rpmToUpdateList.add(rpm);
                    }
                }
            } else if(cs.Customer_Contract__r.Private__c == false){
                if(!businessMaxLimitStlm.containsKey(setlmnt.Id)){
                    businessMaxLimitStlm.put(setlmnt.Id, setlmnt.Business_Limit_in_Use__c);
                } 
                    Decimal totalKVA = businessMaxLimitStlm.get(setlmnt.Id) + cs.Customer_Contract__r.Total_KVA__c;
                    businessMaxLimitStlm.put(setlmnt.Id, totalKVA);                
                if((businessMaxLimitStlm.get(setlmnt.Id) - cs.Customer_Contract__r.Total_KVA__c) < setlmnt.Business_Limit__c){
                    cs.Status = 'Approved';
                    cs.StatusReason__c = 'Approved to mobility';
                    for(Request_Per_Meter__c rpm : caseIdToRMPListMap.get(cs.Id)){
                        rpm.Status__c = 'Approved';
                        rpm.Status_Reason__c = 'Coverage Check Succeeded';
                        rpmToUpdateList.add(rpm);
                    }
                } else {
                    cs.Status = 'Close';
                    cs.StatusReason__c = 'quota reached to maximum';
                    setlmnt.Reached_the_General_limit__c = true;
                    for(Request_Per_Meter__c rpm : caseIdToRMPListMap.get(cs.Id)){
                        rpm.Status__c = 'Rejected';
                        rpm.Status_Reason__c = 'Contract Request Failed';
                        rpmToUpdateList.add(rpm);
//                        settlementToUpdateList.add(setlmnt);

                    }
                }
            }
            caseToUpdateList.add(cs);
        }
        update rpmToUpdateList;
        //update caseList;
        update settlementMap.values();
    }

    public void finish(Database.BatchableContext bc){
        update caseToUpdateList;
    }
}