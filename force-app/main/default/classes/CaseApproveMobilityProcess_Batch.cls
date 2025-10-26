/*
Task: R-02909
Last Modified By: Chana Erlich
Last Modified Date: 28/08/2025
Created By: Maxim Taran
*/
public with sharing class CaseApproveMobilityProcess_Batch implements Database.Batchable<sObject>, Database.Stateful, Schedulable {
    
    public Datetime lastApproveMobilityRun;
    public Integer runNumber;
    public Date runTime;
    
    public CaseApproveMobilityProcess_Batch(Integer runNumber) {
        this.runNumber = runNumber;
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        System.debug('***runNumber: ' + runNumber);
        List<AsyncApexJob> jobs = [SELECT Id, CreatedDate FROM AsyncApexJob WHERE Id = :bc.getJobId() LIMIT 1];
        if (!jobs.isEmpty()) {
            AsyncApexJob job = jobs[0];
            runTime = job.CreatedDate.date();
            System.debug('***runTime: ' + runTime);
        }
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
        String status = 'In Process';
        String queryStr = 'SELECT Id, Comments__c, Status, StatusReason__c, Supplier_in_Settlement__c, Supplier_in_Settlement__r.Supplier__r.ID_BN__c, Supplier_in_Settlement__r.Settlement__c, ' +
                          'LastPOADay__c, Requested_Mobility_Date__c, Update_Date_Check_7_Days_Before_Mobility__c, Customer_Contract__r.Future_Mobility_Date__c, Deal_Start_Date__c, ' +
                          'Customer_Contract__c, Today_Is_7_Days_Before_Mobility__c, ' +
                          'Date_Mobility_Updated_in_Pele__c, POASignatureDateTime__c, Mobility_Due_Customer_Exchange__c, ManuallyUpdated__c, X103_Request__c, PreviousContract__r.Supplier_License__c ' +
                          'FROM Case ' +
                          'WHERE RecordTypeId =: mobilityRecordTypeId ' +
                          'AND Status =: status ' +
                          'AND Today_Is_7_Days_Before_Mobility__c = true';

        return Database.getQueryLocator(queryStr);
    }

    public void execute(Database.BatchableContext bc, List<Case> caseList) {
        
        System.debug('###caseList==> ' + caseList);

        // step 1: Rejecte Requests Due To Supplier
        List<Case> casesAfterSupplierRejection = CaseApproveMobilityProcess_Helper.rejectRequestsDueToSupplier(caseList);

        // step 2: Rejecte Requests Due To Request Per Meter
        List<Case> casesAfterRpmRejection = CaseApproveMobilityProcess_Helper.rejectRequestsDueToRpm(casesAfterSupplierRejection, runNumber, runTime);

        // step 3: Suspend Requests Due To Customer Exchange
        List<Case> casesToApprove = CaseApproveMobilityProcess_Helper.putRequestOnHoldDueToCE(casesAfterRpmRejection);

        // step 4: Approve Requests
        CaseApproveMobilityProcess_Helper.ApproveRequestsAndRpms(casesToApprove);

        // step 5:DML performances
        CaseApproveMobilityProcess_Helper.DMLPerformances();
        lastApproveMobilityRun = CaseApproveMobilityProcess_Helper.lastApproveMobilityRun;
    }

    public void execute(SchedulableContext sc) {
        CaseApproveMobilityProcess_Batch CaseApproveMobilityProcess = new CaseApproveMobilityProcess_Batch(runNumber);
        Database.executeBatch(CaseApproveMobilityProcess);
    }

    public void finish(Database.BatchableContext bc) {
        if (lastApproveMobilityRun != null) {
            Database.executeBatch(new ShovalUpdateDataBatch(lastApproveMobilityRun), 100);
            Database.executeBatch(new CaseMobilityProcess_Batch(lastApproveMobilityRun), 100);
        }
    }

}