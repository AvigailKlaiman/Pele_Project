@isTest
public with sharing class OpswatGetCleanFile_Queue_Test {
    @TestSetup
    static void makeData(){
        String envValLabel = TestDataFactory.ENV_VALUE;
        insert new ENV__c(Env_value__c = envValLabel);
        
    }

    @isTest 
    public static void testqueueOpswatCode200(){   
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator2());  
        Test.startTest();
            String dataId = '735c95b0-d6fb-46d2-8ab6-fe4951c7bfe4'; 
            ContentVersion cv = new ContentVersion(PathOnClient='test');
            System.enqueueJob(new OpswatGetCleanFile_Queue(cv,null,dataId));
        Test.stopTest();
    }

    @isTest 
    public static void testqueueOpswatCode401(){   
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator3());  
        Test.startTest();
            String dataId = '735c95b0-d6fb-46d2-8ab6-fe4951c7bfe4'; 
            ContentVersion cv = new ContentVersion(PathOnClient='test');
            System.enqueueJob(new OpswatGetCleanFile_Queue(cv,null,dataId));
        Test.stopTest();
    }

    @isTest 
    public static void testqueueOpswatCode500(){   
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator4());  
        Test.startTest();
            String dataId = '735c95b0-d6fb-46d2-8ab6-fe4951c7bfe4'; 
            ContentVersion cv = new ContentVersion(PathOnClient='test');
            System.enqueueJob(new OpswatGetCleanFile_Queue(cv,null,dataId));
        Test.stopTest();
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
             res.setBody('{"status":200,"result":0,"description":"test","filename":"test file","data_id":"1234","cdr":false,"cdrfile":"test"}');
             res.setStatusCode(401);
             return res;
         }
     } 
    public class MockHttpResponseGenerator4 implements HttpCalloutMock{

        public HTTPResponse respond(HTTPRequest req) {    
            // Create a fake response
             HttpResponse res = new HttpResponse();
             res.setHeader('Content-Type', 'application/json');
             res.setBody('{"status":200,"result":0,"description":"test","filename":"test file","data_id":"1234","cdr":false,"cdrfile":"test"}');
             res.setStatusCode(500);
             return res;
         }
     } 
    
}