//!important : this class not in used, replaced by CloseInReviewRequests_Batch
public class CloseInReviewRequestsQueueable implements Queueable, Database.AllowsCallouts {
    public void execute(QueueableContext context) {
        System.debug('CloseInReviewRequest started');
        List<Case> casesToUpdateList = new List<Case>();
        List<Request_Per_Meter__c> rpmsToUpdateList = new List<Request_Per_Meter__c>();
        Map<Id, Case> caseIdToCaseMap = new Map<Id, Case>();
        Map<Id, List<Request_Per_Meter__c>> caseIdtoRpmListMap = new Map<Id, List<Request_Per_Meter__c>>();
        Id caseEndDealRTId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('End_Deal').getRecordTypeId();
        Boolean rejectRPMInClass; 

        for (Case cs : [SELECT Id, Status, StatusReason__c, LastPOADay__c, RecordTypeId, Reject_Requests_In_Review__c, Reject_Due_To_Non_Responsive_Interfaces__c
                        FROM Case
                        WHERE EndRangeRejectFormula__c = true
                        OR Reject_Requests_In_Review__c = true 
                        OR Reject_Due_To_Non_Responsive_Interfaces__c = true]){
            caseIdToCaseMap.put(cs.Id, cs);
        }
        
        for (Request_Per_Meter__c rpm : [SELECT Id, Status__c, Status_Reason__c, Request__c 
                                         FROM Request_Per_Meter__c 
                                         WHERE Request__c IN : caseIdToCaseMap.keySet()]) {
            if (!caseIdtoRpmListMap.containsKey(rpm.Request__c)) {
                caseIdtoRpmListMap.put(rpm.Request__c, new List<Request_Per_Meter__c>());
            }
            caseIdtoRpmListMap.get(rpm.Request__c).add(rpm);
        }

        for (Case c : caseIdToCaseMap.values()) {
            rejectRPMInClass = true;
            
            if(c.Reject_Due_To_Non_Responsive_Interfaces__c){
                rejectRPMInClass = false;
                c.StatusReason__c = 'Rejected Due To Interface Non Answer';
            }
            else if (c.StatusReason__c == 'Contact Details Under Review') {
                rejectRPMInClass = false;
                c.StatusReason__c = 'Invalid Customer Details';
            }
            c.Status = 'Close';

            casesToUpdateList.add(c);

            if (caseIdtoRpmListMap.containsKey(c.Id)  && rejectRPMInClass == true) {
                for (Request_Per_Meter__c rpm : caseIdtoRpmListMap.get(c.Id)) {
                    rpm.Status__c = 'Rejected';
                    rpmsToUpdateList.add(rpm);
                }
            }
        }

        if (!casesToUpdateList.isEmpty()) {
            Utils_Global_Functions.dmlOnObjectListWithLog(casesToUpdateList, 'Case', 'update', 'CloseInReviewRequestsQueueable', 'Queue');
        }
        if (!rpmsToUpdateList.isEmpty()) {
            Utils_Global_Functions.dmlOnObjectListWithLog(rpmsToUpdateList, 'Request_Per_Meter__c', 'update', 'CloseInReviewRequestsQueueable', 'Queue');
        }
    }
}