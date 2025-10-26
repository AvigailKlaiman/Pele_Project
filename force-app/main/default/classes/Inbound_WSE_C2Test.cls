@isTest
public inherited sharing class Inbound_WSE_C2Test {

    @TestSetup
    static void setup(){
        String envValLabel = TestDataFactory.ENV_VALUE;
        insert new ENV__c(Env_value__c = envValLabel);

        Power_of_Attorney__c powerOfAttorney = new Power_of_Attorney__c();
        powerOfAttorney.Name = 'Test Power of Attorney';
        powerOfAttorney.Id_Wes__c = 'Test12345';
        insert powerOfAttorney;

        ContentVersion cv1 = new ContentVersion();
        cv1.ContentLocation = 'S';
        cv1.VersionData = EncodingUtil.base64Decode('aGVsbG8gdGVzdCBvZiBnYXRlIHNjYW5uZXI=');
        cv1.IsMajorVersion = true;
        cv1.PathOnClient = 'filename.pdf';
        cv1.Title = 'title1';
        cv1.IsNeedToScun__c = false;
        insert cv1;   

        Id cd = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =: cv1.Id].ContentDocumentId;

        ContentDocumentLink conDocLink = new ContentDocumentLink(LinkedEntityId = powerOfAttorney.Id, ContentDocumentId = cd, ShareType = 'I');
        insert conDocLink;
        
    }

    @isTest
    public static void updatePowerOfAttorneyTest() {

        String signatureDate = '23 November 2022 07:19 AM';
        RestRequest request = new RestRequest();
        request.requestUri = 'https://pele--dev.lightning.force.com//services/apexrest/WSE_C2/';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueOf('{"recordID": "Test12345",' +
                                           '"signedDocument": "string",' +
                                           '"validation": [{' +
                                                '"signatures": [{' +
                                                '"signerId": "12345B",' +
                                                '"signerHebName": "אפריים",' +
                                                '"signerEmail": "efraim@mail.com",' +
                                                '"signerName": "Efraim",' +
                                                '"companyId": "12345C",' +
                                                '"companyHebName": "אפריים קומפאני",' +
                                                '"signatureDate": "' + signatureDate + '",' +
                                                '"sigResult": 0}]' +
                                            '}],' +
                                            '"notes": "Bla bla bla bla...",' +
                                            '"docStatus": "01"' + '}'
                                            );
        RestContext.request = request;

        Test.startTest();
        Inbound_WSE_C2_Object.FullResponse resp = Inbound_WSE_C2_Rest.getResponse();
        Test.stopTest();

    }
}