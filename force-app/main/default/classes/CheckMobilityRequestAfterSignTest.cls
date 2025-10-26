/*
    Task:R-02681
    Last Modified By: Avigail Klaiman
    Last Modified Date: 06/07/2025
    Created By: Gal Zuck
*/
@isTest
public with sharing class CheckMobilityRequestAfterSignTest {

    @TestSetup
    static void Setup(){
        Id businessContactRTId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Business_Customer_Contact').getRecordTypeId();
        Id contPrivateRTId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Private_Customer_Contact').getRecordTypeId();

        Account acct = TestDataFactory.createAccount('Supplier', 'TestAcc', 'Test');
        acct.ID_BN__c = '335254686';
        insert acct;
        
        Account customer = TestDataFactory.createAccount('Private', 'TestCustomer', 'TestLastName');
        customer.ID_BN__c = '225254549';
        insert customer;
        system.debug('***customer => '+ customer);
        
        Contact contact = TestDataFactory.createContact(acct.Id, '234345197');
        contact.RecordTypeId = businessContactRTId;
        contact.FirstName = 'contFirst';
        contact.LastName = 'contLast';
        contact.Email = 'contTest@testmail.com';
        contact.MobilePhone = '0547421178';
        // contact.Noga_Username__c = 'noga1@noemail.com';
        // contact.Portal_User__c = true;
        insert contact;
    }

    @isTest
    static void makeEdditionalDataForSetup() {
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
        Id caseInformationRTId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Information').getRecordTypeId();
        Id caseEndDealRTId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('End_Deal').getRecordTypeId();
        Account acct = [SELECT Id, Name, ID_BN__c FROM Account WHERE Name='TestAcc Test'];
        Account customer = [SELECT Id, Name, ID_BN__c FROM Account WHERE Name='TestCustomer TestLastName'];
        Contact contact = [SELECT Id, Name, ID__c FROM Contact WHERE FirstName='contFirst'];

        Contract__c customerContract = new Contract__c();
        customerContract.Name = 'RYFH-34521';
        customerContract.Status__c = 'Active';
        customerContract.Customer__c = customer.Id;
        
        Contract__c customerContract2 = new Contract__c();
        customerContract2.Name = 'Contract2';
        customerContract2.Status__c = 'Active';
        customerContract2.Customer__c = customer.Id;
        
        Contract__c customerContract3 = customerContract2.clone();
        customerContract3.Name = 'Contract3';
        
        insert new List<Contract__c>{customerContract, customerContract2, customerContract3};
        System.debug('###customerContract==> ' + customerContract);
        
        Power_of_Attorney__c poa1 = new Power_of_Attorney__c (Supplier__c = acct.Id, Name = 'POA1', Status__c = 'Approved & Signed', Last_Date_to_Sign__c = Date.today().addDays(1));

        Power_of_Attorney__c poa2 = poa1.clone();
        poa2.Name = 'POA2';
        poa2.Signature_Date__c = System.now();
        
        Power_of_Attorney__c poa3 = poa1.clone();
        poa3.Name = 'POA3';
        poa3.Type_of_Request__c = 'Mobility';
        poa3.Signature_Date__c = System.now().addDays(-1);
        
        Power_of_Attorney__c poa4 = poa3.clone();
        poa4.Name = 'POA4';
        poa4.Signature_Date__c = System.now().addDays(-2);
        
        Power_of_Attorney__c poa5 = poa4.clone();
        poa5.Name = 'POA5';

        insert new List<Power_of_Attorney__c>{poa1, poa2, poa3, poa4, poa5};

        Meter__c meter1 = TestDataFactory.createMeter(customerContract.Id, 'meter1');
        meter1.MeterSettlementType__c = '171';
        
        Meter__c meter2 = meter1.clone(false, true, false, false);
        meter2.Name = 'meter2';
        meter2.MeterSettlementType__c = '195';
        meter2.MeterReadType__c = '2';
        
        Meter__c meter3 = meter1.clone(false, true, false, false);
        meter3.Name = 'meter3';
        meter3.MeterReadType__c = '3';
        
        Meter__c meter4 = meter1.clone(false, true, false, false);
        meter4.Name = 'meter4';
        meter4.Meter_Type__c = 'Main';
        meter4.Status__c = 'Not Valid- Remote Reading Removed';

        insert new List<Meter__c>{meter1, meter2, meter3, meter4};

        Case cs1 = TestDataFactory.createCase('In Process', Date.today());
        cs1.Comments__c = 'cs1';
        cs1.Contact_Email__c = 'dif12234@mail.com';
        cs1.Customer_Contract__c = customerContract.Id;
        cs1.RecordTypeId = mobilityRecordTypeId;
        cs1.StatusReason__c = 'In POA process';
        cs1.Consumer_Type__c = 'Home';
        cs1.Power_of_Attorney__c = poa1.Id;
        cs1.Mobility_Sign_Check__c = null;
        //cs1.CaseApprovalDate__c = Date.today();
        cs1.MinimumApprovalDealDate__c = Date.today().addDays(1);
        cs1.Deal_Start_Date__c = Date.today().addDays(-2);
        
        Case cs2 = cs1.clone();
        cs2.Comments__c = 'cs2';
        cs2.Power_of_Attorney__c = poa4.Id;
        cs2.Customer_Contract__c = customerContract2.Id;
        cs2.Mobility_Sign_Check__c = 'Win';
        cs2.Deal_Start_Date__c = Date.today().addDays(30);
        cs2.Mobility_Due_Customer_Exchange__c = true;

        Case cs3 = cs2.clone();
        cs3.Comments__c = 'cs3';
        cs3.Power_of_Attorney__c = poa5.Id;
        cs3.Mobility_Sign_Check__c = 'Win';

        Case cs4 = cs2.clone();
        cs4.Comments__c = 'cs4';
        cs4.Contact_Id__c = '234345197';
        cs4.Contact_Email__c = null;
        cs4.AccountId = acct.Id;
        cs4.ContactId = contact.Id;
        cs4.Customer_Contract__c = customerContract3.Id;
        cs4.Identification_Number__c = customer.ID_BN__c;
        cs4.Power_of_Attorney__c = poa3.Id;
        //cs4.Mobility_Sign_Check__c = 'Lose';
        
        Case cs5 = cs4.clone();
        cs5.Comments__c = 'cs5';
        cs5.Power_of_Attorney__c = poa2.Id;
        //cs5.Mobility_Sign_Check__c = 'Win';
        
        insert new List<Case>{cs1, cs2, cs3, cs4, cs5};

        Request_Per_Meter__c rpm1 = new Request_Per_Meter__c(
            Name = 'rpm1',
            Meter__c = meter1.Id,
            Request__c = cs1.Id,
            Status__c = 'Pending Approval',
            MeterSettlementType__c = '195');
        
        Request_Per_Meter__c rpm2 = rpm1.clone(false, true, false, false);
        rpm2.Name = 'rpm2';
        rpm2.MeterSettlementType__c = '195';
        rpm2.Request__c = cs4.Id;
        rpm2.Status__c = 'New';
        
        Request_Per_Meter__c rpm3 = rpm2.clone(false, true, false, false);
        rpm3.Name = 'rpm3';
        rpm3.Meter__c = meter2.Id;
        rpm3.Request__c = cs2.Id;
        rpm3.Status__c = 'In Process';
        
        Request_Per_Meter__c rpm4 = rpm2.clone(false, true, false, false);
        rpm4.Name = 'rpm4';
        rpm4.Meter__c = meter3.Id;
        rpm4.Request__c = cs3.Id;
        rpm4.MeterSettlementType__c = '';

        insert new List<Request_Per_Meter__c>{rpm1, rpm2, rpm3, rpm4};
    }
    //Test for fastMobilityOnOff == On, one case under contract and cs.POA_Sign_Date__c == cs.Customer_Contract__r.POASignatureDateTime__c
    @isTest
    public static void CheckMobilityRequestAfterSignLabelOnTest1() {
        Date DealDate;
        makeEdditionalDataForSetup();
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        Contract__c contr1 = [SELECT Id, POASignatureDateTime__c FROM Contract__c WHERE Name = 'RYFH-34521'];
        contr1.POASignatureDateTime__c = System.now();
        Power_of_Attorney__c poa1 = [SELECT Id, Signature_Date__c FROM Power_of_Attorney__c WHERE Name = 'POA1'];
        poa1.Signature_Date__c = System.now();
        Case cs1 = [SELECT Id, Comments__c, Mobility_Due_Customer_Exchange__c FROM Case WHERE Comments__c = 'cs1' LIMIT 1];
        Request_Per_Meter__c rpm1 = [SELECT Id, Status__c FROM Request_Per_Meter__c WHERE Name = 'rpm1' LIMIT 1];
        rpm1.Status__c = 'In Process';
        update rpm1;  
        CheckMobilityRequestAfterSign.FLowInput flowInput = new CheckMobilityRequestAfterSign.FLowInput();
        flowInput.caseId = cs1.Id;

        Test.startTest();
        update contr1;
        update poa1;
        CheckMobilityRequestAfterSign.getFlowInputAndEnqueueJob(new List<CheckMobilityRequestAfterSign.FLowInput>{flowInput});
        Test.stopTest();
        
        Set<String> casesNamesSet = new Set<String>{'cs1'};
        Set<String> rpmNamesSet = new Set<String>{'rpm1'};
        Map<String, Case> caseNameToCaseMap = new Map<String, Case>();
        Map<String, Request_Per_Meter__c> rpmNameToRpmMap = new Map<String, Request_Per_Meter__c>();
        
        for (Case cs : [SELECT Status, CaseNumber, StatusReason__c, Comments__c, Mobility_Sign_Check__c, POA_Sign_Date__c, Deal_Start_Date__c, MinimumApprovalDealDate__c  
                        FROM Case 
                        WHERE Comments__c IN: casesNamesSet]) {
            caseNameToCaseMap.put(cs.Comments__c, cs);
        }
        for (Request_Per_Meter__c rpm : [SELECT Status__c, Status_Reason__c, Name 
                                         FROM Request_Per_Meter__c 
                                         WHERE Name IN: rpmNamesSet]) {
            rpmNameToRpmMap.put(rpm.Name, rpm);
        }
        DealDate = Date.newInstance(caseNameToCaseMap.get('cs1').MinimumApprovalDealDate__c.year(), caseNameToCaseMap.get('cs1').MinimumApprovalDealDate__c.month() + 1, 1);
        System.assertEquals(DealDate, caseNameToCaseMap.get('cs1').Deal_Start_Date__c);
        System.debug('###caseNameToCaseMapTest1==> ' + caseNameToCaseMap);
        System.assertEquals('In Process', caseNameToCaseMap.get('cs1').Status, 'Case status should be In Process');
        System.assertEquals('After Approved Power of Attorney', caseNameToCaseMap.get('cs1').StatusReason__c, 'Case status reason should be After Approved Power of Attorney');
        System.assertEquals('Win', caseNameToCaseMap.get('cs1').Mobility_Sign_Check__c, 'Case should be marked as Win');
        System.assertEquals('In Process', rpmNameToRpmMap.get('rpm1').Status__c, 'RPM status should remain In Process');
        System.assertEquals('After Approved Power of Attorney', rpmNameToRpmMap.get('rpm1').Status_Reason__c, 'RPM status reason should be After Approved Power of Attorney');
    }

    //Test for fastMobilityOnOff == On, one case under contract and cs.POA_Sign_Date__c < cs.Customer_Contract__r.POASignatureDateTime__c
    @isTest
    public static void CheckMobilityRequestAfterSignLabelOnTest2() {
        makeEdditionalDataForSetup();
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        Contract__c contr1 = [SELECT Id, POASignatureDateTime__c FROM Contract__c WHERE Name = 'RYFH-34521'];
        contr1.POASignatureDateTime__c = System.now();
        Power_of_Attorney__c poa1 = [SELECT Id, Signature_Date__c FROM Power_of_Attorney__c WHERE Name = 'POA1'];
        poa1.Signature_Date__c = System.now().addDays(-1);
        Case cs1 = [SELECT Id, Comments__c FROM Case WHERE Comments__c = 'cs1' LIMIT 1];
            
        CheckMobilityRequestAfterSign.FLowInput flowInput = new CheckMobilityRequestAfterSign.FLowInput();
        flowInput.caseId = cs1.Id;

        Test.startTest();
        update contr1;
        update poa1;
        CheckMobilityRequestAfterSign.getFlowInputAndEnqueueJob(new List<CheckMobilityRequestAfterSign.FLowInput>{flowInput});
        Test.stopTest();
        
        Set<String> casesNamesSet = new Set<String>{'cs1'};
        Map<String, Case> caseNameToCaseMap = new Map<String, Case>();
        
        for (Case cs : [SELECT Status, CaseNumber, StatusReason__c, Comments__c, Mobility_Sign_Check__c, POA_Sign_Date__c FROM Case WHERE Comments__c IN: casesNamesSet]) {
            caseNameToCaseMap.put(cs.Comments__c, cs);
        }
        System.debug('###caseNameToCaseMapTest2==> ' + caseNameToCaseMap);
        System.assertEquals('Lose', caseNameToCaseMap.get('cs1').Mobility_Sign_Check__c);
        System.assertEquals('Later POA Was Signed to Another Supplier', caseNameToCaseMap.get('cs1').StatusReason__c);
    }

    //Test for fastMobilityOnOff == On, one case under contract and cs.POA_Sign_Date__c > cs.Customer_Contract__r.POASignatureDateTime__c
    @isTest
    public static void CheckMobilityRequestAfterSignLabelOnTest3() {
        makeEdditionalDataForSetup();
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        Contract__c contr1 = [SELECT Id, POASignatureDateTime__c FROM Contract__c WHERE Name = 'RYFH-34521'];
        contr1.POASignatureDateTime__c = System.now();
        Power_of_Attorney__c poa1 = [SELECT Id, Signature_Date__c FROM Power_of_Attorney__c WHERE Name = 'POA1'];
        poa1.Signature_Date__c = System.now().addDays(1);
        Case cs1 = [SELECT Id, Comments__c FROM Case WHERE Comments__c = 'cs1' LIMIT 1];
        Request_Per_Meter__c rpm1 = [SELECT Id, Status__c FROM Request_Per_Meter__c WHERE Name = 'rpm1' LIMIT 1];
        rpm1.Status__c = 'In Process';
            
        CheckMobilityRequestAfterSign.FLowInput flowInput = new CheckMobilityRequestAfterSign.FLowInput();
        flowInput.caseId = cs1.Id;

        Test.startTest();
        update contr1;
        update poa1;
        update rpm1;
        CheckMobilityRequestAfterSign.getFlowInputAndEnqueueJob(new List<CheckMobilityRequestAfterSign.FLowInput>{flowInput});
        Test.stopTest();
        
        Set<String> casesNamesSet = new Set<String>{'cs1'};
        Set<String> rpmNamesSet = new Set<String>{'rpm1'};
        Map<String, Case> caseNameToCaseMap = new Map<String, Case>();
        Map<String, Request_Per_Meter__c> rpmNameToRpmMap = new Map<String, Request_Per_Meter__c>();
        
        for (Case cs : [SELECT Status, CaseNumber, StatusReason__c, Comments__c, Mobility_Sign_Check__c, POA_Sign_Date__c FROM Case WHERE Comments__c IN: casesNamesSet]) {
            caseNameToCaseMap.put(cs.Comments__c, cs);
        }
        for (Request_Per_Meter__c rpm : [SELECT Status__c, Status_Reason__c, Name FROM Request_Per_Meter__c WHERE Name IN: rpmNamesSet]) {
            rpmNameToRpmMap.put(rpm.Name, rpm);
        }
        System.debug('###caseNameToCaseMapTest3==> ' + caseNameToCaseMap);
        System.assertEquals('Win', caseNameToCaseMap.get('cs1').Mobility_Sign_Check__c);
        System.assertEquals('After Approved Power of Attorney', caseNameToCaseMap.get('cs1').StatusReason__c);
        System.assertEquals('After Approved Power of Attorney', rpmNameToRpmMap.get('rpm1').Status_Reason__c);
    }

    //Test for fastMobilityOnOff == On, more than one case under contract and cs.POA_Sign_Date__c < relevantCase.POA_Sign_Date__c && cs.Deal_Start_Date__c > relevantCase.Deal_Start_Date__c
    @isTest
    public static void CheckMobilityRequestAfterSignLabelOnTest4() {
        makeEdditionalDataForSetup();
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        Contract__c contr2 = [SELECT Id, POASignatureDateTime__c FROM Contract__c WHERE Name = 'Contract2'];
        contr2.POASignatureDateTime__c = System.now();
        Power_of_Attorney__c poa5 = [SELECT Id, Signature_Date__c FROM Power_of_Attorney__c WHERE Name = 'POA5'];
        poa5.Signature_Date__c = System.now().addDays(1);
        Case cs2 = [SELECT Id, Comments__c FROM Case WHERE Comments__c = 'cs2' LIMIT 1];
        cs2.Deal_Start_Date__c = Date.today().addDays(30);
        Case cs3 = [SELECT Id, Comments__c FROM Case WHERE Comments__c = 'cs3' LIMIT 1];
        cs3.Deal_Start_Date__c = Date.today();

        CheckMobilityRequestAfterSign.FLowInput flowInput = new CheckMobilityRequestAfterSign.FLowInput();
        flowInput.caseId = cs2.Id;

        Test.startTest();
        update cs2;
        update cs3;
        update contr2;
        update poa5;
        CheckMobilityRequestAfterSign.getFlowInputAndEnqueueJob(new List<CheckMobilityRequestAfterSign.FLowInput>{flowInput});
        Test.stopTest();
        
        Set<String> casesNamesSet = new Set<String>{'cs2', 'cs3'};
        Map<String, Case> caseNameToCaseMap = new Map<String, Case>();
        
        for (Case cs : [SELECT Status, CaseNumber, StatusReason__c, Comments__c, Mobility_Sign_Check__c, POA_Sign_Date__c FROM Case WHERE Comments__c IN: casesNamesSet]) {
            caseNameToCaseMap.put(cs.Comments__c, cs);
        }
        System.debug('###caseNameToCaseMapTest4==> ' + caseNameToCaseMap);
        System.assertEquals('Lose', caseNameToCaseMap.get('cs2').Mobility_Sign_Check__c);
        System.assertEquals('Later POA Was Signed to Another Supplier', caseNameToCaseMap.get('cs2').StatusReason__c);
        System.assertEquals('In POA process', caseNameToCaseMap.get('cs3').StatusReason__c);
    }

    //Test for fastMobilityOnOff == On, more than one case under contract and cs.POA_Sign_Date__c > relevantCase.POA_Sign_Date__c && cs.Deal_Start_Date__c > relevantCase.Deal_Start_Date__c
    @isTest
    public static void CheckMobilityRequestAfterSignLabelOnTest5() {
        makeEdditionalDataForSetup();
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        Contract__c contr2 = [SELECT Id, POASignatureDateTime__c FROM Contract__c WHERE Name = 'Contract2'];
        contr2.POASignatureDateTime__c = System.now().addDays(-4);
        Power_of_Attorney__c poa5 = [SELECT Id, Signature_Date__c FROM Power_of_Attorney__c WHERE Name = 'POA5'];
        poa5.Signature_Date__c = System.now().addDays(-3);
        Meter__c meter2 = [SELECT Id, MeterReadType__c FROM Meter__c WHERE Name = 'meter2'];
        meter2.MeterReadType__c = '1';
        Case cs2 = [SELECT Id, MinimumApprovalDealDate__c, Comments__c FROM Case WHERE Comments__c = 'cs2' LIMIT 1];
        cs2.Deal_Start_Date__c = Date.today().addDays(1);
        cs2.CaseApprovalDate__c = Date.today().addDays(1);
        cs2.MinimumApprovalDealDate__c = Date.today();
        Case cs3 = [SELECT Id, Comments__c FROM Case WHERE Comments__c = 'cs3' LIMIT 1];
        cs3.Deal_Start_Date__c = Date.today();

        CheckMobilityRequestAfterSign.FLowInput flowInput = new CheckMobilityRequestAfterSign.FLowInput();
        flowInput.caseId = cs2.Id;

        Test.startTest();
        update meter2;
        update cs2;
        update cs3;
        update contr2;
        update poa5;
        CheckMobilityRequestAfterSign.getFlowInputAndEnqueueJob(new List<CheckMobilityRequestAfterSign.FLowInput>{flowInput});
        Test.stopTest();
        
        Set<String> casesNamesSet = new Set<String>{'cs2', 'cs3'};
        Map<String, Case> caseNameToCaseMap = new Map<String, Case>();
        
        for (Case cs : [SELECT Status, CaseNumber, StatusReason__c, Comments__c, Mobility_Sign_Check__c, POA_Sign_Date__c FROM Case WHERE Comments__c IN: casesNamesSet]) {
            caseNameToCaseMap.put(cs.Comments__c, cs);
        }
        System.debug('###caseNameToCaseMapTest5==> ' + caseNameToCaseMap);
        System.assertEquals('After Approved Power of Attorney', caseNameToCaseMap.get('cs2').StatusReason__c);
    }

    //Test for fastMobilityOnOff == On, more than one case under contract and previous test = true and cs.POA_Sign_Date__c > relevantCase.POA_Sign_Date__c && cs.Deal_Start_Date__c < relevantCase.Deal_Start_Date__c
    @isTest
    public static void CheckMobilityRequestAfterSignLabelOnTest6() {
        makeEdditionalDataForSetup();
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        Contract__c contr2 = [SELECT Id, POASignatureDateTime__c FROM Contract__c WHERE Name = 'Contract2'];
        contr2.POASignatureDateTime__c = System.now().addDays(-4);
        Power_of_Attorney__c poa3 = [SELECT Id, Signature_Date__c FROM Power_of_Attorney__c WHERE Name = 'POA3'];
        poa3.Signature_Date__c = System.now().addDays(-2);
        Power_of_Attorney__c poa4 = [SELECT Id, Signature_Date__c FROM Power_of_Attorney__c WHERE Name = 'POA4'];
        poa4.Signature_Date__c = System.now();
        Power_of_Attorney__c poa5 = [SELECT Id, Signature_Date__c FROM Power_of_Attorney__c WHERE Name = 'POA5'];
        poa5.Signature_Date__c = System.now().addDays(-1);
        Case cs2 = [SELECT Id, Comments__c, Deal_Start_Date__c FROM Case WHERE Comments__c = 'cs2' LIMIT 1];
        cs2.Deal_Start_Date__c = Date.today();
        Case cs3 = [SELECT Id, Comments__c, Deal_Start_Date__c FROM Case WHERE Comments__c = 'cs3' LIMIT 1];
        cs3.Deal_Start_Date__c = Date.today().addDays(-1);
        Case cs4 = [SELECT Id, Comments__c, Customer_Contract__c, Deal_Start_Date__c FROM Case WHERE Comments__c = 'cs4' LIMIT 1];
        cs4.Customer_Contract__c = contr2.Id;
        cs4.Deal_Start_Date__c = Date.today();

        CheckMobilityRequestAfterSign.FLowInput flowInput = new CheckMobilityRequestAfterSign.FLowInput();
        flowInput.caseId = cs2.Id;

        Test.startTest();
        update poa3;
        update poa4;
        update poa5;
        update cs4;
        update cs2;
        update cs3;
        update contr2;
        CheckMobilityRequestAfterSign.getFlowInputAndEnqueueJob(new List<CheckMobilityRequestAfterSign.FLowInput>{flowInput});
        Test.stopTest();
        
        Set<String> casesNamesSet = new Set<String>{'cs2', 'cs3', 'cs4'};
        Map<String, Case> caseNameToCaseMap = new Map<String, Case>();
        
        for (Case cs : [SELECT Status, CaseNumber, StatusReason__c, Comments__c, Customer_Contract__c, Mobility_Sign_Check__c, POA_Sign_Date__c, Deal_Start_Date__c FROM Case WHERE Comments__c IN: casesNamesSet]) {
            caseNameToCaseMap.put(cs.Comments__c, cs);
        }
        System.debug('###caseNameToCaseMapTest6==> ' + caseNameToCaseMap);
        System.assertEquals('After Approved Power of Attorney', caseNameToCaseMap.get('cs2').StatusReason__c);
        System.assertEquals('Later POA Was Signed to Another Supplier', caseNameToCaseMap.get('cs4').StatusReason__c);
        System.assertEquals('Lose', caseNameToCaseMap.get('cs4').Mobility_Sign_Check__c);
    }

    //Test for fastMobilityOnOff == On, more than one case under contract and cs.POA_Sign_Date__c == relevantCase.POA_Sign_Date__c && cs.CaseNumber < relevantCase.CaseNumber
    @isTest
    public static void CheckMobilityRequestAfterSignLabelOnTest7() {
        makeEdditionalDataForSetup();
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        Case cs2 = [SELECT Id, Comments__c FROM Case WHERE Comments__c = 'cs2' LIMIT 1];

        CheckMobilityRequestAfterSign.FLowInput flowInput = new CheckMobilityRequestAfterSign.FLowInput();
        flowInput.caseId = cs2.Id;

        Test.startTest();
        CheckMobilityRequestAfterSign.getFlowInputAndEnqueueJob(new List<CheckMobilityRequestAfterSign.FLowInput>{flowInput});
        Test.stopTest();
        
        Set<String> casesNamesSet = new Set<String>{'cs2', 'cs3'};
        Map<String, Case> caseNameToCaseMap = new Map<String, Case>();
        
        for (Case cs : [SELECT Status, CaseNumber, StatusReason__c, Comments__c, Mobility_Sign_Check__c, POA_Sign_Date__c FROM Case WHERE Comments__c IN: casesNamesSet]) {
            caseNameToCaseMap.put(cs.Comments__c, cs);
        }
        System.debug('###caseNameToCaseMapTest7==> ' + caseNameToCaseMap);
        System.assertEquals('Win', caseNameToCaseMap.get('cs2').Mobility_Sign_Check__c);
        System.assertEquals('Later POA Was Signed to Another Supplier', caseNameToCaseMap.get('cs3').StatusReason__c);
    }
    
    //Test for fastMobilityOnOff == On, 
    @isTest
    public static void CheckMobilityRequestAfterSignLabelOnTest8() {
        makeEdditionalDataForSetup();
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        Case cs5 = [SELECT Id, Comments__c FROM Case WHERE Comments__c = 'cs5' LIMIT 1];

        CheckMobilityRequestAfterSign.FLowInput flowInput = new CheckMobilityRequestAfterSign.FLowInput();
        flowInput.caseId = cs5.Id;

        Test.startTest();
        CheckMobilityRequestAfterSign.getFlowInputAndEnqueueJob(new List<CheckMobilityRequestAfterSign.FLowInput>{flowInput});
        Test.stopTest();
        
        Set<String> casesNamesSet = new Set<String>{'cs2', 'cs3'};
        Map<String, Case> caseNameToCaseMap = new Map<String, Case>();
        
        for (Case cs : [SELECT Status, CaseNumber, StatusReason__c, Comments__c, Mobility_Sign_Check__c, POA_Sign_Date__c FROM Case WHERE Comments__c IN: casesNamesSet]) {
            caseNameToCaseMap.put(cs.Comments__c, cs);
        }
        System.debug('###caseNameToCaseMapTest8==> ' + caseNameToCaseMap);
       // System.assertEquals('Win', caseNameToCaseMap.get('cs2').Mobility_Sign_Check__c);

    }
}