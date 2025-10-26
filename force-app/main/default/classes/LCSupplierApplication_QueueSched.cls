global with sharing class LCSupplierApplication_QueueSched implements Schedulable {

    global void execute(SchedulableContext SC) {
        Boolean requestTypeMobility = false;
        Boolean requestTypeEndDeal = false;

        Submission_Date__c submissionDate = [SELECT First_date_for_Mobility_Submission__c,Last_date_for_Mobility_Submission__c,First_Date_to_End_Deal_Submission__c,Last_Date_to_End_Deal_Submission__c
                                             FROM Submission_Date__c 
                                             WHERE Month_Year__c = THIS_MONTH 
                                             LIMIT 1];

        if(Date.today() > submissionDate.First_date_for_Mobility_Submission__c && Date.today() < submissionDate.Last_date_for_Mobility_Submission__c){
            requestTypeMobility = true;
        }else if(Date.today() > submissionDate.First_Date_to_End_Deal_Submission__c && Date.today() < submissionDate.Last_Date_to_End_Deal_Submission__c){
            requestTypeEndDeal = true;
        }
        if(requestTypeMobility || requestTypeEndDeal){
            System.enqueueJob(new LCSupplierApplication_Queue(requestTypeMobility, requestTypeEndDeal));
        }
    
    }
}