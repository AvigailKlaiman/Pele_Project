public with sharing class RerunForFixedMeters_Queue implements Queueable{

    public void execute(QueueableContext qc){
        Id caseInformationRTId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Information').getRecordTypeId();
        Id caseMobilityRTId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
        
        List<Case> caseList = new List<Case>();
        List<Case> caseToUpdateList = new List<Case>();
        List<Request_Per_Meter__c> rpmToUpdateList = new List<Request_Per_Meter__c>();
        Set<Id> customerContractsFromCaseSet = new Set<Id>();
        Set<Id> relevantCaseIdSet = new Set<Id>();
        Set<Id> contractFromMeterSet = new Set<Id>();
        Set<Id> caseRecordTypeSet = new Set<Id>{caseInformationRTId, caseMobilityRTId};
        Set<String> meterTypeFromMeterRelevantSet = new Set<String>{'Main', 'ראשי',''};
        Set<String> statusReasonSet = new Set<String>{'At least 1 Meter is Not Exist', 
                                                      'At least 1 Meter Doesnt Have Remote Reading Capabilities Due To Technical Issues', 
                                                      'At Least One Meter is being Set Up in IEC Systems', 
                                                      'At Least 1 Meter Without Continuous Registration Capabilities'};
        String status = 'In Review';

        for(Case cs : [SELECT Id, Status, StatusReason__c, Customer_Contract__c, Last_S2_Run__c, Reevaluation_Reason__c, S3_Succeeded__c 
                       FROM Case 
                       WHERE RecordTypeId IN: CaseRecordTypeSet 
                       AND Valid_for_Manual_Reevaluation__c = true
                       AND Status =: status 
                       AND StatusReason__c IN: statusReasonSet]){
            caseList.add(cs);
            customerContractsFromCaseSet.add(cs.Customer_Contract__c);
        }

        System.debug('###caseList==> ' + caseList);
        System.debug('###customerContractsFromCaseSet==> ' + customerContractsFromCaseSet);
        if (!customerContractsFromCaseSet.isEmpty()) {
            for (Meter__c meter : [SELECT Id, Customer_Contract__c 
                                   FROM Meter__c 
                                   WHERE Customer_Contract__c IN: customerContractsFromCaseSet
                                   AND ((Meter_Type__c = 'Main'
                                   AND (Status__c = 'Not exist' OR Status__c = 'Not Valid- Remote Reading Removed'))
                                   OR Meter_Type__c = 'Error')]) {
                contractFromMeterSet.add(meter.Customer_Contract__c);
            }
            System.debug('###contractFromMeterSet==> ' + contractFromMeterSet);
            for (Case cs : caseList) {
                if (!contractFromMeterSet.contains(cs.Customer_Contract__c)) {
                    cs.Status = 'New';
                    cs.StatusReason__c = '';
                    cs.Last_S2_Run__c = null;
                    cs.S3_Succeeded__c = false;
                    cs.Reevaluation_Reason__c = System.Label.Reevaluation_Reason_Fixed_Meter;
                    relevantCaseIdSet.add(cs.Id);
                    caseToUpdateList.add(cs);
                }
            }
            System.debug('###caseToUpdateList==> ' + caseToUpdateList);
            if (!caseToUpdateList.isEmpty()) {
                for (Request_Per_Meter__c rpm : [SELECT Id, Name, Status__c, Status_Reason__c 
                                                 FROM Request_Per_Meter__c 
                                                 WHERE Request__c IN: relevantCaseIdSet
                                                 AND (Meter_Type_from_meter__c IN: meterTypeFromMeterRelevantSet
                                                 OR Meter__c = '')]) {
                    rpm.Status__c = 'New';
                    rpm.Status_Reason__c = '';
                    rpmToUpdateList.add(rpm);
                    System.debug('rpm_for1==> ' + rpm);
                }
                for (Request_Per_Meter__c rpm : [SELECT Id, Name, Status__c, Status_Reason__c 
                                                 FROM Request_Per_Meter__c 
                                                 WHERE Request__c IN: relevantCaseIdSet
                                                 AND Meter_Type_from_meter__c NOT IN: meterTypeFromMeterRelevantSet
                                                 AND Meter__c != null]) {
                    rpm.Status__c = 'Pending Approval';
                    rpm.Status_Reason__c = 'Pending Approval';
                    rpmToUpdateList.add(rpm);
                    System.debug('rpm_for2==> ' + rpm);
                }
            }
        }
        System.debug('###caseToUpdateList==> ' + caseToUpdateList);
        System.debug('###rpmToUpdateList==> ' + rpmToUpdateList);
        Utils_Global_Functions.dmlOnObjectListWithLog(caseToUpdateList, 'Case', 'update', 'RerunForFixedMeters_Batch', 'Batch');
        Utils_Global_Functions.dmlOnObjectListWithLog(rpmToUpdateList, 'Request_Per_Meter__c', 'update', 'RerunForFixedMeters_Batch', 'Batch');
    }
}