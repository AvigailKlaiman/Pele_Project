@isTest
public with sharing class AuthenticationDetailTest {
    
    @TestSetup
    static void makeData() {
        String envValLabel = TestDataFactory.ENV_VALUE;
        insert new ENV__c(Env_value__c = envValLabel);
        AuthenticationDetail.OAuth oAuthDetails = new AuthenticationDetail.OAuth();
        oAuthDetails.id='320987175';
        oAuthDetails.issued_at = 'Jojojo';
        oAuthDetails.instance_url = 'https://iecom--gefendev.lightning.force.com/';
        oAuthDetails.signature = 'Bearer';
        oAuthDetails.access_token = '12345689';
    }

    @isTest
    public static void authDetailTest(){
        Test.setMock(HttpCalloutMock.class, new AuthenticationDetailMock());   
        Test.startTest();  
            AuthenticationDetail.OAuth oAuthDetail = AuthenticationDetail.authenticationDetail;
        Test.stopTest();
    }
    
}