/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 08-14-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
public class SupplierApplicationTriggerHelper {

   public static void ownerAssociation(List<Supplier_Application__c> newSupplierApplicationList){

        Map<String,String> supplierQueueIDMap = Utils_Global_Functions.assginOwnerQueueUtils(newSupplierApplicationList);
		System.debug('Map'+supplierQueueIDMap);
        for(Supplier_Application__c sapp : newSupplierApplicationList){
            System.debug('sapp: '+supplierQueueIDMap.get(sapp.Supplier__c));
            if(supplierQueueIDMap.get(sapp.Supplier__c)==null){
                sapp.OwnerId = Label.PELE_Automation_ID;
            }
            else{
                sapp.OwnerId = supplierQueueIDMap.get(sapp.Supplier__c);
            }
        }
    }
    public static void changeStatus(List<Supplier_Application__c> newList, Map<Id, Supplier_Application__c> oldMap){
        Set<Id> SupplierApplicationIdSet = new Set<Id>();
        Id profileId = userinfo.getProfileId();
        String profileName = [SELECT Id, Name FROM Profile WHERE Id =: profileId].Name;
        
        for (Supplier_Application__c SA : newList) {
            if (SA.TrigerForReject__c != oldMap.get(SA.Id).TrigerForReject__c && SA.TrigerForReject__c == true) {
                SupplierApplicationIdSet.add(SA.Id);
            } 
            SA.TrigerForReject__c = false;
        }
        Set<String> statuses = new Set<String>{'In Process', 'In Review'};
        List<Case> requestsList = [SELECT Id, Status, StatusReason__c FROM Case WHERE Supplier_Application__c IN: SupplierApplicationIdSet AND Status IN: statuses];
         for (Case CS : requestsList) { 
            CS.Status = 'Close';
         if (profileName == 'Custom Community User') {
              CS.StatusReason__c = 'Closed By Supplier';
          } else {
              CS.StatusReason__c = 'Manually closed by Hanam';
            }  
         }
         update requestsList;

         if (!SupplierApplicationIdSet.isEmpty()) {
            List<Request_Per_Meter__c> RPMList = [SELECT Id, Status__c, Status_Reason__c FROM Request_Per_Meter__c WHERE Supplier_Application__c IN: SupplierApplicationIdSet] ;
            for (Request_Per_Meter__c CurrentRPM : RPMList) {
                CurrentRPM.Status__c = 'Rejected';
                CurrentRPM.Status_Reason__c = 'Contract Request Failed';
            }
            update RPMList;
         }   
     }
}