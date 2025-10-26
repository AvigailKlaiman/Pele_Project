@isTest 

public with sharing class RelatedFiles_LWC_CtrlTest {

    @TestSetup
    static void makeData(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator()); 
        insert new ENV__c(Env_value__c = 'PROD');

        Account acct = TestDataFactory.createAccount('Supplier', 'TestAcc1', 'Test1');
        acct.ID_BN__c = '999105133';
        insert acct;

        Contact supplierCon = TestDataFactory.createContact(acct.Id, '999105133');
        insert supplierCon;
        
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Penguins',
            PathOnClient = 'Penguins.jpg',
            VersionData = Blob.valueOf('Test Content'),
            IsMajorVersion = true
        );
        insert contentVersion;   
        
        List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId 
                                           FROM ContentDocument];

        ContentDocumentLink cdl = New ContentDocumentLink();
        cdl.LinkedEntityId = acct.Id;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.shareType = 'V';
        insert cdl;

        ContentDocumentLink cdl2 = New ContentDocumentLink();
        cdl2.LinkedEntityId = supplierCon.id;
        cdl2.ContentDocumentId = documents[0].Id;
        cdl2.shareType = 'V';
        insert cdl2;
    }


    @isTest 
    private static void getContentDetailsTest(){
        Account acct = [SELECT Id FROM Account LIMIT 1];
        Contact supplierCon = [SELECT Id FROM Contact LIMIT 1];
        String result = '';

        Test.startTest();
            result = RelatedFiles_LWC_Ctrl.getContentDetails(acct.Id, true, 'Contact', 'AccountId', true); 
        Test.stopTest();
    }
    
    
    @isTest 
    private static void deleteContentDocumentTest(){
        List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId 
                                           FROM ContentDocument];

        Test.startTest();
            RelatedFiles_LWC_Ctrl.deleteContentDocument(documents[0].Id); 
        Test.stopTest();

        List<ContentDocument> contentDocumentList = [SELECT Id FROM ContentDocument WHERE Id =: documents[0].Id];
        System.assertEquals(contentDocumentList.size(), 0);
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