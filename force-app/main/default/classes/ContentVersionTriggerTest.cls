@isTest
public with sharing class ContentVersionTriggerTest {

    @TestSetup
    static void setup(){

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
    static void cvCreateFilePOfAttTest(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());  
        ContentVersion cv1 = new ContentVersion();
        cv1.ContentLocation = 'S';
        cv1.VersionData = EncodingUtil.base64Decode('aGVsbG8gdGVzdCBvZiBnYXRlIHNjYW5uZXI=');
        cv1.PathOnClient = 'filename.pdf';
        cv1.Title = 'title';
        cv1.IsNeedToScun__c = true;
        insert cv1;     

        Power_of_Attorney__c pofatt = [SELECT Id FROM Power_of_Attorney__c LIMIT 1];
        Id contDocId = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Title = 'title' LIMIT 1].ContentDocumentId;
        ContentDocumentLink cDocLink = new ContentDocumentLink();
        cDocLink.ContentDocumentId = contDocId;
        cDocLink.LinkedEntityId = pofatt.Id;                
        cDocLink.ShareType = 'I';
        cDocLink.Visibility = 'AllUsers';
        insert cDocLink;

        ContentVersion cv2 = new ContentVersion();
        cv2.ContentLocation = 'S';
        cv2.ContentDocumentId = contDocId;
        cv2.VersionData = EncodingUtil.base64Decode('aGVsbG8gdGVzdCBvZiBnYXRlIHNjYW5uZXI=');
        cv2.PathOnClient = 'filename.pdf';
        cv2.Title = 'title';

        Test.startTest();
            try{
                insert cv2;
            } catch(Exception e){
                System.assert(e.getMessage() != '');
            }        
            List<ContentVersion> cvListnEW = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Title = 'title'];
            System.assert(cvListnEW.size() == 2);
        Test.stopTest();  
    }

    @isTest
    static void cvCreateFileTest(){

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());  
        List<ContentVersion> cvList = new List<ContentVersion>();
        ContentVersion cv1 = new ContentVersion();
        cv1.ContentLocation = 'S';
        cv1.VersionData = EncodingUtil.base64Decode('aGVsbG8gdGVzdCBvZiBnYXRlIHNjYW5uZXI=');
        cv1.PathOnClient = 'filename.pdf';
        cv1.Title = 'title';

        Test.startTest();
            insert cv1;
            cvList.add(cv1);        
            List<ContentVersion> cvListnEW = [SELECT Id,Security_Check_Status__c, ContentDocumentId FROM ContentVersion WHERE Title = 'title'];
            ContentVersionTriggerHelper.updateFileName(cvListnEW);
            System.assert(cvListnEW.size() == 1);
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
}