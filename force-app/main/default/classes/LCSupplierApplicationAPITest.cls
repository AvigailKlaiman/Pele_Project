@isTest
public with sharing class LCSupplierApplicationAPITest {
    /**
     * Sets up RestContext.request and RestContext.response for Apex REST tests
     */
    private static void setupRestContext(String ip) {
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/supplierApplication/';
        req.httpMethod = 'POST';
        req.remoteAddress = ip;
        RestContext.request = req;
        RestContext.response = new RestResponse();
    }

    private static Id userId;
    private static Id userAdminId;
    private static Id accountId;

    @TestSetup
    static void setup(){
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
        User AdminUser = [SELECT Id FROM User WHERE Profile.Name='System Administrator' AND isActive = true  LIMIT 1];
        userAdminId = AdminUser.Id;
        userId = apiUser.Id;
        accountId = apiUser.Account_Id__c;
        Account acc1 = [SELECT Id, Name FROM Account WHERE Name='TestAccFirst1 TestAccLast1'];
        Settlement__c settl = TestDataFactory.createSettlement('testSettlement');
        Settlement__c sett2 = settl.clone();
        sett2.Name = 'testSettlement2';
        insert new List<Settlement__c>{settl, sett2};

        Supplier_in_Settlement__c supp1 = TestDataFactory.createSupplierInSettlement('testSupp1', accountId, settl.Id, 'IECIL');
        Supplier_in_Settlement__c supp2 = TestDataFactory.createSupplierInSettlement('testSupp2', acc1.Id, sett2.Id, 'DORADS');
        List<Supplier_in_Settlement__c> supList = new List<Supplier_in_Settlement__c>{supp1, supp2};
        insert supList;
        
        Submission_Date__c sd1 = new Submission_Date__c(
            First_date_for_Mobility_Submission__c = Date.today().addDays(-1), 
            Last_date_for_Mobility_Submission__c = Date.today().addDays(1),
            Month_Year__c = Date.today().toStartOfMonth());
        insert sd1;
        
        Supplier_Application__c supplApp = new Supplier_Application__c(
            Request_Type__c = 'Mobility', 
            Supplier__c = acc1.Id,
            Request_Date__c = System.now(), 
            Submission_Date__c = sd1.Id,
            Supplier_in_Settlement__c = supp1.Id,
        	Create_Application_On_Button__c = 'supplApp1');

        Supplier_Application__c supplApp2 = supplApp.clone();
        supplApp2.Request_Type__c = 'End Deal';
        supplApp2.Supplier_in_Settlement__c = supp2.Id;
        supplApp2.Create_Application_On_Button__c = 'supplApp2';
        insert new List<Supplier_Application__c>{supplApp, supplApp2};
        
        Contract__c contr1 = TestDataFactory.createCustomContract('12345678910', supp1.Id);
        Contract__c contr2 = TestDataFactory.createCustomContract('12345678911', supp1.Id);
        Contract__c contr3 = TestDataFactory.createCustomContract('12345678912', supp2.Id);
        contr3.Private__c = false;
        insert new List<Contract__c>{contr1, contr2, contr3};

        Meter__c meter1 = TestDataFactory.createMeter(contr1.Id, 'meter1');
        meter1.MeterSettlementType__c = '171';
        
        Meter__c meter2 = meter1.clone(false, true, false, false);
        meter2.Name = 'meter2';
        meter2.MeterSettlementType__c = '195';
        
        List<Meter__c> meterList = new List<Meter__c>{meter1, meter2};
        insert meterList;
        
        Case cs1 = new Case(
            Comments__c = 'cs1',
            RecordTypeId = mobilityRecordTypeId,
            Status = 'On Hold',
            Supplier_in_Settlement__c = supp1.Id,
            Requested_Mobility_Date__c = Date.today(),
            Update_Date_Check_7_Days_Before_Mobility__c = Date.today().addDays(-7),
            Fictitious_Date_for_Scheduled_Flow__c = Date.today(),
            Deal_Start_Date__c = Date.today().addMonths(2).addDays(-5),
            Customer_Contract__c = contr1.Id);
        
        Case cs2 = cs1.clone();
        cs2.Comments__c = 'cs2';
        cs2.RecordTypeId = endDealRecordTypeId;
        cs2.Supplier_in_Settlement__c = supp2.Id;
        cs2.Deal_Start_Date__c = null;
        cs2.Requested_End_Deal_Date__c = Date.today().addDays(3);
        cs2.Customer_Contract__c = contr2.Id;
        insert new List<Case>{cs1, cs2};
        
        List<Case> caseListAfterInsert = [SELECT Id, Comments__c, Status, Record_Type_Name__c, Requested_End_Deal_Date__c FROM Case WHERE Comments__c = 'cs2'];
        System.debug('##caseListAfterInsert==> ' + caseListAfterInsert);
        
        Request_Per_Meter__c rpm1 = new Request_Per_Meter__c(
            Name = 'rpm1',
            Status__c = 'On Hold',
            Meter__c = meter1.Id,
            Request__c = cs1.Id,
            MeterSettlementType__c = '195');
        
        Request_Per_Meter__c rpm2 = rpm1.clone();
        rpm2.Name = 'rpm2';
        rpm2.Request__c = cs2.Id;
        
        insert new List<Request_Per_Meter__c>{rpm1, rpm2};
        
        List<Request_Per_Meter__c> rpmListAfterInsert = [SELECT Id, Name, Status__c, Request__c, Request__r.Comments__c, Request__r.Requested_End_Deal_Date__c FROM Request_Per_Meter__c WHERE Request__r.Status = 'On Hold' AND Request__r.Record_Type_Name__c = 'End Deal' AND Request__r.Requested_End_Deal_Date__c = THIS_MONTH];
        System.debug('##rpmListAfterInsert==> ' + rpmListAfterInsert);
        
        List<Case> caseListAfterInsert2 = [SELECT Id, Comments__c, Status, Record_Type_Name__c, Requested_End_Deal_Date__c FROM Case WHERE Deal_Start_Date__c = NEXT_N_MONTHS:2];
        System.debug('##caseListAfterInsert2==> ' + caseListAfterInsert);

    }

    @isTest
    public static void LCSupplierApplicationAPITest() {
        makeEdditionalDataForSetup();
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        User apiUser = [SELECT Id FROM User WHERE Id =: userId];
        List<Supplier_Application__c> supplAppList = [SELECT Id, Submission_Date__c, Request_Date__c, Supplier__c, Request_Type__c, Supplier_in_Settlement__c, Create_Application_On_Button__c FROM Supplier_Application__c WHERE Create_Application_On_Button__c = 'supplApp1'];
        Id settlId = [SELECT Id FROM Settlement__c WHERE Name = 'testSettlement'].Id;
        String records = '{"data":[{"Customer":"דנה טסט","CustomerType":"כללי","ID":500988829,"CaseID":"1234","ShortNumber":"600803","StartDate":"01/02/2024","ContactFirstName":"בני","ContactLastName":"יישראל","ContactID":989873328,"ContactCell":"0508553001","ContactEmail":"Avij@noga.com.invalid"}]}"';
        System.debug('records==> ' + records);
        Test.startTest();
        System.runAs(apiUser){
            // Normal flow, empty applicationId
            setupRestContext('165.85.58.10'); // Allowed IP
            String response = LCSupplierApplicationAPI.createCase('IEC', 'mobility', settlId, '', records);
            System.assertNotEquals(null, response, 'Response should not be null');
            LCResponse resp = (LCResponse)JSON.deserialize(response, LCResponse.class);
        }
        Test.stopTest();
    }

    @isTest
    static void testWithApplicationId() {
        makeEdditionalDataForSetup();
        User apiUser = [SELECT Id FROM User WHERE Id =: userId];
        Supplier_Application__c app = [SELECT Id FROM Supplier_Application__c WHERE Create_Application_On_Button__c = 'supplApp1' LIMIT 1];
        Id settlId = [SELECT Id FROM Settlement__c WHERE Name = 'testSettlement'].Id;
        String records = '{"data":[{"Customer":"דנה טסט","CustomerType":"כללי","ID":500988829,"CaseID":"1234"}]}';
        Test.startTest();
        System.runAs(apiUser){
            setupRestContext('165.85.58.10'); // Allowed IP
            // Flow with existing applicationId
            String response = LCSupplierApplicationAPI.createCase('IEC', 'mobility', settlId, app.Id, records);
            System.assertNotEquals(null, response, 'Response should not be null');
            LCResponse resp = (LCResponse)JSON.deserialize(response, LCResponse.class);
        }
        Test.stopTest();
    }

    @isTest
    static void testInvalidRecordsFormat() {
        makeEdditionalDataForSetup();
        User apiUser = [SELECT Id FROM User WHERE Id =: userId];
        Id settlId = [SELECT Id FROM Settlement__c WHERE Name = 'testSettlement'].Id;
        String badRecords = 'not a json';
        Test.startTest();
        System.runAs(apiUser){
            setupRestContext('165.85.58.10'); // Allowed IP
            String response = LCSupplierApplicationAPI.createCase('IEC', 'mobility', settlId, '', badRecords);
        }
        Test.stopTest();
    }

    @isTest
    static void testPrepareApplicationThrowsException() {
        makeEdditionalDataForSetup();
        User apiUser = [SELECT Id FROM User WHERE Id =: userId];
        Id settlId = [SELECT Id FROM Settlement__c WHERE Name = 'testSettlement'].Id;
        String records = '{"data":[{"Customer":"דנה טסט"}]}';
        Test.startTest();
        System.runAs(apiUser){
            setupRestContext('165.85.58.10'); // Allowed IP
            // This should trigger the generic Exception catch block in LCSupplierApplicationAPI
            String response = LCSupplierApplicationAPI.createCase('IEC', 'badType', settlId, '', records);
        }
        Test.stopTest();
    }

    @isTest
    static void testIncorrectSettlementId() {
        makeEdditionalDataForSetup();
        User apiUser = [SELECT Id FROM User WHERE Id =: userId];
        // Use a random/non-existent Id for settlement
        Id badSettlId = 'a0T000000000000AAA';
        String records = '{"data":[{"Customer":"דנה טסט"}]}';
        Test.startTest();
        System.runAs(apiUser){
            setupRestContext('165.85.58.10'); // Allowed IP
            String response = LCSupplierApplicationAPI.createCase('IEC', 'mobility', badSettlId, '', records);
            System.assert(response.contains('false'), 'Should return failure response');
        }
        Test.stopTest();
    }

    @isTest
    static void testTypeOfRequestExceptionHandling() {
        makeEdditionalDataForSetup();
        User apiUser = [SELECT Id FROM User WHERE Id = :userId];
        Id settlId = [SELECT Id FROM Settlement__c WHERE Name = 'testSettlement' LIMIT 1].Id;
        // Minimal valid records JSON
        String records = '{"data":[{"Customer":"דנה טסט"}]}';
        String response;
        Test.startTest();
        System.runAs(apiUser) {
            setupRestContext('165.85.58.10'); // Allowed IP
            // Pass invalid typeOfRequest to trigger the exception
            response = LCSupplierApplicationAPI.createCase('ddd', 'mobility', settlId, '', records);
        }
        Test.stopTest();
        System.debug('Response: ' + response);
        System.assert(response.contains('Request'), 'Should return error response for invalid typeOfRequest');
        System.assert(response.contains('false'), 'Should flag the response as failure');
    }

    @isTest
    static void testFormExceptionHandling() {
        makeEdditionalDataForSetup();
        User userAdmin = [SELECT Id FROM User WHERE Id = :userAdminId];
        Id settlId = [SELECT Id FROM Settlement__c WHERE Name = 'testSettlement' LIMIT 1].Id;
        Profile p = [SELECT Id FROM Profile WHERE Name = 'IEC Minimum' LIMIT 1];
        String records = '{"data":[{"Customer":"דנה טסט"}]}';
        String response;
        Test.startTest();
        System.runAs(userAdmin) {
            User badUser = new User(
                Username = 'no_contact_' + DateTime.now().getTime() + '@test.com.qa',
                Email = 'nocon@test.com.qa',
                LastName = 'NoContact',
                FirstName = 'NoContact',
                Alias = 'nocon',
                ProfileId = p.Id,
                TimeZoneSidKey = 'Asia/Jerusalem',
                LocaleSidKey = 'en_US',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US',
                IsActive = true
            );
            insert badUser;
            System.runAs(badUser) {
                setupRestContext('165.85.58.10'); // Allowed IP
                // This will trigger LCSupplierApplicationFormUtils.obtainUserDetails() to throw LCSupplierApplicationFormException
                response = LCSupplierApplicationAPI.createCase('IEC', 'mobility', settlId, '', records);
            }
        }
        Test.stopTest();
        System.debug('Response: ' + response);
        System.assert(response.contains('false'), 'Should flag the response as failure');
        System.assert(response.contains('יש להתחבר') || response.contains('community'), 'Should return a message about user login');
    }
    @isTest
    static void testGeneralException() {
        makeEdditionalDataForSetup();
        User apiUser = [SELECT Id FROM User WHERE Id =: userId];
        Id settlId = [SELECT Id FROM Settlement__c WHERE Name = 'testSettlement'].Id;
        String records = '{"data":[{"Customer":"דנה טסט"}]}';
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        Test.startTest();
        System.runAs(apiUser){
            setupRestContext('165.85.58.10'); // Allowed IP
            // Simulate exception by passing bad requestType
            String response = LCSupplierApplicationAPI.createCase('IEC', 'badType', settlId, '', records);
        }
        Test.stopTest();
    }

        @isTest
        static void testCreateCaseWithInvalidJSON() {
            makeEdditionalDataForSetup();
            Id settlId = [SELECT Id FROM Settlement__c WHERE Name = 'testSettlement'].Id;
            String invalidRecords = '{"data": null}';
            User apiUser = [SELECT Id FROM User WHERE Id = :userId];

            String response;
            Test.startTest();
            System.runAs(apiUser) {
                setupRestContext('165.85.58.10'); // Allowed IP
                response = LCSupplierApplicationAPI.createCase('IEC', 'mobility', settlId, '', invalidRecords);
            }
            Test.stopTest();

            System.assertNotEquals(null, response, 'Response should not be null');
        // System.assert(response.contains('Invalid records format'), 'Expected JSON parsing error message');
        }
}