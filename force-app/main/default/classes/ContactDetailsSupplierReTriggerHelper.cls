public with sharing class ContactDetailsSupplierReTriggerHelper {
 
    public static void assginOwnerQueue(List<Contact_Details_Supplier_and_customer_Re__c> newContactDetailsSupplierReList){

       Map<String,String> supplierQueueIDMap = Utils_Global_Functions.assginOwnerQueueUtils(newContactDetailsSupplierReList);

		for(Contact_Details_Supplier_and_customer_Re__c newContactDetailsOwner : newContactDetailsSupplierReList){
			
            if(supplierQueueIDMap.get(newContactDetailsOwner.Supplier__c)==null){
                newContactDetailsOwner.OwnerId = Label.PELE_Automation_ID;
            }
            else{
                newContactDetailsOwner.OwnerId = supplierQueueIDMap.get(newContactDetailsOwner.Supplier__c);            }
		}
    }
}