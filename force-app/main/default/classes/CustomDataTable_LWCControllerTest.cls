@isTest
public with sharing class CustomDataTable_LWCControllerTest {


    @TestSetup
    static void setup(){

        User_History__c userHist = new User_History__c(Quantity__c = 47, Active_Users__c = 30, Project_Name__c = 'Gefen');
        insert userHist;   
    }

    @isTest
    public static void getRecordsTest(){
        List<sObject> objList = CustomDataTable_LWCController.getRecords('SELECT Id, Active_Users__c, Quantity__c, Name, RecordTypeId, Project_Name__c FROM User_History__c WHERE Project_Name__c = \'Gefen\'');
        System.assert(objList.size() > 0);
    }

    @isTest
    public static void getRecordsExceptionTest(){
        Exception e = null;
        try {
            List<sObject> objList = CustomDataTable_LWCController.getRecords('SELECT Id FROM Account WHERE Name == \'Lilou Dallas\'');                     
        } catch (Exception ex) {
            e = ex;   
        }
        System.assert(e != null);
    }
}