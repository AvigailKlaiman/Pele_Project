/*
Task:R-02681
Last Modified By: Avigail Klaima
Last Modified Date: 06/07/2025
Created By:Gal Zuck
*/
global with sharing class CheckMobilityRequestAfterSign {
 
    @InvocableMethod(label = 'CheckMobilityRequestAfterSign' description = 'Check if case is the winner')
    global static void getFlowInputAndEnqueueJob(List<FLowInput> caseIdList) {
        System.debug('##caseIdList==> ' + caseIdList);
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
        Business_Days_Calculation__c businessDaysCalculation = Business_Days_Calculation__c.getInstance();
        Set<String> relevantCaseStatusSet = new Set<String>{'In Process', 'Approved', 'In Review'};
        Set<String> flowCaseContractNumberSet = new Set<String>();
        List<Case> loseCasesToUpdateList = new List<Case>();
        List<Request_Per_Meter__c> rpmToUpdateList = new List<Request_Per_Meter__c>();
        Set<Id> flowCaseIds = new Set<Id>();
        Map<Id, Case> caseIdToWonByPOASignDateAndDealStartDateCaseMap = new Map<Id, Case>();
        Map<Id, Case> caseIdToPresumablyWonCasesMap = new Map<Id, Case>();
        Map<Id, Case> caseIdToWonCasesMap = new Map<Id, Case>();
       // Map<Id, Case> caseIdToInReviewCaseMap = new Map<Id, Case>();
        Map<Id, Case> caseIdToCloseCaseMap = new Map<Id, Case>();
        Map<String, List<Case>> customerContractToCasesListMap = new Map<String, List<Case>>();
        Map<Id, List<Request_Per_Meter__c>> caseIdToRPMListMap = new Map<Id, List<Request_Per_Meter__c>>();
        Date DealStartDate;
        Date futureDate = Date.today().addMonths(2);
        Date MobilityIn2Months = Date.newInstance(futureDate.year(), futureDate.month(), 1);
        Map<Id,Date> caseIdToDealStartDate = new map<Id,Date>();
 
        for(FLowInput fInput: caseIdList){
            flowCaseIds.add(fInput.caseId);
        }
        System.debug('##flowCaseIds==> ' + flowCaseIds);
        Map<Id,Case> relevantCasesFromFlowMap = new Map<Id,Case>([SELECT Id, Comments__c, Status, StatusReason__c, Contract_Number__c, Customer_Contract__c, Customer_Contract__r.TotalBasicMeter__c, Basic_Approval_Date__c, Deal_Start_Date__c, LastDatetoSignPOA__c, Mobility_Sign_Check__c, Power_of_Attorney__c, POA_Sign_Date__c,
                                                                  PowerOfAttorneyStatus__c, Power_of_Attorney__r.Status__c, Power_of_Attorney__r.Last_Date_to_Sign__c, Customer_Contract__r.POASignatureDateTime__c, MinimumApprovalDealDate__c, CaseNumber, Power_of_Attorney__r.Signature_Date__c,
                                                                  Customer_Contract__r.Basic_Meter_Count__c, ManuallyUpdated__c, Mobility_Due_Customer_Exchange__c, Supplier_in_Settlement__c  
                                                                  FROM Case
                                                                  WHERE Id IN: flowCaseIds
                                                                  AND RecordTypeId =: mobilityRecordTypeId]);
        for(Case cs : relevantCasesFromFlowMap.values()){
             if (!customerContractToCasesListMap.containsKey(cs.Customer_Contract__c)) {
                customerContractToCasesListMap.put(cs.Customer_Contract__c, new List<Case>());
             }
             customerContractToCasesListMap.get(cs.Customer_Contract__c).add(cs);
             flowCaseContractNumberSet.add(cs.Contract_Number__c);
            if(cs.ManuallyUpdated__c == false && cs.Deal_Start_Date__c < Date.today() && cs.MinimumApprovalDealDate__c > Date.today() && cs.Mobility_Due_Customer_Exchange__c == false && cs.Supplier_in_Settlement__c != System.Label.ID_IECIL){
                    DealStartDate = Date.newInstance(cs.MinimumApprovalDealDate__c.year(), cs.MinimumApprovalDealDate__c.month() + 1, 1);
                    caseIdToDealStartDate.put(cs.Id, DealStartDate);
            }else{
                caseIdToDealStartDate.put(cs.Id, cs.Deal_Start_Date__c);
            }
 
        }
 
        for (Case cs : [SELECT Id, Comments__c, Status, StatusReason__c, Customer_Contract__c, Contract_Number__c, Deal_Start_Date__c, LastDatetoSignPOA__c, Mobility_Sign_Check__c, Power_of_Attorney__c, POA_Sign_Date__c,
                        PowerOfAttorneyStatus__c, Power_of_Attorney__r.Status__c, Power_of_Attorney__r.Last_Date_to_Sign__c, Customer_Contract__r.POASignatureDateTime__c, CaseNumber, CaseApprovalDate__c, Power_of_Attorney__r.Signature_Date__c,
                        Customer_Contract__r.TotalBasicMeter__c, MinimumApprovalDealDate__c, Customer_Contract__r.Basic_Meter_Count__c, ManuallyUpdated__c, Mobility_Due_Customer_Exchange__c, Supplier_in_Settlement__c  
                        FROM Case
                        WHERE Contract_Number__c IN: flowCaseContractNumberSet
                        AND (Status IN: relevantCaseStatusSet OR (Status = 'On Hold' AND StatusReason__c = 'Contract in CE'))
                        AND POA_Sign_Date__c != null
                        AND RecordTypeId =: mobilityRecordTypeId
                        AND Id NOT IN: relevantCasesFromFlowMap.keySet()]) {
            customerContractToCasesListMap.get(cs.Customer_Contract__c)?.add(cs);
        }
        System.debug('##customerContractToCasesListMap==> ' + customerContractToCasesListMap);
        System.debug('##flowCaseContractNumberSet==> ' + flowCaseContractNumberSet);
 
 
            for (Case cs : relevantCasesFromFlowMap.values()) {
              
                 if (cs.POA_Sign_Date__c < cs.Customer_Contract__r.POASignatureDateTime__c) {
                    System.debug('##On_else_if1==> ' + 'cs=> ' + cs.Comments__c);
                    cs.Status = 'Close';
                    cs.StatusReason__c = 'Later POA Was Signed to Another Supplier';
                    caseIdToCloseCaseMap.put(cs.Id, cs);
                }
                // Check if the case is the only open case for this contract ---> win
                else if (customerContractToCasesListMap.get(cs.Customer_Contract__c).size() == 1 /*&& !caseIdToInReviewCaseMap.containsKey(cs.Id)*/ && !caseIdToCloseCaseMap.containsKey(cs.Id)) {
                    caseIdToPresumablyWonCasesMap.put(cs.Id, cs);
                }
                List<Case> relevantCaseList = customerContractToCasesListMap?.get(cs.Customer_Contract__c);
                if (relevantCaseList != null  && (!caseIdToPresumablyWonCasesMap.containsKey(cs.id))) {
                    for (Case relevantCase : relevantCaseList) {
                        if(relevantCase.Id != cs.Id){
                            DealStartDate = caseIdToDealStartDate.get(cs.Id);
                            // cs = Case from flow  relevantCase = Other Case related to this contract
                            //6.1 - Case was signed before others but Deal date is later or equal to others
                            if (cs.POA_Sign_Date__c < relevantCase.POA_Sign_Date__c && DealStartDate >= relevantCase.Deal_Start_Date__c) {
                                System.debug('##On_if2==> ' + 'cs=> ' + cs.Comments__c + ' relevant=> ' + relevantCase.Comments__c);
                                cs.Status = 'Close';
                                cs.StatusReason__c = 'Later POA Was Signed to Another Supplier';
                                caseIdToCloseCaseMap.put(cs.Id, cs);
                            //7
                            }else if ((cs.POA_Sign_Date__c > relevantCase.POA_Sign_Date__c && DealStartDate >= relevantCase.Deal_Start_Date__c) ||
                            (cs.POA_Sign_Date__c < relevantCase.POA_Sign_Date__c && DealStartDate <= relevantCase.Deal_Start_Date__c)) {
                                System.debug('##On_else_if1==> ' + 'cs=> ' + cs.Comments__c + ' relevant=> ' + relevantCase.Comments__c);
                                caseIdToWonByPOASignDateAndDealStartDateCaseMap.put(cs.Id, cs);
                                caseIdToPresumablyWonCasesMap.put(cs.Id, cs);
                            //7.1
                                if (caseIdToWonByPOASignDateAndDealStartDateCaseMap.containsKey(cs.Id) && (cs.POA_Sign_Date__c > relevantCase.POA_Sign_Date__c && DealStartDate <= relevantCase.Deal_Start_Date__c)) {
                                    System.debug('##On_else_if2==> ' + 'cs=> ' + cs.Comments__c + ' relevant=> ' + relevantCase.Comments__c);
                                    relevantCase.Status = 'Close';
                                    relevantCase.StatusReason__c = 'Later POA Was Signed to Another Supplier';
                                    caseIdToCloseCaseMap.put(relevantCase.Id, relevantCase);
                                }
                            //8 - Signed at the same Date ---> Winner is the one with the lower Case Number (The Older Case)
                            }else if (cs.POA_Sign_Date__c == relevantCase.POA_Sign_Date__c) {
                                System.debug('##On_else_if3==> ' + 'cs=> ' + cs.Comments__c + ' relevant=> ' + relevantCase.Comments__c);
                                if(Integer.valueOf(cs.CaseNumber) < Integer.valueOf(relevantCase.CaseNumber)){
                                    relevantCase.Status = 'Close';
                                    relevantCase.StatusReason__c = 'Later POA Was Signed to Another Supplier';
                                    caseIdToCloseCaseMap.put(relevantCase.Id, relevantCase);
                                    caseIdToPresumablyWonCasesMap.put(cs.Id, cs);
                                }else {
                                    cs.Status = 'Close';
                                    cs.StatusReason__c = 'Later POA Was Signed to Another Supplier';
                                    caseIdToCloseCaseMap.put(cs.Id, cs);
                                    caseIdToPresumablyWonCasesMap.put(relevantCase.Id, relevantCase);
                                }
                            }
                        }
                    }
            }
            System.debug('##caseIdToPresumablyWonCasesMap==> ' + caseIdToPresumablyWonCasesMap);
            if (!caseIdToPresumablyWonCasesMap.isEmpty()) {
                for (Case csWin : caseIdToPresumablyWonCasesMap.values()) {
                    if (!caseIdToCloseCaseMap.containsKey(csWin.Id)  && csWin.Status == 'In Process' && csWin.StatusReason__c == 'In POA process') {
                        csWin.Status = 'In Process';
                        csWin.StatusReason__c = 'After Approved Power of Attorney';
                        csWin.Mobility_Sign_Check__c = 'Win';
                        caseIdToWonCasesMap.put(cs.Id, cs);
                    }
                }
            }
         }
        System.debug('##caseIdToWonByPOASignDateAndDealStartDateCaseMap==> ' + caseIdToWonByPOASignDateAndDealStartDateCaseMap);
        System.debug('##caseIdToWonCasesMap==> ' + caseIdToWonCasesMap);
      //  System.debug('##caseIdToInReviewCaseMap==> ' + caseIdToInReviewCaseMap);
        System.debug('##caseIdToCloseCaseMap==> ' + caseIdToCloseCaseMap);
       
        for (Request_Per_Meter__c rpm : [SELECT Id, Name, Status__c, Status_Reason__c, Request__c
                                         FROM Request_Per_Meter__c
                                         WHERE Request__c IN: caseIdToWonCasesMap.keySet()])
                                 {
              if (caseIdToWonCasesMap.containsKey(rpm.Request__c) && rpm.Status__c == 'In Process') {
                rpm.Status_Reason__c = 'After Approved Power of Attorney';
                rpmToUpdateList.add(rpm);
            }
        }
 
        for (String key : customerContractToCasesListMap.keySet()) {
            for (Case cs : customerContractToCasesListMap.get(key)) {
                if (!caseIdToWonCasesMap.containsKey(cs.Id) && cs.Status == 'Close') {
                    System.debug('###csLost==> ' + cs.Comments__c);
                    cs.Mobility_Sign_Check__c = 'Lose';
                    //Update Deal Date For case from flow
                    cs.Deal_Start_Date__c = caseIdToDealStartDate.get(cs.Id);
                    cs.Requested_Mobility_Date__c = caseIdToDealStartDate.get(cs.Id);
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
       
        if (!caseIdToWonCasesMap.isEmpty()) {
            Utils_Global_Functions.dmlOnObjectListWithLog(caseIdToWonCasesMap.values(), 'Case', 'update', 'CheckMobilityRequestAfterSign_Queue', 'Queue');
        }
        if (!rPMToUpdateList.isEmpty()) {
            Utils_Global_Functions.dmlOnObjectListWithLog(rPMToUpdateList, 'Request_Per_Meter__c', 'update', 'CheckMobilityRequestAfterSign_Queue', 'Queue');
        }
       
 
            List<Case> approvedPoACasesToUpdateList = new List<Case>();
            if(!caseIdToWonCasesMap.isEmpty()){
                for (Case cs : caseIdToWonCasesMap.Values()) {
                    if(cs.Supplier_in_Settlement__c != System.Label.ID_IECIL && (cs.ManuallyUpdated__c == false  || (cs.ManuallyUpdated__c == true && cs.Basic_Approval_Date__c == null))){
                        if(cs.Mobility_Due_Customer_Exchange__c == false){
                            if(MobilityIn2Months == caseIdToDealStartDate.get(cs.Id)){
                                cs.Basic_Approval_Date__c = businessDaysCalculation.Last_Business_Day_Of_Next_Month__c;
                            }else{
                                cs.Basic_Approval_Date__c = businessDaysCalculation.ExpectedApprovalDate__c;
                            }
                        }
                        else {
                            cs.Basic_Approval_Date__c = Date.today();
                        }
                        //Update Deal Date For case from flow
                        cs.Deal_Start_Date__c = caseIdToDealStartDate.get(cs.Id);
                        cs.Requested_Mobility_Date__c = caseIdToDealStartDate.get(cs.Id);
                    }
                    approvedPoACasesToUpdateList.add(cs);
                }
            }
            System.debug('###approvedPoACasesToUpdateList==> ' + approvedPoACasesToUpdateList);
            if (!approvedPoACasesToUpdateList.isEmpty()) {
                Utils_Global_Functions.dmlOnObjectListWithLog(approvedPoACasesToUpdateList, 'Case', 'update', 'CheckMobilityRequestAfterSign_Queue', 'Queue');
        }
    }
 
    global class FLowInput{
        @InvocableVariable(required = true)
        global Id caseId;
        //global String fastMobilityOnOff;
    }
   }