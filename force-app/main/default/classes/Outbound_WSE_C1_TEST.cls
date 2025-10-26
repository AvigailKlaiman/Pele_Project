@isTest
public with sharing class Outbound_WSE_C1_TEST {   
    @TestSetup
    static void makeData(){
        String envValLabel = TestDataFactory.ENV_VALUE;
        insert new ENV__c(Env_value__c = envValLabel);

        Account acct = TestDataFactory.createAccount('Supplier', 'TestAcc', 'Test');
        acct.ID_BN__c='204614838';
        insert acct;  

        Contact cont = TestDataFactory.createContact(acct.Id,'854698521');
        insert cont;

        Power_of_Attorney__c POA1 = new Power_of_Attorney__c(Next_notify_date__c = System.today(), Status__c= 'Created', name='POA1', Authorized_Contact__c=cont.id, Signature_Type__c='Approved Signature', Last_Date_to_Sign__c =Date.today().addDays(-1));
        insert new List<Power_of_Attorney__c>{POA1};

        ContentVersion cv1 = new ContentVersion();
        cv1.ContentLocation = 'S';
        cv1.VersionData = EncodingUtil.base64Decode('aGVsbG8gdGVzdCBvZiBnYXRlIHNjYW5uZXI=');
        cv1.PathOnClient = 'filename.pdf';
        cv1.Title = 'title1';
        cv1.IsNeedToScun__c = false;
        insert cv1;   

        Id cd = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =: cv1.Id].ContentDocumentId;

        ContentDocumentLink conDocLink = new ContentDocumentLink(LinkedEntityId = POA1.Id, ContentDocumentId = cd, ShareType = 'I');
        insert conDocLink;
    }
    
    @isTest
    public static void OutboundC1Test(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Test.startTest();
        System.enqueueJob(new Outbound_WSE_C1());
        Test.stopTest();
    }

    @isTest
    public static void OutboundC1Test1(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Outbound_WSE_C1_Schd s=new Outbound_WSE_C1_Schd();
        Test.startTest();
        s.execute(null);
        Test.stopTest();
    }
    
    // @isTest
    // public static void OutboundC1Test2(){
    //     Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator2());
    //     Test.startTest();
    //     System.enqueueJob(new Outbound_WSE_C1());
    //     Test.stopTest();
    // }

    
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        // Implement this interface method
        public HTTPResponse respond(HTTPRequest req) {    
            // Create a fake response
             HttpResponse res = new HttpResponse();
             res.setHeader('Content-Type', 'application/json');
             res.setBody('{"status":200,"result":0,"description":"test","filename":"test file","data_id":"1234","cdr":false,"cdrfile":"test"}');
             res.setStatusCode(200);
             return res;
         }
     }
     
     public class MockHttpResponseGenerator2 implements HttpCalloutMock {
         // Implement this interface method
         public HTTPResponse respond(HTTPRequest req) {    
             // Create a fake response
              HttpResponse res = new HttpResponse();
              res.setHeader('Content-Type', 'application/json');
              res.setBody('{"status":400,"result":0,"description":"test","filename":"test file","data_id":"1234","cdr":false,"cdrfile":"test"}');
              res.setStatusCode(400);
              return res;
          }
      }
}