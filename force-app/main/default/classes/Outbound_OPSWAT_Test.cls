@isTest
public with sharing class Outbound_OPSWAT_Test {
    @TestSetup
    static void makeData(){

        String envValLabel = TestDataFactory.ENV_VALUE;

        insert new ENV__c(Env_value__c = envValLabel);

         Account acct = TestDataFactory.createAccount('Supplier', 'TestAcc', 'Test'); 
        acct.ID_BN__c = '999239122';
        insert acct;
        
        Contact cont = TestDataFactory.createContact(acct.Id, '999380488');
        insert cont;
        Contact cont2 = TestDataFactory.createContact(acct.Id, '999098767');
        insert cont2;
        
        Power_of_Attorney__c pofatt = new Power_of_Attorney__c (Supplier__c = acct.Id, Name = '16579684');
        insert pofatt;

        
    }

    @isTest 
    public static void testOutbound_OPSWAT(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());  
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator2());  
         
        ContentVersion cv1 = new ContentVersion();
        cv1.ContentLocation = 'S';
        cv1.VersionData = EncodingUtil.base64Decode('aGVsbG8gdGVzdCBvZiBnYXRlIHNjYW5uZXI=');
        cv1.PathOnClient = 'filename.pdf';
        cv1.Title = 'title1';
        cv1.IsNeedToScun__c = false;
        insert cv1;   
        List<ContentVersion> conVersionLst = [SELECT Id,OwnerId, owner.email, VersionData,Title,ContentSize,Related_Source_File__c,PathOnClient, ContentDocumentId FROM ContentVersion WHERE Title = 'title1' LIMIT 1];
        Test.startTest();
        //System.enqueueJob(new Outbound_OPSWAT(conVersionLst[0],conVersionLst[0].ContentDocumentId,2));
        Map<Id,ContentVersion> contentVerMap = new Map<Id,ContentVersion>();
        contentVerMap.put(conVersionLst[0].Id,conVersionLst[0]);
        System.enqueueJob(new Outbound_OPSWAT(contentVerMap));
        Test.stopTest();
    }

    @isTest 
    public static void testOutbound_OPSWAT2(){  
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator3()); 
        ContentVersion cv1 = new ContentVersion();
        cv1.ContentLocation = 'S';
        cv1.VersionData = EncodingUtil.base64Decode('aGVsbG8gdGVzdCBvZiBnYXRlIHNjYW5uZXI=');
        cv1.PathOnClient = 'filename.pdf';
        cv1.Title = 'title1';
        cv1.IsNeedToScun__c = false;
        insert cv1;   
        List<ContentVersion> conVersionLst = [SELECT Id, OwnerId, owner.email,VersionData,Title,ContentSize,Related_Source_File__c,PathOnClient, ContentDocumentId FROM ContentVersion WHERE Title = 'title1' LIMIT 1];
        Test.startTest();
        System.enqueueJob(new Outbound_OPSWAT(conVersionLst[0],conVersionLst[0].ContentDocumentId,2));
        Map<Id,ContentVersion> contentVerMap = new Map<Id,ContentVersion>();
        contentVerMap.put(conVersionLst[0].Id,conVersionLst[0]);
        System.enqueueJob(new Outbound_OPSWAT(contentVerMap));
        Test.stopTest();
    }
    @isTest 
    public static void testOutbound_OPSWAT3(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator4()); 
        ContentVersion cv1 = new ContentVersion();
        cv1.ContentLocation = 'S';
        cv1.VersionData = EncodingUtil.base64Decode('aGVsbG8gdGVzdCBvZiBnYXRlIHNjYW5uZXI=');
        cv1.PathOnClient = 'filename.pdf';
        cv1.Title = 'title1';
        cv1.IsNeedToScun__c = false;
        insert cv1;   
        List<ContentVersion> conVersionLst = [SELECT Id,OwnerId, owner.email, VersionData,Title,ContentSize,Related_Source_File__c,PathOnClient, ContentDocumentId FROM ContentVersion WHERE Title = 'title1' LIMIT 1];
        Test.startTest();
        //System.enqueueJob(new Outbound_OPSWAT(conVersionLst[0],conVersionLst[0].ContentDocumentId,2));
        Map<Id,ContentVersion> contentVerMap = new Map<Id,ContentVersion>();
        contentVerMap.put(conVersionLst[0].Id,conVersionLst[0]);
        System.enqueueJob(new Outbound_OPSWAT(contentVerMap));
        Test.stopTest();
    }
    

    public class MockHttpResponseGenerator implements HttpCalloutMock {
        // Implement this interface method
        public HTTPResponse respond(HTTPRequest req) {    
            // Create a fake response
             HttpResponse res = new HttpResponse();
             res.setHeader('Content-Type', 'application/json');
             res.setBody('{"access_token":"8UT28QKGORMivFqne-6PMRLdTYk3AS0mcxdVwRJEwYsTjwZjqGopk1TRzGX7vHSZpFNFL3HOmX3RKZrQkBap3b16j-XVkwArdDbhusArOBGzYsD1cpA8B87N_RedJrd9btvq2i22cAjPvyJLSVMc297U0V9YZ9rJ3tM429G8mglnsUNUVJJi_nnTJAN6-H038B4Y1aQeRQZVdU72Nr942eYZ3fXv1HXfxwYUZgWyYO5juVaVnoq_ZJHcrFGXfNp5LVrNlnEibHhJ2RGeD-MYKhyVjfkTrATGQhYY--OVCOemUyWKTlwgwBFjgzfpQfOq79raEglOTgEF3Qx78RY2-nBNvgOTRMET4B2fT17Q8EN4UCQLxGZTGq1ACN5j2B3YKT7isjzwAgysloYGJsL4j4D8dCGKgWBO0rTXwx7MfkNsX5TjAYRNCip5vTSRXeSBqhjM_TtwbKCA0HexikSz-XryZT7pKGYhjfRCXtWudd7OUjFYoDRfKTiAhjNk5yJj","token_type":"bearer","expires_in":86400,".issued":"Thu, 25 Jun 2015 12:56:23 GMT",".expires":"Fri, 26 Jun 2015 12:56:23 GMT"}');
             res.setStatusCode(200);
             return res;
         }
     }

     public class MockHttpResponseGenerator2 implements HttpCalloutMock{

        public HTTPResponse respond(HTTPRequest req) {    
            // Create a fake response
             HttpResponse res = new HttpResponse();
             res.setHeader('Content-Type', 'application/json');
             //res.setBody('{"status":200,"result":3000,"description":"test","filename":"test file","data_id":"1234","cdr":true,"cdrfile":"test"}');
             //res.setBody('{"status":200,"result":2000,"description":"test","filename":"test file","data_id":"1234","cdr":true,"cdrfile":"test"}');
             res.setBody('{"status":200,"result":0,"description":"test","filename":"test file","data_id":"1234","cdr":false,"cdrfile":"test"}');
             res.setStatusCode(200);
             return res;
         }
     } 
     public class MockHttpResponseGenerator3 implements HttpCalloutMock{

        public HTTPResponse respond(HTTPRequest req) {    
            // Create a fake response
             HttpResponse res = new HttpResponse();
             res.setHeader('Content-Type', 'application/json');
             //res.setBody('{"status":200,"result":3000,"description":"test","filename":"test file","data_id":"1234","cdr":true,"cdrfile":"test"}');
             //res.setBody('{"status":200,"result":2000,"description":"test","filename":"test file","data_id":"1234","cdr":true,"cdrfile":"test"}');
             res.setBody('{"status":200,"result":3000,"description":"test","filename":"test file","data_id":"1234","cdr":true,"cdrfile":"test"}');
             res.setStatusCode(200);
             return res;
         }
     } 
     public class MockHttpResponseGenerator4 implements HttpCalloutMock{

        public HTTPResponse respond(HTTPRequest req) {    
            // Create a fake response
             HttpResponse res = new HttpResponse();
             res.setHeader('Content-Type', 'application/json');
            // res=2000 for infected file 
             res.setBody('{"status":200,"result":2000,"description":"test","filename":"test file","data_id":"1234","cdr":true,"cdrfile":"test"}');
             res.setStatusCode(200);
             return res;
         }
     } 
}