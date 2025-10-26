@isTest
public with sharing class CheckMobilityRequestAfterSign_BatchTest {
    
    @TestSetup
    static void setup(){
        Id businessContactRTId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Business_Customer_Contact').getRecordTypeId();
        Id contPrivateRTId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Private_Customer_Contact').getRecordTypeId();

        Account acct = TestDataFactory.createAccount('Supplier', 'TestAcc', 'Test');
        acct.ID_BN__c = '335254686';
        insert acct;
        
        Account acct2 = TestDataFactory.createAccount('Supplier', 'TestAcc2', 'Test2');
        acct2.ID_BN__c = '335254679';
        insert acct2;

        Account customer = TestDataFactory.createAccount('Private', 'TestCustomer', 'TestLastName');
        customer.ID_BN__c = '225254549';
        insert customer;
        system.debug('***customer => '+ customer);

        Settlement__c settl = TestDataFactory.createSettlement('testSettlement');
        insert settl;

        Supplier_in_Settlement__c supp1 = TestDataFactory.createSupplierInSettlement('testSupp1', acct.Id, settl.Id, 'IECIL');
        insert supp1;

        Supplier_in_Settlement__c supp2 = TestDataFactory.createSupplierInSettlement('testSupp2', acct2.Id, settl.Id, 'NOGA');
        insert supp2;
        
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
        Account acct2 = [SELECT Id, Name, ID_BN__c FROM Account WHERE Name='TestAcc2 Test2'];
        Account customer = [SELECT Id, Name, ID_BN__c FROM Account WHERE Name='TestCustomer TestLastName'];
        Contact contact = [SELECT Id, Name, ID__c FROM Contact WHERE FirstName='contFirst'];
        Supplier_in_Settlement__c supp1 = [SELECT Id, Name, Hanam_ID__c FROM Supplier_in_Settlement__c WHERE Name='testSupp1'];
        Supplier_in_Settlement__c supp2 = [SELECT Id, Name, Hanam_ID__c FROM Supplier_in_Settlement__c WHERE Name='testSupp2'];
        Time timePoa = Time.newInstance(3, 3, 3, 0);

        Contract__c customerContract = new Contract__c();
        customerContract.Name = 'RYFH-34521';
        customerContract.Status__c = 'Active';
        customerContract.Customer__c = customer.Id;
        customerContract.POASignatureDateTime__c = null;
        
        Contract__c customerContract2 = new Contract__c();
        customerContract2.Name = 'Contract2';
        customerContract2.Status__c = 'Active';
        customerContract2.Customer__c = customer.Id;
        
        Contract__c customerContract3 = customerContract2.clone();
        customerContract3.Name = 'Contract3';

        Contract__c customerContract4 = customerContract2.clone();
        customerContract4.Name = 'Contract4';
        customerContract4.POASignatureDateTime__c = System.now();

        Contract__c customerContract5 = customerContract2.clone();
        customerContract5.Name = 'Contract5';
        customerContract5.POASignatureDateTime__c = DateTime.newInstance(Date.today().addDays(-1),timePoa);

        Contract__c customerContract6 = customerContract2.clone();
        customerContract6.Name = 'Contract6';
        customerContract6.POASignatureDateTime__c = DateTime.newInstance(Date.today(),timePoa);

        Contract__c customerContract7 = customerContract2.clone();
        customerContract7.Name = 'Contract7';
        customerContract7.POASignatureDateTime__c = DateTime.newInstance(Date.today().addDays(-1),timePoa);
        
        insert new List<Contract__c>{customerContract, customerContract2, customerContract3, customerContract4, customerContract5, customerContract6, customerContract7};
        System.debug('###customerContract==> ' + customerContract);

        Meter__c meter = new Meter__c();
        meter.Name = 'testMeter1';
        meter.Meter_Type__c = 'Main';
        meter.KVA__c = 10;
        meter.Customer_Contract__c = customerContract6.Id;
        meter.Meter_Code__c = '1234';
        meter.ShortNumber__c = '12345678';
        meter.MultiplyingFactor__c = 1;
        meter.Voltage__c = 'High';
        insert meter;
        
        Power_of_Attorney__c poa1 = new Power_of_Attorney__c (Supplier__c = acct.Id, Name = 'POA1', Status__c = 'Approved & Signed', Last_Date_to_Sign__c = Date.today().addDays(1), Signature_Date__c = Date.today().addDays(-1));

        Power_of_Attorney__c poa2 = poa1.clone();
        poa2.Name = 'POA2';
        poa2.Signature_Date__c = System.now();
        poa2.Supplier__c = acct2.Id;
        
        Power_of_Attorney__c poa3 = poa1.clone();
        poa3.Name = 'POA3';
        poa3.Type_of_Request__c = 'Mobility';
        poa3.Signature_Date__c = System.now().addDays(-1);
        
        Power_of_Attorney__c poa4 = poa3.clone();
        poa4.Name = 'POA4';
        POA4.Signature_Date__c = System.now().addDays(-2);
        poa4.Supplier__c = acct.Id;

        Power_of_Attorney__c poa5 = poa4.clone();
        poa5.Name = 'POA5';
        poa5.Signature_Date__c = System.now().addDays(-1);
        poa5.Supplier__c = acct2.Id;

        Power_of_Attorney__c poa6 = poa4.clone();
        poa6.Name = 'POA6';

        Power_of_Attorney__c poa7 = poa4.clone();
        poa7.Name = 'POA7';
        poa7.Signature_Date__c = DateTime.newInstance(Date.today().addDays(-4),timePoa);

        Power_of_Attorney__c poa8 = poa4.clone();
        poa8.Name = 'POA8';
        poa8.Signature_Date__c = System.now().addDays(-6);
        poa8.Supplier__c = acct2.Id;

        Power_of_Attorney__c poa9 = poa4.clone();
        poa9.Name = 'POA9';
        poa9.Signature_Date__c = DateTime.newInstance(Date.today().addDays(-4),timePoa);

        Power_of_Attorney__c poa10 = poa4.clone();
        poa10.Name = 'POA10';
        poa10.Signature_Date__c = DateTime.newInstance(Date.today(),timePoa);
        poa10.Supplier__c = acct2.Id;

        Power_of_Attorney__c poa11 = poa4.clone();
        poa11.Name = 'POA11';
        poa11.Signature_Date__c = DateTime.newInstance(Date.today().addDays(-1),timePoa);
        poa11.Supplier__c = acct2.Id;

        insert new List<Power_of_Attorney__c>{poa1, poa2, poa3, poa4, poa5, poa6, poa7, poa8, poa9, poa10, poa11};

        Case cs1 = TestDataFactory.createCase('In Process', Date.today());
        cs1.Comments__c = 'cs1';
        cs1.Contact_Email__c = 'dif12234@mail.com';
        cs1.Customer_Contract__c = customerContract.Id;
        cs1.RecordTypeId = mobilityRecordTypeId;
        cs1.StatusReason__c = 'In POA process';
        cs1.Consumer_Type__c = 'Home';
        cs1.Power_of_Attorney__c = poa1.Id;
        cs1.Mobility_Sign_Check__c = null;
        
        Case cs2 = cs1.clone();
        cs2.Comments__c = 'cs2';
        cs2.Power_of_Attorney__c = poa4.Id;
        cs2.Customer_Contract__c = customerContract2.Id;

        Case cs3 = cs2.clone();
        cs3.Comments__c = 'cs3';
        cs3.Power_of_Attorney__c = poa5.Id;
        cs3.AccountId = acct.Id;
        //cs3.Mobility_Sign_Check__c = 'Win';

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
        cs5.AccountId = acct2.Id;
        //cs5.Mobility_Sign_Check__c = 'Win';

        Case cs6 = cs5.clone();
        cs6.Comments__c = 'cs6';
        cs6.Contact_Id__c = '234345197';
        cs6.Contact_Email__c = null;
        cs6.AccountId = acct.Id;
        cs6.ContactId = contact.Id;
        cs6.Customer_Contract__c = customerContract4.Id;
        cs6.Identification_Number__c = customer.ID_BN__c;
        cs6.Power_of_Attorney__c = poa6.Id;

        Case cs7 = cs4.clone();
        cs7.Comments__c = 'cs7';
        cs7.Contact_Id__c = '234345197';
        cs7.Contact_Email__c = null;
        cs7.AccountId = acct.Id;
        cs7.ContactId = contact.Id;
        cs7.Customer_Contract__c = customerContract5.Id;
        cs7.Identification_Number__c = customer.ID_BN__c;
        cs7.Power_of_Attorney__c = poa7.Id;

        Case cs8 = cs7.clone();
        cs8.Comments__c = 'cs8';
        cs8.Power_of_Attorney__c = poa8.Id;
        cs8.AccountId = acct2.Id;

        Case cs9 = cs4.clone();
        cs9.Comments__c = 'cs9';
        cs9.Contact_Id__c = '234345197';
        cs9.Contact_Email__c = null;
        cs9.AccountId = acct.Id;
        cs9.ContactId = contact.Id;
        cs9.Supplier_in_Settlement__c = supp1.Id;
        cs9.Customer_Contract__c = customerContract6.Id;
        cs9.Identification_Number__c = customer.ID_BN__c;
        cs9.Power_of_Attorney__c = poa9.Id;

        Case cs10 = cs9.clone();
        cs10.Comments__c = 'cs10';
        cs10.Power_of_Attorney__c = poa10.Id;
        cs10.AccountId = acct2.Id;
        cs10.Supplier_in_Settlement__c = supp2.Id;

        Case cs11 = cs10.clone();
        cs11.Comments__c = 'cs11';
        cs11.Customer_Contract__c = customerContract7.Id;
        cs11.Power_of_Attorney__c = poa11.Id;
        
        insert new List<Case>{cs1, cs2, cs3, cs4, cs5, cs6, cs7, cs8, cs9, cs10, cs11};

        Request_Per_Meter__c reqPerMeter1 = new Request_Per_Meter__c();
        reqPerMeter1.Name = '111222333444';
        reqPerMeter1.Meter__c = meter.Id;
        reqPerMeter1.Request__c = cs10.Id;
        reqPerMeter1.Status__c = 'In Process';
        reqPerMeter1.Status_Reason__c = 'After First Check in Shoval';

        insert new List<Request_Per_Meter__c>{reqPerMeter1};
    }

    @isTest
    public static void CheckMobilityRequestAfterSignTest() {
        makeEdditionalDataForSetup();

        Test.startTest();
        String jobId = System.schedule('CaseMobilityProcess_Test', '0 10 15 * * ?', new CheckMobilityRequestAfterSign_Batch());
        Id batchJobId = Database.executeBatch(new CheckMobilityRequestAfterSign_Batch());
        Test.stopTest();
        
        Set<String> casesNamesSet = new Set<String>{'cs1', 'cs2', 'cs3', 'cs4', 'cs5', 'cs6', 'cs7', 'cs8', 'cs9', 'cs10', 'cs11'};
        Map<String, Case> caseNameToCaseMap = new Map<String, Case>();
        
        for (Case cs : [SELECT Status, CaseNumber, StatusReason__c, Comments__c, Mobility_Sign_Check__c, POA_Sign_Date__c FROM Case WHERE Comments__c IN: casesNamesSet]) {
            caseNameToCaseMap.put(cs.Comments__c, cs);
        }

        Request_Per_Meter__c rpm = [SELECT Id, Name, Status__c, Status_Reason__c FROM Request_Per_Meter__c WHERE Name='111222333444'];

        System.debug('###caseNameToCaseMapTest==> ' + caseNameToCaseMap);
        System.assertEquals('Win', caseNameToCaseMap.get('cs1').Mobility_Sign_Check__c);
        System.assertEquals('Lose', caseNameToCaseMap.get('cs2').Mobility_Sign_Check__c);
        System.assertEquals('Win', caseNameToCaseMap.get('cs3').Mobility_Sign_Check__c);
        System.assertEquals('Lose', caseNameToCaseMap.get('cs4').Mobility_Sign_Check__c);
        System.assertEquals('Win', caseNameToCaseMap.get('cs5').Mobility_Sign_Check__c);
        System.assertEquals('Lose', caseNameToCaseMap.get('cs6').Mobility_Sign_Check__c);
        System.assertEquals('Lose', caseNameToCaseMap.get('cs7').Mobility_Sign_Check__c);
        System.assertEquals('Lose', caseNameToCaseMap.get('cs8').Mobility_Sign_Check__c);
        System.assertEquals('Lose', caseNameToCaseMap.get('cs9').Mobility_Sign_Check__c);
        System.assertEquals('Lose', caseNameToCaseMap.get('cs10').Mobility_Sign_Check__c);
        System.assertEquals('Lose', caseNameToCaseMap.get('cs11').Mobility_Sign_Check__c);
        System.assertEquals('Later POA Was Signed to Another Supplier', caseNameToCaseMap.get('cs7').StatusReason__c);
        System.assertEquals('Signed with two suppliers at the same date', caseNameToCaseMap.get('cs10').StatusReason__c); 
        System.assertEquals('Signed with two suppliers at the same date', caseNameToCaseMap.get('cs11').StatusReason__c);   
        System.assertEquals('In Review', rpm.Status__c);     
    }
}