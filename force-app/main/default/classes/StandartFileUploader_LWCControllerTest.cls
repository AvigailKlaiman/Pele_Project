@isTest
public with sharing class StandartFileUploader_LWCControllerTest {


	@TestSetup
    public static void makeData(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator()); 
        insert new ENV__c(Env_value__c = 'PROD');

        Account supplierAcct = TestDataFactory.createAccount('Supplier', 'TestAcc', 'Test');
        supplierAcct.ID_BN__c = '515654785';
        insert supplierAcct;

        List<ContentVersion> cvList = new List<ContentVersion>();
        for (Integer i = 0; i < 10; i++){
            ContentVersion contentVersion = new ContentVersion();
         	contentVersion.Title = 'TestData';
            contentVersion.PathOnClient = 'TestData.jpg';
            contentVersion.VersionData = Blob.valueOf('Test Data');
            cvList.add(contentVersion);
        }
        insert cvList;  

        ContentDocumentLink contentlink=new ContentDocumentLink();
        contentlink.LinkedEntityId = supplierAcct.id;
        contentlink.contentdocumentid = [SELECT Contentdocumentid FROM Contentversion WHERE id =: cvList[0].id].contentdocumentid;
        contentlink.ShareType = 'I';
        contentlink.Visibility = 'AllUsers';         
        insert contentlink;
    }
    
    @isTest
    public static void doTest(){        
        List<Object> cdList = new List<Object>();
        for (contentversion cv: [SELECT Id, contentdocumentid FROM contentversion]){
            cdList.add(cv.contentdocumentid);
        }
        
        Test.startTest();
            String result = StandartFileUploader_LWCController.updateFilesNames(cdList, 'DifferentTestName');
            System.assertEquals('SUCCESS', result);            
            System.assertNotEquals(NULL, StandartFileUploader_LWCController.searchFile([SELECT Id FROM Account][0].Id));
            result = StandartFileUploader_LWCController.removeContentDocument(cdList);
            System.assertEquals('SUCCESS', result);
        Test.stopTest();
    }

    @isTest
    public static void checkIfIsInFileUploadTest(){

        Account acc = [SELECT Id FROM Account];
        Boolean isExist = StandartFileUploader_LWCController.checkIfIsInFileUpload(acc.Id);
        System.assertEquals(true, isExist);
    }

    public class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {    
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"access_token":"8UT28QKGORMivFqne-6PMRLdTYk3AS0mcxdVwRJEwYsTjwZjqGopk1TRzGX7vHSZpFNFL3HOmX3RKZrQkBap3b16j-XVkwArdDbhusArOBGzYsD1cpA8B87N_RedJrd9btvq2i22cAjPvyJLSVMc297U0V9YZ9rJ3tM429G8mglnsUNUVJJi_nnTJAN6-H038B4Y1aQeRQZVdU72Nr942eYZ3fXv1HXfxwYUZgWyYO5juVaVnoq_ZJHcrFGXfNp5LVrNlnEibHhJ2RGeD-MYKhyVjfkTrATGQhYY--OVCOemUyWKTlwgwBFjgzfpQfOq79raEglOTgEF3Qx78RY2-nBNvgOTRMET4B2fT17Q8EN4UCQLxGZTGq1ACN5j2B3YKT7isjzwAgysloYGJsL4j4D8dCGKgWBO0rTXwx7MfkNsX5TjAYRNCip5vTSRXeSBqhjM_TtwbKCA0HexikSz-XryZT7pKGYhjfRCXtWudd7OUjFYoDRfKTiAhjNk5yJj","token_type":"bearer","expires_in":86400,".issued":"Thu, 25 Jun 2015 12:56:23 GMT",".expires":"Fri, 26 Jun 2015 12:56:23 GMT"}');
            res.setStatusCode(200);
            return res;
        }
    }
}