//!important : this class not in used, replaced by POACancelForExpSignatureRange_Batch

public with sharing class POACancelForExpSignatureRange_Queue implements Queueable, Database.AllowsCallouts {
    public String FastMobilityOnOff;

    public POACancelForExpSignatureRange_Queue() {
    }

    public void execute(QueueableContext qc){
        Date yesterday = Date.today().addDays(-1);
        //Set<String> relevantCaseStatusReasonSet = new Set<String>{'In POA process'};
        Set<String> notRelevantPOAStatusSet = new Set<String>{'Rejected', 'Approved & Signed', 'Expired', 'נדחה', 'נחתם', 'לא תקף'};
        Set<String> rejectPOAStatusSet = new Set<String>{'AwaitingCompletionofDepositionDate', 'ממתין להשלמת מועד התצהיר'};
        Set<String> approvedPOAStatusSet = new Set<String>{'Approved & Signed', 'נחתם'};
        Set<Id> caseIdSet = new Set<Id>();
        List<Case> casesToUpdateList = new List<Case>();
        Map<Id, Case> caseIdToCaseMap = new Map<Id, Case>();
        Map<Id, List<Case>> pOAIdToCaseListMap = new Map<Id, List<Case>>();
        Map<Id, Power_of_Attorney__c> pOAIdToPOAToMap = new Map<Id, Power_of_Attorney__c>();
        Map<Id, Power_of_Attorney__c> pOAIdToPOAToUpdateMap = new Map<Id, Power_of_Attorney__c>();

        for (Case cs : [SELECT Id, Comments__c, Status, StatusReason__c, LastDatetoSignPOA__c, Mobility_Sign_Check__c, Power_of_Attorney__c, PowerOfAttorneyStatus__c, 
                        Power_of_Attorney__r.Status__c, Power_of_Attorney__r.Last_Date_to_Sign__c, POASignatureDateTime__c, SupplierDeclaration__c 
                        FROM Case
                        WHERE StatusReason__c = 'In POA process'
                        AND Status = 'In Process'
                        AND ((LastDatetoSignPOA__c != null
                        AND LastDatetoSignPOA__c <=: yesterday AND POASignatureDateTime__c = null)
                        OR (Power_of_Attorney__r.Last_Date_to_Sign__c <=: yesterday 
                        AND Power_of_Attorney__r.Status__c != 'Expired' AND Power_of_Attorney__r.Signature_Date__c = null))]){
            caseIdToCaseMap.put(cs.Id, cs);
            if (!pOAIdToCaseListMap.containsKey(cs.Power_of_Attorney__c)) {
                pOAIdToCaseListMap.put(cs.Power_of_Attorney__c, new List<Case>());
            }
            pOAIdToCaseListMap.get(cs.Power_of_Attorney__c).add(cs);
        }

        System.debug('##pOAIdToCaseListMap==> ' + pOAIdToCaseListMap);
        System.debug('##caseIdToCaseMap==> ' + caseIdToCaseMap);
        if (!caseIdToCaseMap.isEmpty()) {
            for (Power_of_Attorney__c poa : [SELECT Id, Status__c, Type_of_Request__c 
                                             FROM Power_of_Attorney__c 
                                             WHERE Id IN: pOAIdToCaseListMap.keySet()]) {
                pOAIdToPOAToMap.put(poa.Id, poa);
            }
            
            System.debug('##pOAIdToPOAToMap==> ' + pOAIdToPOAToMap);

            for (Case cs : caseIdToCaseMap.values()) {
                if ((pOAIdToPOAToMap.containsKey(cs.Power_of_Attorney__c) && !notRelevantPOAStatusSet.contains(cs.PowerOfAttorneyStatus__c)) || rejectPOAStatusSet.contains(cs.PowerOfAttorneyStatus__c)) {
                    cs.Status = 'Close';
                    cs.StatusReason__c = 'Power of Attorney Failed';
                    System.debug('##cs_if1==> ' + cs.Comments__c);
                    casesToUpdateList.add(cs);
                    Power_of_Attorney__c poa = pOAIdToPOAToMap?.get(cs.Power_of_Attorney__c);
                    if (poa != null) {
                        pOAIdToPOAToUpdateMap.put(poa.Id, poa);       
                    }
                }
            }
            if (!pOAIdToPOAToUpdateMap.isEmpty()) {
                for (Power_of_Attorney__c poa : pOAIdToPOAToUpdateMap.values()) {
                    poa.Status__c = 'Expired';
                }
            }
            
            System.debug('##casesToUpdateList==> ' + casesToUpdateList);
            System.debug('##pOAIdToPOAToUpdateMap==> ' + pOAIdToPOAToUpdateMap);
            if (Test.isRunningTest()) {
                TriggerHandler.bypass('CaseTriggerHandler');
                Utils_Global_Functions.dmlOnObjectListWithLog(casesToUpdateList, 'Case', 'update', 'POACancelForExpSignatureRange_Queue', 'Queue');
                TriggerHandler.clearBypass('CaseTriggerHandler');
            }else{
                if (!casesToUpdateList.isEmpty()){
                    Utils_Global_Functions.dmlOnObjectListWithLog(casesToUpdateList, 'Case', 'update', 'POACancelForExpSignatureRange_Queue', 'Queue');
                }
            }
            if (!pOAIdToPOAToUpdateMap.isEmpty()){
                Utils_Global_Functions.dmlOnObjectListWithLog(pOAIdToPOAToUpdateMap.values(), 'Power_of_Attorney__c', 'update', 'POACancelForExpSignatureRange_Queue', 'Queue');
            }
        }
    }
}