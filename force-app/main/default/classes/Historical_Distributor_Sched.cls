global with sharing class Historical_Distributor_Sched implements Schedulable {
    
    global void execute(SchedulableContext SC) {
        historicalDistributorMarkForSendEmail();
    }

    public void historicalDistributorMarkForSendEmail(){
        Map<Id, String> AccIdToRelatedMetersShortNumMap = new Map<Id,String>(); 
        
        //(1) List from SOQL
        List<Case> RequestList = new List<Case>(
            [SELECT Id, HistoricalDistributor__c, HistoricalDistributorId__c, Supplier_in_Settlement__c, 
                    Supplier_in_Settlement__r.Hanam_ID__c, HistoricalDistributor__r.Supplier__c, 
                (
                SELECT id, Short_Number__c
                FROM Requests_Per_Meter_Per_Request__r
                )
            FROM Case 
            WHERE CreatedDate = TODAY 
                AND HistoricalDistributorId__c != null
                AND HistoricalDistributorId__c != 'IECIL'
                AND Status = 'In Process'
                AND HistoricalDistributor__c != null]);

        System.debug('RequestList --> ' + RequestList);
        
        //(2) Run over the data, and create the "AccId To RelatedMetersShortNum" map
        for(Case request : RequestList){
            Id accId = request.HistoricalDistributor__r.Supplier__c;
            if(!AccIdToRelatedMetersShortNumMap.keySet().contains(accId)){
                AccIdToRelatedMetersShortNumMap.put(accId, '');
            }
            String shortNumbersString = '';
            for(Request_Per_Meter__c rpm : request.Requests_Per_Meter_Per_Request__r){
                if(!String.isBlank(rpm.Short_Number__c)){
                    if(shortNumbersString == ''){
                         shortNumbersString += rpm.Short_Number__c;
                    }
                    else{
                        shortNumbersString += ','+ rpm.Short_Number__c;
                    }
                }
            }
            String currentRelatedMetersShortNum = AccIdToRelatedMetersShortNumMap.get(accId);
            if(currentRelatedMetersShortNum == ''){
                currentRelatedMetersShortNum += shortNumbersString;
            }
            else{
                currentRelatedMetersShortNum += ','+shortNumbersString;
            }
            AccIdToRelatedMetersShortNumMap.put(accId, currentRelatedMetersShortNum);
        }

        //(3) create suppliers(Accounts) UpdateList
        List<Account> suppliersToUpdateList = new List<Account>();
        for(Id accId : AccIdToRelatedMetersShortNumMap.keySet()){
            Account acc = new Account(id = accId);
            acc.Related_Meters_Short_Num__c = AccIdToRelatedMetersShortNumMap.get(accId);
            acc.send_meter_data__c = true;
            suppliersToUpdateList.add(acc);
        }
        if(!suppliersToUpdateList.isEmpty()){
            update suppliersToUpdateList;
        }
    }
}