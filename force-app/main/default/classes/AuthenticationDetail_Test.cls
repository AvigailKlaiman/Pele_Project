@isTest
public class AuthenticationDetail_Test {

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
            AuthenticationDetail.OAuth oAuthDetail = AuthenticationDetail.authenticationDetailNOJWT;
        Test.stopTest();
    }



    @isTest
    static void testGetAccessToken_JWTFlow() {

        Test.startTest();
            // Set the mock response
        Test.setMock(HttpCalloutMock.class, new AuthenticationDetailMock.AuthenticationDetailMock2());

            // Call the method to test
            AuthenticationDetail.OAuth authDetails = AuthenticationDetail.authenticationDetail;

            // Assert the returned values
            System.assertNotEquals(null, authDetails, 'The auth details should not be null');
            System.assertEquals('mockAccessToken', authDetails.access_token, 'The access token should match the mock value');
            System.assertEquals('mockIssuedAt', authDetails.issued_at, 'The issued at value should match the mock value');
            System.assertEquals('mockInstanceUrl', authDetails.instance_url, 'The instance URL should match the mock value');
            System.assertEquals('mockSignature', authDetails.signature, 'The signature should match the mock value');
            System.assertEquals('mockId', authDetails.id, 'The ID should match the mock value');

        Test.stopTest();
    }
}