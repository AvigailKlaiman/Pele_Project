public with sharing class PowerOfAttornyTriggerHelper {

    public static final String TRiGGER_CLASS_NAME =  'PowerOfAttornyTriggerHelper';
    public static Map<String, Schema.RecordTypeInfo> accRTMap = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName();

    public static void WSEDeletePOA(List<Power_of_Attorney__c> newPoaList,Map<Id, Power_of_Attorney__c> oldPoaMap){
        System.debug('###PowerOfAttornyTriggerHelper###');
        List<String> POAIdWesListForDelete = new List<String>();
        for(Power_of_Attorney__c POA : newPoaList){
            if(POA.Delete_Document_From_WES__c != oldPoaMap.get(POA.id).Delete_Document_From_WES__c && POA.Delete_Document_From_WES__c == true){
                POAIdWesListForDelete.add(POA.Id_Wes__c);
            }
        }
        if(POAIdWesListForDelete.size()>0){
            WSEDeletePOAFuture(POAIdWesListForDelete);
        }
    }
    
    @future (callout=true)
    public static void WSEDeletePOAFuture(List<String> POAIdWesListForDelete){

        Outbound_WSE_C3_Rest c3 = new Outbound_WSE_C3_Rest (); 
        String token = c3.getBearerToken();
        String BearerToken = 'Bearer '+ token;
        for(String IdWes : POAIdWesListForDelete){
            try{
                HttpResponse res = c3.sendData(IdWes, BearerToken);                
            }
            catch(Exception exp) {
                Utils_Global_Functions.insertLogTrigger( exp.getMessage() + '\n' + exp.getStackTraceString(), TRiGGER_CLASS_NAME );
            }
        }
    }
}