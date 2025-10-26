public with sharing class CheckMobilityRequestAfterSign_Queue implements Queueable, Database.AllowsCallouts{

    private static Business_Days_Calculation__c businessDaysCalculation = Business_Days_Calculation__c.getInstance();
    private String fastMobilityOnOff;
    private Id caseId;

    public CheckMobilityRequestAfterSign_Queue(Id caseId) {
        this.caseId = caseId;
    }
    public CheckMobilityRequestAfterSign_Queue(Id caseId, String fastMobilityOnOff) {
        this.caseId = caseId;
        this.fastMobilityOnOff = fastMobilityOnOff;
    }

    public void execute(QueueableContext context){
        Set<String> relevantCaseStatusSet = new Set<String>{'In Process', 'Approved', 'In Review'};
        Set<String> flowCaseContractNumberSet = new Set<String>();
        List<Case> loseCasesToUpdateList = new List<Case>();
        List<Request_Per_Meter__c> rpmToUpdateList = new List<Request_Per_Meter__c>();
        Map<Id, Case> flowCaseIdToCaseMap = new Map<Id, Case>();
        Map<Id, Case> caseIdToWonByPOASignDateAndDealStartDateCaseMap = new Map<Id, Case>();
        Map<Id, Case> caseIdToPresumablyWonCasesMap = new Map<Id, Case>();
        Map<Id, Case> caseIdToWonCasesMap = new Map<Id, Case>();
        Map<Id, Case> caseIdToInReviewCaseMap = new Map<Id, Case>();
        Map<Id, Case> caseIdToCloseCaseMap = new Map<Id, Case>();
        Map<String, List<Case>> customerContractToCasesListMap = new Map<String, List<Case>>();
        Map<String, List<Case>> contractsNumberToCaseListMap = new Map<String, List<Case>>();
        Map<Id, List<Request_Per_Meter__c>> caseIdToRPMListMap = new Map<Id, List<Request_Per_Meter__c>>();

        System.debug('##caseId==> ' + caseId);
        if (!Test.isRunningTest()) {
            fastMobilityOnOff = System.Label.Fast_Mobility_On_Off;
        }

        for (Case cs : [SELECT Id, Comments__c, Status, StatusReason__c, Customer_Contract__c, Contract_Number__c, Deal_Start_Date__c, LastDatetoSignPOA__c, Mobility_Sign_Check__c, Power_of_Attorney__c, POA_Sign_Date__c, 
                        PowerOfAttorneyStatus__c, Power_of_Attorney__r.Status__c, Power_of_Attorney__r.Last_Date_to_Sign__c, Customer_Contract__r.POASignatureDateTime__c, CaseNumber
                        FROM Case
                        WHERE Id =: caseId LIMIT 1]){
            if (!customerContractToCasesListMap.containsKey(cs.Customer_Contract__c)) {
                customerContractToCasesListMap.put(cs.Customer_Contract__c, new List<Case>());
            }
            customerContractToCasesListMap.get(cs.Customer_Contract__c).add(cs);
            flowCaseIdToCaseMap.put(cs.Id, cs);
            flowCaseContractNumberSet.add(cs.Contract_Number__c);
        }

        for (Case cs : [SELECT Id, Comments__c, Status, StatusReason__c, Customer_Contract__c, Contract_Number__c, Deal_Start_Date__c, LastDatetoSignPOA__c, Mobility_Sign_Check__c, Power_of_Attorney__c, POA_Sign_Date__c, 
                        PowerOfAttorneyStatus__c, Power_of_Attorney__r.Status__c, Power_of_Attorney__r.Last_Date_to_Sign__c, Customer_Contract__r.POASignatureDateTime__c, CaseNumber
                        FROM Case
                        WHERE Contract_Number__c IN: flowCaseContractNumberSet
                        AND Status IN: relevantCaseStatusSet
                        AND POA_Sign_Date__c != null
                        AND Mobility_Sign_Check__c = 'Win'
                        AND Id NOT IN: flowCaseIdToCaseMap.keySet()]) {
            customerContractToCasesListMap.get(cs.Customer_Contract__c)?.add(cs);
            if (!contractsNumberToCaseListMap.containsKey(cs.Contract_Number__c)) {
                contractsNumberToCaseListMap.put(cs.Contract_Number__c, new List<Case>());
            }
            contractsNumberToCaseListMap.get(cs.Contract_Number__c).add(cs);
        }

        System.debug('##flowCaseIdToCaseMap==> ' + flowCaseIdToCaseMap);
        System.debug('##customerContractToCasesListMap==> ' + customerContractToCasesListMap);
        System.debug('##flowCaseContractNumberSet==> ' + flowCaseContractNumberSet);
        System.debug('##contractsNumberToCaseListMap==> ' + contractsNumberToCaseListMap);
        if (fastMobilityOnOff == 'On') {
            for (Case cs : flowCaseIdToCaseMap.values()) {
                //5
                if (cs.POA_Sign_Date__c == cs.Customer_Contract__r.POASignatureDateTime__c) {
                    System.debug('##On_if1==> ' + cs.Comments__c);
                    cs.Status = 'In Review';
                    cs.StatusReason__c = 'Signed with two suppliers at the same date';
                    caseIdToInReviewCaseMap.put(cs.Id, cs);
                //6
                }else if (cs.POA_Sign_Date__c < cs.Customer_Contract__r.POASignatureDateTime__c) {
                    System.debug('##On_else_if1==> ' + 'cs=> ' + cs.Comments__c);
                    cs.Status = 'Close';
                    cs.StatusReason__c = 'Later POA Was Signed to Another Supplier';
                    caseIdToCloseCaseMap.put(cs.Id, cs);
                }else if (customerContractToCasesListMap.get(cs.Customer_Contract__c).size() == 1 && !caseIdToInReviewCaseMap.containsKey(cs.Id) && !caseIdToCloseCaseMap.containsKey(cs.Id)) {
                    caseIdToPresumablyWonCasesMap.put(cs.Id, cs);
                }
                List<Case> relevantCaseList = contractsNumberToCaseListMap?.get(cs.Contract_Number__c);
                if (relevantCaseList != null) {
                    for (Case relevantCase : relevantCaseList) {
                        //6.1
                        if (cs.POA_Sign_Date__c < relevantCase.POA_Sign_Date__c && cs.Deal_Start_Date__c > relevantCase.Deal_Start_Date__c) {
                            System.debug('##On_if2==> ' + 'cs=> ' + cs.Comments__c + ' relevant=> ' + relevantCase.Comments__c);
                            cs.Status = 'Close';
                            cs.StatusReason__c = 'Later POA Was Signed to Another Supplier';
                            caseIdToCloseCaseMap.put(cs.Id, cs);
                        //7
                        }else if (cs.POA_Sign_Date__c > relevantCase.POA_Sign_Date__c && cs.Deal_Start_Date__c > relevantCase.Deal_Start_Date__c) {
                            System.debug('##On_else_if1==> ' + 'cs=> ' + cs.Comments__c + ' relevant=> ' + relevantCase.Comments__c);
                            caseIdToWonByPOASignDateAndDealStartDateCaseMap.put(cs.Id, cs);
                            caseIdToPresumablyWonCasesMap.put(cs.Id, cs);
                        //7.1
                        }else if (caseIdToWonByPOASignDateAndDealStartDateCaseMap.containsKey(cs.Id) && cs.POA_Sign_Date__c > relevantCase.POA_Sign_Date__c && cs.Deal_Start_Date__c < relevantCase.Deal_Start_Date__c) {
                            System.debug('##On_else_if2==> ' + 'cs=> ' + cs.Comments__c + ' relevant=> ' + relevantCase.Comments__c);
                            relevantCase.Status = 'Close';
                            relevantCase.StatusReason__c = 'Later POA Was Signed to Another Supplier';
                            caseIdToCloseCaseMap.put(relevantCase.Id, relevantCase);
                        //8
                        }else if (cs.POA_Sign_Date__c == relevantCase.POA_Sign_Date__c && Integer.valueOf(cs.CaseNumber) < Integer.valueOf(relevantCase.CaseNumber)) {
                            System.debug('##On_else_if3==> ' + 'cs=> ' + cs.Comments__c + ' relevant=> ' + relevantCase.Comments__c);
                            relevantCase.Status = 'Close';
                            relevantCase.StatusReason__c = 'Later POA Was Signed to Another Supplier';
                            caseIdToCloseCaseMap.put(relevantCase.Id, relevantCase);
                            caseIdToPresumablyWonCasesMap.put(cs.Id, cs);
                        }
                    }
                }
            }
            System.debug('##caseIdToPresumablyWonCasesMap==> ' + caseIdToPresumablyWonCasesMap);
            if (!caseIdToPresumablyWonCasesMap.isEmpty()) {
                for (Case cs : caseIdToPresumablyWonCasesMap.values()) {
                    if (!caseIdToCloseCaseMap.containsKey(cs.Id) && !caseIdToInReviewCaseMap.containsKey(cs.Id)) {
                        cs.Status = 'In Process';
                        cs.StatusReason__c = 'After Approved Power of Attorney';
                        cs.Mobility_Sign_Check__c = 'Win';
                        caseIdToWonCasesMap.put(cs.Id, cs);
                    }
                }
            }

        }else if (fastMobilityOnOff == 'Off') {
            for (String key : customerContractToCasesListMap.keySet()) {
                Case winnerCase = new Case();
                if (customerContractToCasesListMap.get(key).size() == 1) {
                    for (Case cs : customerContractToCasesListMap.get(key)) {
                        if (cs.POA_Sign_Date__c < cs.Customer_Contract__r.POASignatureDateTime__c) {
                            System.debug('##Off_if1==> ' + cs.Comments__c);
                            cs.Status = 'Close';
                            cs.StatusReason__c = 'Later POA Was Signed to Another Supplier';
                            cs.Mobility_Sign_Check__c = 'Lose';
                            caseIdToCloseCaseMap.put(cs.Id, cs);
                        }else if (cs.POA_Sign_Date__c == cs.Customer_Contract__r.POASignatureDateTime__c) {
                            System.debug('##Off_if2==> ' + cs.Comments__c);
                            cs.Status = 'In review';
                            cs.StatusReason__c = 'Signed with two suppliers at the same date';
                            cs.Mobility_Sign_Check__c = 'Lose';
                            caseIdToInReviewCaseMap.put(cs.Id, cs); 
                        }else {
                            System.debug('##Off_else==> ' + cs.Comments__c);
                            cs.Mobility_Sign_Check__c = 'Win';
                            caseIdToWonCasesMap.put(cs.Id, cs);
                        }
                        System.debug('###winnerCase1==> ' + cs.Comments__c);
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
                        winnerCase.Status = 'Close';
                        winnerCase.StatusReason__c = 'Later POA Was Signed to Another Supplier';
                        winnerCase.Mobility_Sign_Check__c = 'Lose';
                        caseIdToCloseCaseMap.put(winnerCase.Id, winnerCase);
                    }else if (winnerCase.POA_Sign_Date__c == winnerCase.Customer_Contract__r.POASignatureDateTime__c) {
                        winnerCase.Status = 'In review';
                        winnerCase.StatusReason__c = 'Signed with two suppliers at the same date';
                        winnerCase.Mobility_Sign_Check__c = 'Lose';
                        caseIdToInReviewCaseMap.put(winnerCase.Id, winnerCase); 
                    }else {
                        caseIdToWonCasesMap.put(winnerCase.Id, winnerCase);
                        System.debug('###caseIdToWonCasesMap==> ' + caseIdToWonCasesMap);
                    }
                }
                System.debug('###winnerCase2==> ' + winnerCase);
            }
        }

        System.debug('##caseIdToWonByPOASignDateAndDealStartDateCaseMap==> ' + caseIdToWonByPOASignDateAndDealStartDateCaseMap);
        System.debug('##caseIdToWonCasesMap==> ' + caseIdToWonCasesMap);
        System.debug('##caseIdToInReviewCaseMap==> ' + caseIdToInReviewCaseMap);
        System.debug('##caseIdToCloseCaseMap==> ' + caseIdToCloseCaseMap);
        for (Request_Per_Meter__c rpm : [SELECT Id, Name, Status__c, Status_Reason__c, Request__c
                                         FROM Request_Per_Meter__c
                                         WHERE Request__c IN: caseIdToInReviewCaseMap.keySet()
                                         OR Request__c IN: caseIdToCloseCaseMap.keySet()
                                         OR Request__c IN: caseIdToWonCasesMap.keySet()]) {
            if (caseIdToInReviewCaseMap.containsKey(rpm.Request__c)) {
                System.debug('###inReviewRPM==> ' + rpm.Name);
                rpm.Status__c = 'In Review';
                rpm.Status_Reason__c = 'Contract Request Failed';
                rpmToUpdateList.add(rpm);
            }else if (caseIdToCloseCaseMap.containsKey(rpm.Request__c)) {
                System.debug('###ClosedRPM==> ' + rpm.Name);
                rpm.Status__c = 'Close';
                rpm.Status_Reason__c = 'Contract Request Failed';
                rpmToUpdateList.add(rpm);
            }else if (caseIdToWonCasesMap.containsKey(rpm.Request__c) && rpm.Status__c == 'In Process') {
                rpm.Status_Reason__c = 'After Approved Power of Attorney';
                rpmToUpdateList.add(rpm);
            }
        }

        for (String key : customerContractToCasesListMap.keySet()) {
            for (Case cs : customerContractToCasesListMap.get(key)) {
                if (!caseIdToWonCasesMap.containsKey(cs.Id)) {
                    System.debug('###csLost==> ' + cs.Comments__c);
                    cs.Mobility_Sign_Check__c = 'Lose';
                    loseCasesToUpdateList.add(cs);
                }
            }
        }

        System.debug('###rPMToUpdateList==> ' + rPMToUpdateList);
        if (!loseCasesToUpdateList.isEmpty()) {
            Utils_Global_Functions.dmlOnObjectListWithLog(loseCasesToUpdateList, 'Case', 'update', 'CheckMobilityRequestAfterSign_Queue', 'Queue');
        }
        if (!caseIdToCloseCaseMap.isEmpty()) {
            Utils_Global_Functions.dmlOnObjectListWithLog(caseIdToCloseCaseMap.values(), 'Case', 'update', 'CheckMobilityRequestAfterSign_Queue', 'Queue');
        }
        if (!caseIdToInReviewCaseMap.isEmpty()) {
            Utils_Global_Functions.dmlOnObjectListWithLog(caseIdToInReviewCaseMap.values(), 'Case', 'update', 'CheckMobilityRequestAfterSign_Queue', 'Queue');
        }
        if (!caseIdToWonCasesMap.isEmpty()) {
            Utils_Global_Functions.dmlOnObjectListWithLog(caseIdToWonCasesMap.values(), 'Case', 'update', 'CheckMobilityRequestAfterSign_Queue', 'Queue');
        }
        if (!rPMToUpdateList.isEmpty()) {
            Utils_Global_Functions.dmlOnObjectListWithLog(rPMToUpdateList, 'Request_Per_Meter__c', 'update', 'CheckMobilityRequestAfterSign_Queue', 'Queue');
        }

      /*  if (fastMobilityOnOff == 'On') {
            String approvedPoAStatusReason = 'After Approved Power of Attorney';
            List<Case> approvedPoACasesToUpdateList = new List<Case>();
            List<Case> approvedPoACaseList = [SELECT Id, Comments__c, Status, StatusReason__c, Customer_Contract__r.TotalBasicMeter__c, CaseApprovalDate__c, MinimumApprovalDealDate__c
                                              FROM Case
                                              WHERE Id IN: flowCaseIdToCaseMap.keySet()
                                              AND StatusReason__c =: approvedPoAStatusReason];
            System.debug('###approvedPoACaseList==> ' + approvedPoACaseList);
            if(!approvedPoACaseList.isEmpty()){
                for (Case cs : approvedPoACaseList) {
                    if (cs.Customer_Contract__r.TotalBasicMeter__c > 0) {
                        cs.CaseApprovalDate__c = businessDaysCalculation.ExpectedApprovalDate__c;
                    }else if (cs.Customer_Contract__r.TotalBasicMeter__c == 0) {
                        if (cs.MinimumApprovalDealDate__c > Date.today()) {
                            cs.CaseApprovalDate__c = cs.MinimumApprovalDealDate__c;
                        }else {
                            cs.CaseApprovalDate__c = Date.today();
                        }
                    }
                    approvedPoACasesToUpdateList.add(cs);
                }
            }
            System.debug('###approvedPoACasesToUpdateList==> ' + approvedPoACasesToUpdateList);
            if (!approvedPoACasesToUpdateList.isEmpty()) {
                Utils_Global_Functions.dmlOnObjectListWithLog(approvedPoACasesToUpdateList, 'Case', 'update', 'CheckMobilityRequestAfterSign_Queue', 'Queue');
            }
        }*/
    }
}