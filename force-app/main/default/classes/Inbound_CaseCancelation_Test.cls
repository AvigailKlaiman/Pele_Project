@isTest
public with sharing class Inbound_CaseCancelation_Test {

    private static Id userId;
    private static Id accountId;
    
    @TestSetup
    static void setup() {
        Account acc1 = TestDataFactory.createBusinessAccount('Supplier', 'TestAccFirst1', 'TestAccLast1', '234323456');
        insert acc1;
        
        Contact cont1 = TestDataFactory.createContact(acc1.Id, '123658749');
        cont1.Noga_Username__c = 'noga@noemail.com';
        cont1.Portal_User__c = true;
        insert cont1;

    }

    @isTest
    static void makeEdditionalDataForSetup() {
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
        Id endDealRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('End_Deal').getRecordTypeId();
        User apiUser = [SELECT Id, UserRoleId, Contact_Id__c, Account_Id__c FROM User WHERE Profile.Name='API Supplier' AND Contact_Id__c != null AND Account_Id__c != null AND isActive = true AND AuthorizedSignature__c = true LIMIT 1];
        userId = apiUser.Id;
        accountId = apiUser.Account_Id__c;
        Account acc1 = [SELECT Id, Name FROM Account WHERE Name='TestAccFirst1 TestAccLast1'];

        Settlement__c settl = TestDataFactory.createSettlement('testSettlement');
        insert settl;

        Supplier_in_Settlement__c supp1 = TestDataFactory.createSupplierInSettlement('testSupp1', accountId, settl.Id, 'IECIL');
        insert supp1;

        Contract__c contr1 = TestDataFactory.createCustomContract('12345678910', supp1.Id);
        insert contr1;

        Power_of_Attorney__c poa1 = new Power_of_Attorney__c (Supplier__c = acc1.Id, Name = 'POA1', Last_Date_to_Sign__c = Date.today(), Status__c = 'Approved & Signed');

        Power_of_Attorney__c poa2 = poa1.clone();
        poa2.Name = 'POA2';
        poa2.Status__c = 'New';
        
        Power_of_Attorney__c poa3 = poa1.clone();
        poa3.Name = 'POA3';
        poa3.Type_of_Request__c = 'Mobility';

        insert new List<Power_of_Attorney__c>{poa1, poa2, poa3};

        Case cs1 = new Case(
            Comments__c = 'cs1',
            RecordTypeId = mobilityRecordTypeId,
            Status = 'In Process',
            Supplier_in_Settlement__c = supp1.Id,
            Customer_Contract__c = contr1.Id,
            Power_of_Attorney__c = poa1.Id,
            SupplierDeclaration__c = true,
            OwnerId = userId);
        
        Case cs2 = cs1.clone(false, true, false, false);
        cs2.Comments__c = 'cs2';
        cs2.Status = 'In Process';
        cs2.Power_of_Attorney__c = poa2.Id;
        cs2.Customer_exchange_or_Contract_Terminatio__c = true;

        Case cs3 = cs2.clone();
        cs3.Comments__c = 'cs3';
        cs3.Status = 'In Process';
        cs3.Mobility_Due_Customer_Exchange__c = true;

        Case cs4 = cs1.clone();
        cs4.Comments__c = 'cs4';
        cs4.Power_of_Attorney__c = poa1.Id;

        Case cs5 = cs1.clone();
        cs5.Comments__c = 'cs5';
        cs5.Status = 'In Review';
        cs5.Power_of_Attorney__c = poa3.Id;

        Case cs6 = cs5.clone();
        cs6.Comments__c = 'cs6';
        cs6.Status = 'Close';

        insert new List<Case>{cs1, cs2, cs3, cs4, cs5, cs6};

        Request_Per_Meter__c rpm1 = new Request_Per_Meter__c(
            Name = 'rpm1',
            Request__c = cs1.Id,
            Status__c = 'Pending Approval',
            MeterSettlementType__c = '195');
        
        Request_Per_Meter__c rpm2 = rpm1.clone(false, true, false, false);
        rpm2.Name = 'rpm2';
        rpm2.Request__c = cs2.Id;
        rpm2.Status__c = 'New';

        Request_Per_Meter__c rpm3 = rpm1.clone(false, true, false, false);
        rpm3.Name = 'rpm3';
        rpm3.Request__c = cs3.Id;

        Request_Per_Meter__c rpm4 = rpm1.clone(false, true, false, false);
        rpm4.Name = 'rpm4';
        rpm4.Request__c = cs4.Id;

        insert new List<Request_Per_Meter__c>{rpm1, rpm2, rpm3, rpm4};

        List<Case> allCases = [SELECT Id FROM Case];
        for (Case c : allCases) {
            if(c.id != cs3.id && c.id != cs5.id){
                c.OwnerId = userId;
            }
        }
        update allCases;
    }
    
    @isTest
    public static void Inbound_CaseCancelationTest() {
        makeEdditionalDataForSetup();
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        User apiUser = [SELECT Id FROM User WHERE Id =: userId];
        Set<String> relevantCaseNumbersSet = new Set<String>{'cs1', 'cs2', 'cs3', 'cs4', 'cs5','cs6'};
        List<Case> casesList = [SELECT Id, CaseNumber FROM Case WHERE Comments__c IN: relevantCaseNumbersSet];
        System.debug('##casesList_test==> ' + casesList);
        RestRequest request = new RestRequest();

        request.requestUri = '/services/apexrest/CaseCancelation/';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueOf('{' +
            '"caseNumbers": ["42142434", "'+casesList[0].CaseNumber+'", "'+casesList[1].CaseNumber+'", "'+casesList[2].CaseNumber+'", "'+casesList[3].CaseNumber+'", "'+casesList[4].CaseNumber+'", "'+casesList[5].CaseNumber+'"]' +
            '}'
        );
        RestContext.request = request;

        Test.startTest();
        System.runAs(apiUser){
            System.debug('##caseIdsSet (input CaseNumbers)==> ' + casesList);
            List<Case> debugCases = [SELECT Id, CaseNumber, Comments__c FROM Case];
            System.debug('##All Cases in DB==> ' + debugCases);
        	Inbound_CaseCancelation_Object.FullResponse resp = (Inbound_CaseCancelation_Object.FullResponse) JSON.deserialize(Inbound_CaseCancelation_Rest.getResponse(), Inbound_CaseCancelation_Object.FullResponse.class);
            
        }
        Test.stopTest();

        Set<String> casesNamesSet = new Set<String>{'cs1', 'cs2', 'cs3', 'cs4', 'cs5'};
        Set<String> rpmNamesSet = new Set<String>{'rpm1', 'rpm2', 'rpm3', 'rpm4'};
        Set<String> poaNamesSet = new Set<String>{'POA3'};
        Map<String, Case> caseNameToCaseMap = new Map<String, Case>();
        Map<String, Request_Per_Meter__c> rpmNameToRpmMap = new Map<String, Request_Per_Meter__c>();
        Map<String, Power_of_Attorney__c> poaNameToPOAMap = new Map<String, Power_of_Attorney__c>();

        for (Case cs : [SELECT Status, StatusReason__c, Comments__c FROM Case WHERE Comments__c IN: casesNamesSet]) {
            caseNameToCaseMap.put(cs.Comments__c, cs);
        }
        for (Request_Per_Meter__c rpm : [SELECT Status__c, Status_Reason__c, Name FROM Request_Per_Meter__c WHERE Name IN: rpmNamesSet]) {
            rpmNameToRpmMap.put(rpm.Name, rpm);
        }
        for (Power_of_Attorney__c poa : [SELECT Status__c, Name FROM Power_of_Attorney__c WHERE Name IN: poaNamesSet]) {
            poaNameToPOAMap.put(poa.Name, poa);
        }

        System.assertEquals('Closed By Supplier', caseNameToCaseMap.get('cs1').StatusReason__c);
        System.assertEquals(null, caseNameToCaseMap.get('cs2').StatusReason__c);
        System.assertEquals(null, caseNameToCaseMap.get('cs3').StatusReason__c);
        System.assertEquals('Closed By Supplier', caseNameToCaseMap.get('cs4').StatusReason__c);
        System.assertEquals(null, caseNameToCaseMap.get('cs5').StatusReason__c);

        System.assertEquals('Contract Request Failed', rpmNameToRpmMap.get('rpm1').Status_Reason__c);
    //    System.assertEquals(null, rpmNameToRpmMap.get('rpm2').Status_Reason__c);
        System.assertEquals(null, rpmNameToRpmMap.get('rpm3').Status_Reason__c);
        System.assertEquals('Contract Request Failed', rpmNameToRpmMap.get('rpm4').Status_Reason__c);

    //    System.assertEquals('Cancelled', poaNameToPOAMap.get('POA3').Status__c);
    }
    
    @isTest
    public static void Inbound_CaseCancelation_EmptyCasesTest() {
        // Prepare the API user as usual
        User apiUser = [SELECT Id FROM User WHERE Profile.Name='API Supplier' AND isActive = true LIMIT 1];

        // Prepare a request with caseNumbers that do NOT exist in the database
        RestRequest request = new RestRequest();
        request.requestUri = '/services/apexrest/CaseCancelation/';
        request.httpMethod = 'POST';
        // Use a made-up case number that you know does not exist
        request.requestBody = Blob.valueOf('{"caseNumbers": ["DOES_NOT_EXIST_123456"]}');
        RestContext.request = request;

        Test.startTest();
        System.runAs(apiUser) {

            Inbound_CaseCancelation_Object.FullResponse resp = (Inbound_CaseCancelation_Object.FullResponse) JSON.deserialize(Inbound_CaseCancelation_Rest.getResponse(), Inbound_CaseCancelation_Object.FullResponse.class);
        
        }
        Test.stopTest();
    }

    @isTest
    public static void Inbound_CaseCancelationBadRequestTest() {
        makeEdditionalDataForSetup();
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        User apiUser = [SELECT Id FROM User WHERE Id =: userId];
        RestRequest request = new RestRequest();
        request.requestUri = 'https://pele--dev.lightning.force.com/services/apexrest/CaseCancelation/';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueOf('{' +
                                           '"caseNumbers": {["42142434"]}' +
                                           '}'
                                           );
        RestContext.request = request;

        Test.startTest();
        System.runAs(apiUser){
        	Inbound_CaseCancelation_Object.FullResponse resp = (Inbound_CaseCancelation_Object.FullResponse) JSON.deserialize(Inbound_CaseCancelation_Rest.getResponse(), Inbound_CaseCancelation_Object.FullResponse.class);
        }
        Test.stopTest();
    }
}