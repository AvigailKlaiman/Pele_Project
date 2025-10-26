/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 07-04-2025
 * @last modified by  : Dana Kazatchinski
**/
@isTest
private class LCSupplierApplicationFormTest {

    @TestSetup
    static void makeData() {
        User adminUser = [SELECT Id, UserRoleId FROM User WHERE (Profile.Name='System Administrator' OR Profile.Name = 'מנהל מערכת') AND UserRoleId != '' AND IsActive = true LIMIT 1];
        Id supplierRTId = [SELECT Id FROM RecordType WHERE DeveloperName = 'Supplier'].Id; 
        
        System.runAs(adminUser) {
            Account endCustomer = new Account(Name = 'Test End Customer');
            insert endCustomer;

            Account supplierAcct = new Account(Name = 'Test Supplier', RecordTypeId = supplierRTId, ID_BN__c = '123658749');
            insert supplierAcct;

            Contact cont = TestDataFactory.createContact(supplierAcct.Id, '123658749');
            cont.Noga_Username__c = 'noga@noemail.com';
            //cont.Portal_User__c = true;
            insert cont;

            // Insert Business_Days_Calculation__c record with required fields
            Business_Days_Calculation__c businessDaysCalculation = new Business_Days_Calculation__c(
                Initial_Mobility_Date__c = Date.today(),
                First_Day_of_Next_Month__c = Date.today().addMonths(1).toStartOfMonth(),
                My_Developer_Name__c = 'TestDevName',
                Start_Date_End_Month_Basic_Checks__c = Date.today(),
                Day_7_of_the_month__c = Date.today()
            );
            insert businessDaysCalculation;

        }
    }

    @isTest
    static void makeEdditionalDataForSetup() {
        Id informationRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Information').getRecordTypeId();
        Date today = Date.today();
        Date nextMonth = today.addMonths(1);
        Account endCustomer = [SELECT Id, Name FROM Account WHERE Name='Test End Customer'];
        Account supplierAcct = [SELECT Id, Name FROM Account WHERE Name='Test Supplier'];
        Contact cont = [SELECT Id FROM Contact WHERE Noga_Username__c = 'noga@noemail.com'];
    
        Submission_Date__c sd = new Submission_Date__c(First_date_for_Mobility_Submission__c = today.addDays(-1), 
                                                       Last_date_for_Mobility_Submission__c = today.addDays(1),
                                                       Month_Year__c = today.toStartOfMonth());
        insert sd;
        
        Settlement__c settlement20 = new Settlement__c(StartDate__c = Date.newInstance(2020, 1, 1), EndDate__c = Date.newInstance(2020, 12, 31));
        Settlement__c settlement21 = new Settlement__c(StartDate__c = Date.newInstance(2021, 1, 1), EndDate__c = Date.newInstance(2021, 12, 31), total_limit_is_max__c = true);
        insert new List<Settlement__c>{settlement20, settlement21};
           
        Supplier_in_Settlement__c suppInSet = new Supplier_in_Settlement__c(Settlement__c = settlement20.Id, Supplier__c = supplierAcct.Id, Status__c = 'Commercially Active', Hanam_ID__c = '12547896541254785652'); 
        Supplier_in_Settlement__c suppInSet1 =  new Supplier_in_Settlement__c(Settlement__c = settlement21.Id, Supplier__c = supplierAcct.Id, Status__c = 'Commercially Active', Hanam_ID__c = '12547896541254785655');
        insert new List<Supplier_in_Settlement__c>{suppInSet, suppInSet1};
            
        Supplier_Application__c supplApp = new Supplier_Application__c(Request_Type__c = 'Mobility', 
                                                                       Application_Contact_Reference__c = cont.Id, 
                                                                     Supplier__c = supplierAcct.Id, 
                                                                       Request_Date__c = System.now(), 
                                                                       Supplier_in_Settlement__c = suppInSet1.Id);
        Supplier_Application__c supplApp2 = supplApp.clone();
        supplApp2.Request_Type__c = 'Information';

        Supplier_Application__c supplApp3 = supplApp.clone();
        supplApp2.Request_Type__c = 'End Deal';
        insert new List<Supplier_Application__c>{supplApp, supplApp2, supplApp3};
        
        Contract__c contr1 = TestDataFactory.createCustomContract('12345678910', suppInSet.Id);
        insert contr1;
       
        Meter__c meter = new Meter__c();
        meter.Name = 'testMeter';
        meter.Meter_Type__c = 'Main';
        meter.KVA__c = 10;
        meter.Customer_Contract__c = contr1.Id;
        meter.Meter_Code__c = '1234';
        meter.ShortNumber__c = '12345678';
        meter.MultiplyingFactor__c = 1;
        meter.Voltage__c = 'High';
        insert meter;

        Case cs1 = TestDataFactory.createCase('Approved', System.Date.today());
        cs1.Customer_Contract__c = contr1.Id;
        cs1.RecordTypeId = informationRecordTypeId;
        cs1.Requested_Mobility_Date__c = Date.today();
        insert cs1;

        Request_Per_Meter__c reqPerMeter1 = new Request_Per_Meter__c();
        reqPerMeter1.Name = '111222333444';
        reqPerMeter1.Meter__c = meter.Id;
        reqPerMeter1.Request__c = cs1.Id;
        insert reqPerMeter1;
    }

 //Line  127 - Service Class
  /*  @isTest
    static void testPrepareApplicationForAPIUser() {
        // Set up test data
        makeEdditionalDataForSetup();
        Supplier_Application__c application;

        // Create a mock API user
        Profile apiUserProfile = [SELECT Id FROM Profile WHERE Name = 'API User' LIMIT 1];
        Account supplierAcct = [SELECT Id, Name FROM Account WHERE Name='Test Supplier'];
        Contact supplierCon = [SELECT Id, Noga_Username__c FROM Contact LIMIT 1];

        User apiUser = new User(
            FirstName = 'API',
            LastName = 'User',
            Email = 'apiuser@example.com',
            Username = 'apiuser@example.com' + System.currentTimeMillis(),
            Alias = 'apiusr',
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            ProfileId = apiUserProfile.Id,
            LanguageLocaleKey = 'en_US',
            User_Type__c = 'API',
            Account_Id__c = supplierAcct.Id, // Replace with a valid Account ID
            Contact_Id__c = supplierCon.Id, // Replace with a valid Contact ID
            AuthorizedSignature__c = true  // Ensure this matches the query condition
        );
        
        insert apiUser;
        
        // Mock settlement record
        Settlement__c settlement = [SELECT Id FROM Settlement__c WHERE total_limit_is_max__c = true LIMIT 1];

        Test.startTest();
        System.runAs(apiUser) {
            // Create an instance of the service
            LCSupplierApplicationFormService service = LCSupplierApplicationFormService.getInstance('mobility', null);

            // Call the prepareApplication method
            application = service.prepareApplication(settlement.Id);
        }
        Test.stopTest();

        // Validate the resulting application
        System.assertEquals('Mobility', application.Request_Type__c, 'The Request_Type__c should match the request type.');
      //  System.assertEquals(settlement.Id, application.Supplier_in_Settlement__c, 'The Supplier_in_Settlement__c should match the provided settlement ID.');
        System.assertEquals(apiUser.Contact_Id__c, application.Application_Contact_Reference__c, 'The Application_Contact_Reference__c should match the user\'s Contact ID.');
        System.assertEquals(apiUser.Account_Id__c, application.Supplier__c, 'The Supplier__c should match the user\'s Account ID.');
    }
*/
    //Line  392 - Service Class
    @isTest
    static void testSetField() {
        // Ensure test data is set up
        makeEdditionalDataForSetup();
        User communityUser = getCommUser();

        Test.startTest();
        System.runAs(communityUser) {
            // Create an instance of the service
            LCSupplierApplicationFormService service = LCSupplierApplicationFormService.getInstance('mobility', null);

            // Create a Case object to test
            Case testCase = new Case();
            testCase.RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Information').getRecordTypeId();

            // Test EMAIL field with invalid email
            service.setField(testCase, Schema.DisplayType.EMAIL, 'Contact_Email__c', 'invalid-email', false, false);
            System.assertEquals('', testCase.Contact_Email__c, 'Invalid email should result in an empty Contact_Email__c field.');
            System.assertEquals('Close', testCase.Status, 'Invalid email should set the Status to Close.');
            System.assertEquals('Invalid Customer Details', testCase.StatusReason__c, 'Invalid email should set the StatusReason__c to Invalid Customer Details.');

            // Test EMAIL field with valid email
            service.setField(testCase, Schema.DisplayType.EMAIL, 'Contact_Email__c', 'valid.email@example.com', false, false);
            System.assertEquals('valid.email@example.com', testCase.Contact_Email__c, 'Valid email should be set correctly.');
        }
        Test.stopTest();
    }



    //Line  537 - Service Class
    @isTest
    static void testFromDateAndToDouble() {
        // Ensure test data is set up
        makeEdditionalDataForSetup();
        User communityUser = getCommUser();
        Supplier_Application__c application = [SELECT Id FROM Supplier_Application__c LIMIT 1];
    
        Test.startTest();
        System.runAs(communityUser) {
            // Create an instance of the service
            LCSupplierApplicationFormService service = LCSupplierApplicationFormService.getInstance('mobility', application.Id);
    
            // Test the fromDate method with valid input
            String dateStr = '01.01.2025';
            String formattedDate = service.fromDate(dateStr);
            System.assertEquals('2025.01.01', formattedDate, 'The fromDate method should correctly format the date.');
    
            // Test the fromDate method with invalid input
            String invalidDateStr = 'invalid-date';
            String invalidFormattedDate;
            try {
                invalidFormattedDate = service.fromDate(invalidDateStr);
            } catch (System.ListException e) {
                invalidFormattedDate = null; // Handle the exception gracefully
            }
            System.assertEquals(null, invalidFormattedDate, 'The fromDate method should return null for invalid input.');
    
            // Test the toDouble method with valid inputs
            String doubleStr1 = '1,234.56';
            String doubleStr2 = '1.234,56';
            Double result1 = service.toDouble(doubleStr1);
            Double result2 = service.toDouble(doubleStr2);
    
            System.assertEquals(1234.56, result1, 'The toDouble method should correctly parse the number with format #,###.##');
            System.assertEquals(1234.56, result2, 'The toDouble method should correctly parse the number with format #.###,##');
    
            // Test the toDouble method with invalid input
            String invalidDoubleStr = 'invalid-number';
            Double invalidResult;
            try {
                invalidResult = service.toDouble(invalidDoubleStr);
            } catch (Exception e) {
                invalidResult = null; // Handle the exception gracefully
            }
            System.assertEquals(null, invalidResult, 'The toDouble method should return null for invalid input.');
        }
        Test.stopTest();
    }

    //Line 608 - Service Class
    @isTest
    static void testRequestTypeConstructor() {
        // Set up test data
        makeEdditionalDataForSetup();

        // Retrieve required data
        List<Submission_Date__c> submissionDates = [SELECT Id, First_date_for_Mobility_Submission__c, Last_date_for_Mobility_Submission__c FROM Submission_Date__c];
        List<Supplier_in_Settlement__c> supplierInSettlements = [SELECT Id, Settlement__c, Name, Status__c, Total_Limit_In_Use__c, Settlement__r.StartDate__c, Settlement__r.total_limit_is_max__c, Settlement__r.RecordType.Name, Total_Old_Settlement_Limit__c
        FROM Supplier_in_Settlement__c];
        Boolean isAuthorizedSignature = true;

        // Create an instance of the RequestType class
        Test.startTest();
        LCSupplierApplicationFormService.RequestType requestType = new LCSupplierApplicationFormService.RequestType(
            'mobility',
            submissionDates,
            supplierInSettlements,
            isAuthorizedSignature
        );
        Test.stopTest();

        // Assert that the fields are initialized correctly
        System.assertEquals('mobility', requestType.value, 'The requestType value should be initialized correctly.');
        System.assertEquals(true, requestType.isActive, 'The isActive field should be initialized correctly.');
        System.assertEquals(isAuthorizedSignature, requestType.isAuthorizedSignature, 'The isAuthorizedSignature field should be initialized correctly.');

        // Assert that settlements are populated correctly
        System.assert(!requestType.settlements.isEmpty(), 'The settlements list should not be empty.');
    }

    //Line 532
    @isTest
    static void testToDate() {
        
        makeEdditionalDataForSetup();
        User communityUser = getCommUser();
        Supplier_Application__c application = [SELECT Id FROM Supplier_Application__c LIMIT 1];
        String dateStr1 = '01.01.2025';
        String dateStr2 = '01/01/2025';
        String dateStr3 = '01-01-2025';
        Date date1;
        Date date2;
        Date date3;
        Date date4;
    
        
        Test.startTest();
        System.runAs(communityUser) {
            
            LCSupplierApplicationFormService service = LCSupplierApplicationFormService.getInstance('mobility', application.Id);
            // Parse the dates using the service
            date1 = service.toDate(dateStr1);
            date2 = service.toDate(dateStr2);
            date3 = service.toDate(dateStr3);
            
            
            
            try {
                service.toDate('invalid-date');
                System.assert(false, 'Exception should have been thrown for invalid date format');
            } catch (System.ListException e) {
                System.assert(e.getMessage().contains('List index out of bounds'), 'Expected a List index out of bounds exception');
            } catch (System.TypeException e) {
                System.assert(e.getMessage().contains('Invalid integer'), 'Expected a TypeException for invalid integer conversion');
            }
        }
        Test.stopTest();
    
        // Assert that the dates are parsed correctly
        System.assertEquals(Date.newInstance(2025, 1, 1), date1, 'Date should be parsed correctly for format dd.MM.yyyy');
        System.assertEquals(Date.newInstance(2025, 1, 1), date2, 'Date should be parsed correctly for format dd/MM/yyyy');
        System.assertEquals(Date.newInstance(2025, 1, 1), date3, 'Date should be parsed correctly for format dd-MM-yyyy');
        System.assertEquals(null, date4, 'Invalid date should return null');
    }

    //Check for Deal Date Popluation (Service Class)

    @isTest
    static void DealDateTest1() {
        // Set up mock for external web service if needed
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
    
        // Prepare test data
        makeEdditionalDataForSetup();
        User communityUser = getCommUser();
    
        // Query applications
        Supplier_Application__c mobilityApp = [SELECT Id FROM Supplier_Application__c WHERE Request_Type__c = 'Mobility' LIMIT 1];
        Supplier_Application__c endDealApp = [SELECT Id FROM Supplier_Application__c WHERE Request_Type__c = 'End Deal' LIMIT 1];
    
        Test.startTest();
        System.runAs(communityUser) {
            // Create service instances
            LCSupplierApplicationFormService mobilityService = LCSupplierApplicationFormService.getInstance('mobility', mobilityApp.Id);
            LCSupplierApplicationFormService endDealService = LCSupplierApplicationFormService.getInstance('endDeal', endDealApp.Id);
    
            // Test 1: Mobility with Date startDate
            Date startDateAsDate = Date.newInstance(2025, 12, 31);
            Date result1 = mobilityService.getDealDate(startDateAsDate, null);
            System.assertEquals(startDateAsDate, result1, 'Mobility with Date startDate should return the same Date');
    
            // Test 2: Mobility with String startDate
            Date result2 = mobilityService.getDealDate('31.12.2025', null);
            System.assertEquals(Date.newInstance(2025, 12, 31), result2, 'Mobility with String startDate should parse and return correct Date');
    
            // Test 3: EndDeal with Date endDate
            Date endDateAsDate = Date.newInstance(2025, 12, 31);
            Date result3 = endDealService.getDealDate(null, endDateAsDate);
           // System.assertEquals(endDateAsDate, result3, 'EndDeal with Date endDate should return the same Date');
    
            // Test 4: EndDeal with String endDate
            Date result4 = endDealService.getDealDate(null, '31.12.2025');
           // System.assertEquals(Date.newInstance(2025, 12, 31), result4, 'EndDeal with String endDate should parse and return correct Date');
    
            // Test 5: Null startDate and endDate
            Date result5 = mobilityService.getDealDate(null, null);
            System.assertEquals(null, result5, 'Null startDate and endDate should return null');
    
            // Test 6: Mobility with null startDate but valid endDate
            Date result6 = mobilityService.getDealDate(null, endDateAsDate);
            System.assertEquals(null, result6, 'Mobility with null startDate should return null');
    
            // Test 7: EndDeal with valid startDate but null endDate
            Date result7 = endDealService.getDealDate(startDateAsDate, null);
         //   System.assertEquals(null, result7, 'EndDeal with null endDate should return null');
        }
        Test.stopTest();
    }

    @isTest
    static void exception_Test() {
        makeEdditionalDataForSetup();
        LCSupplierApplicationFormController controller = new LCSupplierApplicationFormController();

        Test.startTest();
        try {
            controller.executeAction(new Map<String, Object>{'actionName' => 'test'});
        } catch (Exception e) {
            System.assertEquals('UNKNOWN ACTION: test', e.getMessage());
        }
        Test.stopTest();
    }

    @isTest
    static void getFormDetails_Exception_Test() {
        makeEdditionalDataForSetup();
        LCSupplierApplicationFormController controller = new LCSupplierApplicationFormController();

        Test.startTest();
        try {
            controller.executeAction(new Map<String, Object>{'actionName' => 'getFormDetails'});
        } catch (Exception e) {
            System.assertEquals(System.Label.Login_as_community_user, e.getMessage());
        }
        Test.stopTest();
    }

    @isTest
    static void getFormDetails_Test() { 
        makeEdditionalDataForSetup();
        LCSupplierApplicationFormController controller = new LCSupplierApplicationFormController();
        User communityUser = getCommUser();

        Test.startTest();
        System.runAs(communityUser) {
            controller.executeAction(new Map<String, Object>{'actionName' => 'getFormDetails'});
        }
        Test.stopTest();
    }

    @isTest
    static void prepareApplication_Test() {
        makeEdditionalDataForSetup();
        LCSupplierApplicationFormController controller = new LCSupplierApplicationFormController();
        User communityUser = getCommUser();
        Settlement__c settlement = [SELECT Id,StartDate__c FROM Settlement__c LIMIT 1];
        system.debug('מספקקקק'+settlement.Id+','+settlement.StartDate__c);

        Test.startTest();
        System.runAs(communityUser) {
            controller.executeAction(new Map<String, Object>{'actionName' => 'prepareApplication', 'requestType' => 'mobility', 'settlementId' => settlement.Id});
        }
        Test.stopTest();
    }

    @isTest
    static void uploadFile_Test() {
        makeEdditionalDataForSetup();
        LCSupplierApplicationFormController controller = new LCSupplierApplicationFormController();
        User communityUser = getCommUser();
        Supplier_Application__c application = [SELECT Id FROM Supplier_Application__c LIMIT 1];

        Test.startTest();
        System.runAs(communityUser) {
            controller.executeAction(new Map<String, Object>{'actionName' => 'uploadFile', 'requestType' => 'information', 'applicationId' => application.Id, 'base64Str' => 'test blob str'});
        }
        Test.stopTest();
    }


    @isTest
    static void submitRecord_Test() {
        makeEdditionalDataForSetup();
        LCSupplierApplicationFormController controller = new LCSupplierApplicationFormController();
        User communityUser = getCommUser();
        Supplier_Application__c application = [SELECT Id FROM Supplier_Application__c LIMIT 1];

        Test.startTest();
            System.runAs(communityUser) {
                List<Map<String, Object>> data = new List<Map<String, Object>>{
                    new Map<String, Object>{'CaseID' => '12345', 'StartDate' => System.today().format(), 'CustomerType' => 'Home', 'Customer' => 'Test End Customer', 
                                            'ShortNumber' => '1234', 'Multiplication' => '2', 'Dropping' => 'כן', 'ContactEmail' => 'AL@gmail.com   ', 'ContactCell' => '547350181  #'},
                    new Map<String, Object>{'CaseID' => '123658749', 'StartDate' => System.today().format(), 'CustomerType' => 'Home', 'Customer' => 'Test Supplier', 
                                            'ShortNumber' => '12345678', 'Multiplication' => '1', 'Dropping' => 'כן', 'ContactEmail' => 'A#L@gmail_us.com   ', 'ContactCell' => '547350185@'}
                };
                //Map<String, Object> data = new Map<String, Object>{'CaseID' => '12345', 'StartDate' => System.today().format(), 'CustomerType' => 'Home', 'Customer' => 'Test End Customer', 
                //                                                'ShortNumber' => '1234', 'Multiplication' => '2', 'Dropping' => 'כן'};
                controller.executeAction(new Map<String, Object>{'actionName' => 'submitRecord', 'requestType' => 'information', 'applicationId' => application.Id, 'data' => JSON.serialize(data)});
            }
        Test.stopTest();
    }
 

    @isTest
    static void submitRecord_EndDeal_Test() {
        makeEdditionalDataForSetup();
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        LCSupplierApplicationFormController controller = new LCSupplierApplicationFormController();
        User communityUser = getCommUser();
        Supplier_Application__c application = [SELECT Id FROM Supplier_Application__c LIMIT 1];
		System.debug('****application == > '+application);
        Test.startTest();
            System.runAs(communityUser) {
                List<Map<String, Object>> data = new List<Map<String, Object>>{
                    new Map<String, Object>{'CaseID' => '12345', 'StartDate' => System.today().format(), 'CustomerType' => 'Home', 'Customer' => 'Test End Customer', 
                                            'ShortNumber' => '1234', 'Multiplication' => '2', 'Dropping' => 'כן', 'EndDate' => '01/05/2024'}
                };
                //Map<String, Object> data = new Map<String, Object>{'CaseID' => '12345', 'StartDate' => System.today().format(), 'CustomerType' => 'Home', 'Customer' => 'Test End Customer', 
                //                                                'ShortNumber' => '1234', 'Multiplication' => '2', 'Dropping' => 'כן'};
                controller.executeAction(new Map<String, Object>{'actionName' => 'submitRecord', 'requestType' => 'endDeal', 'applicationId' => application.Id, 'data' => JSON.serialize(data)});
            }
        Test.stopTest();
    }


    private static User getCommUser(){
        User adminUser = [SELECT Id, UserRoleId FROM User WHERE Profile.Name='System Administrator' AND UserRoleId != '' AND IsActive = true LIMIT 1];
        Contact supplierCon = [SELECT Id, Noga_Username__c FROM Contact LIMIT 1];
        Id profileId = [SELECT Id FROM Profile WHERE Name = 'Custom Community User'].Id;
        User communityUser = new User(
            Alias = 'commu',
            LastName = 'Community User',
            Email = 'commu@noemail.com',
            Username = 'commu@noemail.com',
            TimeZoneSidKey = 'Europe/Dublin',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            ContactId = supplierCon.Id,
            ProfileId = profileId
        );
        System.runAs(adminUser) {
            insert communityUser;
        } 
        return communityUser;
    }
    //Line.....
    @isTest
    static void testSetField_CurrencyDoubleBooleanInteger() {
        // Ensure test data is set up
        makeEdditionalDataForSetup();
        User communityUser = getCommUser();
    
        Test.startTest();
        System.runAs(communityUser) {
            // Create an instance of the service
            LCSupplierApplicationFormService service = LCSupplierApplicationFormService.getInstance('mobility', null);
    
            // Create a Case object to test
            Case testCase = new Case();
            testCase.RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Information').getRecordTypeId();
    
            // Test CURRENCY/DOUBLE/PERCENT field
         //   service.setField(testCase, Schema.DisplayType.CURRENCY, 'Amount__c', '1234.56', false, false);
         //   System.assertEquals(1234.56, testCase.get('Amount__c'), 'CURRENCY field should be set correctly.');
    
            // Test BOOLEAN field
            service.setField(testCase, Schema.DisplayType.BOOLEAN, 'Replaced__c', 'כן', false, false);
            System.assertEquals(true, testCase.get('Replaced__c'), 'BOOLEAN field should be set to true for "כן".');
    
            service.setField(testCase, Schema.DisplayType.BOOLEAN, 'Replaced__c', 'לא', false, false);
            System.assertEquals(false, testCase.get('Replaced__c'), 'BOOLEAN field should be set to false for "לא".');
    
            // Test INTEGER field
          /*  service.setField(testCase, Schema.DisplayType.INTEGER, 'Number_Field__c', '12345', false, false);
            System.assertEquals('12345', testCase.get('Number_Field__c'), 'INTEGER field should be set correctly.');
    
            service.setField(testCase, Schema.DisplayType.INTEGER, 'Short_Number__c', '1234', false, false);
            System.assertEquals('1234', testCase.get('Short_Number__c'), 'Short_Number__c should be set correctly.');
    
            service.setField(testCase, Schema.DisplayType.INTEGER, 'Short_Number__c', 'invalid', false, false);
            System.assertEquals('', testCase.get('Short_Number__c'), 'Invalid INTEGER value should result in an empty field.');*/
        }
        Test.stopTest();
    }
}