public with sharing class CustomDataTable_LWCController {

    @AuraEnabled
    public static List<sObject> getRecords(String searchquery){
        try {
            return Database.query(searchquery);
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}