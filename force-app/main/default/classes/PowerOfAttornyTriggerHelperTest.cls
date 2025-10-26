@isTest
global with sharing class PowerOfAttornyTriggerHelperTest {
    @TestSetup
    static void setup(){
        Account acct = TestDataFactory.createAccount('Supplier', 'TestAcc', 'Test');
        acct.ID_BN__c='204614838';
        insert acct; 

        Contact cont = TestDataFactory.createContact(acct.Id,'854698521');
        insert cont;

        Power_of_Attorney__c POA1 = new Power_of_Attorney__c(Status__c= 'Created', name='POA1', Authorized_Contact__c=cont.id, Signature_Type__c='Approved Signature');
        Power_of_Attorney__c POA2 = new Power_of_Attorney__c(Status__c= 'Created', name='POA2', Authorized_Contact__c=cont.id, Signature_Type__c='Approved Signature');
        Power_of_Attorney__c POA3 = new Power_of_Attorney__c(Status__c= 'Created', name='POA3', Authorized_Contact__c=cont.id, Signature_Type__c='Approved Signature');
        insert new List<Power_of_Attorney__c>{POA1,POA2,POA3};
    }

    @isTest
    public static void C3WSEDeletePOATest(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        List<Power_of_Attorney__c> POAList = [Select id, Status__c, name, Authorized_Contact__c, Signature_Type__c, Delete_Document_From_WES__c FROM Power_of_Attorney__c];
        if(POAList.size() > 0){
            for(Power_of_Attorney__c POA : POAList){
                POA.Delete_Document_From_WES__c = true;
            }
            Test.startTest();
            update POAList;
            Test.stopTest();
        }

    }

    global class MockHttpResponseGenerator implements HttpCalloutMock {
    // Implement this interface method
        global HTTPResponse respond(HTTPRequest req) {
            //System.assertEquals('https://example.com/example/test', req.getEndpoint());
            //System.assertEquals('DELETE', req.getMethod());
            
            // Create a fake response
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"example":"test"}');
            res.setStatusCode(200);
            return res;
        }
    }
}