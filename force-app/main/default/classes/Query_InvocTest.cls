@isTest
public with sharing class Query_InvocTest {
    @TestSetup
    static void makeData(){

        User_History__c userHist = new User_History__c(Quantity__c = 47, Active_Users__c = 30, Project_Name__c = 'Gefen');
        insert userHist;        
    }

    
    @IsTest
    static void doTest() {
        List<Query_Invoc.FlowInputs> request = new List<Query_Invoc.FlowInputs>();
        Query_Invoc.FlowInputs req = new Query_Invoc.FlowInputs();
        req.queryString = 'SELECT Id, Active_Users__c, Quantity__c, Name, RecordTypeId, Project_Name__c FROM User_History__c WHERE Project_Name__c = \'Gefen\'';
        request.add(req);
        List<Query_Invoc.FlowOutputs> response = new List<Query_Invoc.FlowOutputs>();

        Test.startTest();
        List<User_History__c> userHistList = [SELECT Id, Active_Users__c, Quantity__c, Name, RecordTypeId, Project_Name__c FROM User_History__c WHERE Project_Name__c = 'Gefen'];
            Id [] fixedSearchResults = new Id[1];  
            fixedSearchResults[0] = userHistList[0].Id;  
            Test.setFixedSearchResults( fixedSearchResults );  
            response = Query_Invoc.invoke(request);
        Test.stopTest();

        system.assert(response[0].objList.size() > 0);
    }

    @IsTest
    static void doErrorTest() {
        List<Query_Invoc.FlowInputs> request = new List<Query_Invoc.FlowInputs>();
        Query_Invoc.FlowInputs req = new Query_Invoc.FlowInputs();
        req.queryString = 'SELECT ID FROM WHERE Name=\'TestAcc1 Test1\'';
        request.add(req);
        List<Query_Invoc.FlowOutputs> response = new List<Query_Invoc.FlowOutputs>();

        Test.startTest();
        List<User_History__c> userHistList = [SELECT Id, Active_Users__c, Quantity__c, Name, RecordTypeId, Project_Name__c FROM User_History__c WHERE Project_Name__c = 'Gefen'];
            Id [] fixedSearchResults = new Id[1];  
            fixedSearchResults[0] = userHistList[0].Id;  
            Test.setFixedSearchResults( fixedSearchResults );  
            response = Query_Invoc.invoke(request);
        Test.stopTest();

        system.assert(response[0].objList == null);
        system.assert(response[0].error != null);
    }
}