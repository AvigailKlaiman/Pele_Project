public with sharing class EndActivityTriggerHelper {

    public static void assginOwnerQueue(List<End_Activity__c> newEndActivityList){

        Map<String,String> supplierQueueIDMap = Utils_Global_Functions.assginOwnerQueueUtils(newEndActivityList);

		for(End_Activity__c newEndActivityOwner : newEndActivityList){
			newEndActivityOwner.OwnerId = supplierQueueIDMap.get(newEndActivityOwner.Supplier__c);
		}
    }
}