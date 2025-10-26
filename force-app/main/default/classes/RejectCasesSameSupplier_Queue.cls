public with sharing class RejectCasesSameSupplier_Queue implements Queueable, Database.AllowsCallouts {

    private static Business_Days_Calculation__c businessDaysCalculation = Business_Days_Calculation__c.getInstance();

    public RejectCasesSameSupplier_Queue() {

    }

    public void execute(QueueableContext context){
        Set<Id> caseIdSet = new Set<Id>();
        Set<Id> customerContractIdSet = new Set<Id>();
        Set<Id> accountIdSet = new Set<Id>();
        Set<String> recordTypeNameSet = new Set<String>();
        List<Case> casesToUpdateList = new List<Case>();
        Map<Id, Case> caseIdToCaseMap = new Map<Id, Case>();
        Map<String, Case> keyToOtherCaseMap = new Map<String, Case>();

        for (Case cs : [SELECT Id, Status, StatusReason__c, Customer_Contract__c, AccountId, Record_Type_Name__c, CreatedDate,
                        Customer_Contract__r.Future_Mobility_Date__c, Customer_Contract__r.ID_BN_of_Future_Supplier__c,
                        Supplier_in_Settlement__r.Supplier__r.ID_BN__c, Contract_Belongs_to_the_Supplier__c, Comments__c
                        FROM Case 
                        WHERE (Contract_Belongs_to_the_Supplier__c = true 
                        OR (Status = 'In Process' OR Status = 'In Review'))]){

			System.debug('###case==> ' + cs);
            System.debug('###Initial_Mobility_Date==> ' + businessDaysCalculation.Initial_Mobility_Date__c); 
            System.debug('###Contract_Belongs_to_the_Supplier__c==> ' + cs.Contract_Belongs_to_the_Supplier__c);
            if((cs.Customer_Contract__r.Future_Mobility_Date__c == businessDaysCalculation.Initial_Mobility_Date__c && 
            cs.Customer_Contract__r.ID_BN_of_Future_Supplier__c == cs.Supplier_in_Settlement__r.Supplier__r.ID_BN__c && 
            !(cs.Contract_Belongs_to_the_Supplier__c)) || (cs.Contract_Belongs_to_the_Supplier__c)){
                caseIdToCaseMap.put(cs.Id, cs);
                customerContractIdSet.add(cs.Customer_Contract__c);
                accountIdSet.add(cs.AccountId);
                recordTypeNameSet.add(cs.Record_Type_Name__c);
            }
			
        }
        System.debug('###cases==> ' + caseIdToCaseMap);
        for (Case otherCase : [SELECT Id, Status, Customer_Contract__c, AccountId, Record_Type_Name__c
                               FROM Case
                               WHERE Id NOT IN: caseIdToCaseMap.keySet()
                               AND Record_Type_Name__c IN: recordTypeNameSet
                               AND Customer_Contract__c IN: customerContractIdSet
                               AND AccountId IN: accountIdSet
                               AND Status = 'Approved']) {
            keyToOtherCaseMap.put(otherCase.Customer_Contract__c + ' : ' + otherCase.AccountId + ' : ' + otherCase.Record_Type_Name__c, otherCase);
        }

        if(!caseIdToCaseMap.isEmpty()){
            for (Case cas : caseIdToCaseMap.values()) {
                Case relevantCase = keyToOtherCaseMap.get(cas.Customer_Contract__c + ' : ' + cas.AccountId + ' : ' + cas.Record_Type_Name__c);
                if (relevantCase != null || cas.Contract_Belongs_to_the_Supplier__c == true) {
                    cas.status = 'Close';
                    cas.StatusReason__c = 'Contract exists for this supplier';
                    casesToUpdateList.add(cas);  
                }

            }
            // for (Case cas : [SELECT Id, Status, StatusReason__c FROM Case WHERE Id IN: CaseIdSet]) {
            //     CasesToUpdateList.add(cas);
            // }
            System.debug('###RejectCasesSameSupplier_Queue==> ' + casesToUpdateList);
            Utils_Global_Functions.dmlOnObjectListWithLog(casesToUpdateList, 'Case', 'update', 'RejectCasesSameSupplier_Queue', 'Queueable');
        }
    }
}