@isTest 
public with sharing class Outbound_WSE_C3_TEST { 
    @TestSetup
    static void makeData(){
        Account acct = TestDataFactory.createAccount('Supplier', 'TestAcc', 'Test');
        acct.ID_BN__c='204614838';
        insert acct; 

        Contact cont = TestDataFactory.createContact(acct.Id,'854698521');
        insert cont;

        Outbound_WSE_C3_Object.Request req = new Outbound_WSE_C3_Object.Request();
        req.ComdaInnerIdForDelete ='kfkahdfja';

        Power_of_Attorney__c POA1 = new Power_of_Attorney__c(Status__c= 'Expired', name='POA1', Authorized_Contact__c=cont.id, Signature_Type__c='Approved Signature', Last_Date_to_Sign__c =Date.today().addDays(-1));
        insert new List<Power_of_Attorney__c>{POA1};
    }

    @isTest
    public static void OutboundC3Test(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Test.startTest();
        System.enqueueJob(new Outbound_WSE_C3());
        Test.stopTest();
    }

    
    @isTest
    public static void OutboundC3Test1(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Outbound_WSE_C3_Schd s = new Outbound_WSE_C3_Schd();
        Test.startTest();
        s.execute(null);
        Test.stopTest();
    }

    public class MockHttpResponseGenerator implements HttpCalloutMock {
        // Implement this interface method
        public HTTPResponse respond(HTTPRequest req) {    
            // Create a fake response
             HttpResponse res = new HttpResponse();
             res.setHeader('Content-Type', 'application/json');
             res.setBody('body');
             res.setStatusCode(200);
             return res;
         }
     }
}