@isTest 
public with sharing class CaseTriggerTest {
    
    @testSetup
    public static void setup(){        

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
        
      /*  Contact cont1 = TestDataFactory.createContact(customer.Id, '330759226');
        cont1.RecordTypeId = contPrivateRTId;
        cont1.FirstName = 'cont1First';
        cont1.LastName = 'cont1Last';
        cont1.Email = 'cont1Test@testmail.com';
        cont1.MobilePhone = '0547425578';
        cont1.Noga_Username__c = 'noga@noemail.com';
        cont1.Portal_User__c = true;
        insert cont1;*/
        
   
    }

    @isTest
    static void makeEdditionalDataForSetup() {
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
        Id caseInformationRTId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Information').getRecordTypeId();
        Id caseEndDealRTId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('End_Deal').getRecordTypeId();
        Account acct = [SELECT Id, Name, ID_BN__c FROM Account WHERE Name='TestAcc Test'];
        Account customer = [SELECT Id, Name, ID_BN__c FROM Account WHERE Name='TestCustomer TestLastName'];
        Contact contact = [SELECT Id, Name, ID__c FROM Contact WHERE FirstName='contFirst'];
        //Contact cont1 = [SELECT Id, Name, ID__c FROM Contact WHERE FirstName='cont1First'];
        Contact_Details__c contDet = new Contact_Details__c();
        contDet.Contact__c = contact.Id;
        contDet.Email__c = 'dif12234@mail.com';
        contDet.Mobile__c = '0546310067';
        contDet.Contact_Record_ID__c = contact.Id;
        
        Contact_Details__c contDetDistributor = contDet.clone();
        contDetDistributor.Email__c = 'dif12234@mail.com.invalid';
        contDetDistributor.Mobile__c = '0546310097';
        contDetDistributor.ID_Number__c = contact.ID__c;
        insert new List<Contact_Details__c>{contDet, contDetDistributor};

        Contract__c customerContract = new Contract__c();
        customerContract.Name = 'RYFH-34521';
        customerContract.Status__c = 'Active';
        customerContract.Customer__c = customer.Id;
        insert customerContract;
        
        Contract__c customerContract2 = new Contract__c();
        customerContract2.Name = 'Test End Deal';
        customerContract2.Status__c = 'Inactive';
        customerContract2.Customer__c = customer.Id;
        insert customerContract2;

        System.debug('###customerContract==> ' + customerContract);
        
        Settlement__c settlement = new Settlement__c();
        settlement.Name = 'testSettlement';
        settlement.StartDate__c = Date.today();
        settlement.EndDate__c = Date.today().addYears(9);
        settlement.Private_Limit__c = 20;
        settlement.Business_Limit__c = 20;
        insert settlement;
        
        Supplier_in_Settlement__c supInSet = new Supplier_in_Settlement__c();
        supInSet.Settlement__c = settlement.Id;
        supInSet.Supplier__c = acct.Id;
        supInSet.Hanam_ID__c = 'RYFH';
        insert supInSet;

        System.debug('###supInSet.Id==> ' + supInSet.Id);

        Meter__c meter = new Meter__c();
        meter.Name = 'testMeter1';
        meter.Meter_Type__c = 'Main';
        meter.KVA__c = 10;
        meter.Customer_Contract__c = customerContract.Id;
        meter.Meter_Code__c = '1234';
        meter.ShortNumber__c = '12345678';
        meter.MultiplyingFactor__c = 1;
        meter.Voltage__c = 'High';
        insert meter;

        Meter__c meterDistributor = meter.clone();
        meterDistributor.Name = '111222333448';
        meterDistributor.HistoricalDistributor__c = supInSet.Id;
        meterDistributor.ShortNumber__c = '4567';
        insert meterDistributor;
        
        Meter__c meterDistributorNew = meter.clone();
        meterDistributorNew.Name = 'newTestMeter';
        meterDistributorNew.ShortNumber__c = '4567';
        insert meterDistributorNew;

        Case homeCase = TestDataFactory.createCase('In Process', Date.today());
        homeCase.Contact_Email__c = 'dif12234@mail.com';
        homeCase.Customer_Contract__c = customerContract.Id;
        homeCase.RecordTypeId = mobilityRecordTypeId;
        homeCase.StatusReason__c = 'After Approved Power of Attorney';
        homeCase.Consumer_Type__c = 'Home';
        
        Case homeCase1 = TestDataFactory.createCase('Approved', Date.today());
        homeCase1.Contact_Email__c = 'test@mail.com';
        homeCase1.Customer_Contract__c = customerContract2.Id;
        homeCase1.RecordTypeId = caseEndDealRTId;
        
        
        Case homeCase2 = homeCase.clone();
        homeCase2.Status = 'New';
        homeCase2.RecordTypeId = mobilityRecordTypeId;

        Case homeCase3 = homeCase.clone();
        homeCase3.Subject = 'noContactTest';

        Case homeCase4 = homeCase.clone();
        homeCase4.Contact_Id__c = '234345197';
        homeCase4.Contact_Email__c = null;
        homeCase4.AccountId = acct.Id;
        homeCase4.ContactId = contact.Id;
        homeCase4.Identification_Number__c = customer.ID_BN__c;
        homeCase4.Subject = 'cDSaCReBasicKeySetTest';
        
        Case contCase = homeCase.clone();
        contCase.Contact_Id__c = '234345197';
        contCase.AccountId = acct.Id;
        contCase.ContactId = contact.Id;
        contCase.Identification_Number__c = customer.ID_BN__c;
        contCase.Contact_First_Name__c = 'Adir';
        contCase.Contact_Last_Name__c = 'Miller';
        contCase.Contact_Mobile_Phone__c = '0546310067';

        Case distributorCase = homeCase2.clone();
        distributorCase.Status = 'Approved';
        distributorCase.Requested_Mobility_Date__c = Date.today();
        distributorCase.Comments__c = 'hisDistCase1';
        distributorCase.StatusReason__c = null;
        distributorCase.HistoricalDistributorID__c = 'RYFH';
        distributorCase.HistoricalDistributor__c = supInSet.Id;
        distributorCase.Identification_Number__c = customer.ID_BN__c;
        distributorCase.End_Customer__c = customer.Id;
        distributorCase.Contract_Number__c = '34521';
        distributorCase.Consumer_Name__c = 'TestCustomer TestLastName';
        distributorCase.Contact_First_Name__c = 'Adira';
        distributorCase.Contact_Last_Name__c = 'Millera';
        distributorCase.Contact_Mobile_Phone__c = '0546310097';
        distributorCase.Contact_Email__c = 'dif12234@mail.com.invalid';
        
        Case distributorCaseWithRelation = TestDataFactory.createCase('Approved', Date.today());
        distributorCaseWithRelation.Comments__c = 'hisDistCase2';
        distributorCaseWithRelation.RecordTypeId = mobilityRecordTypeId;
        distributorCaseWithRelation.StatusReason__c = null;
        distributorCaseWithRelation.HistoricalDistributorID__c = 'RYFH';
        distributorCaseWithRelation.Identification_Number__c = customer.ID_BN__c;
        distributorCaseWithRelation.Consumer_Name__c = 'TestCustomer TestLastName';
        distributorCaseWithRelation.Consumer_Type__c = 'Home';
        distributorCaseWithRelation.Contact_Id__c = contact.ID__c;
        distributorCaseWithRelation.AccountId = acct.Id;
        
        Case distributorCaseWithoutAccount = distributorCase.clone();
        distributorCaseWithoutAccount.Comments__c = 'hisDistCase3';
        distributorCaseWithoutAccount.Contract_Number__c = null;
        distributorCaseWithoutAccount.Contact_Id__c = contact.ID__c;
        distributorCaseWithoutAccount.Customer_Contract__c = customerContract.Id;
        
        Case distributorCaseWithoutIdentificationNum = distributorCase.clone();
        distributorCaseWithoutIdentificationNum.Comments__c = 'hisDistCase4';
        distributorCaseWithoutIdentificationNum.Contract_Number__c = null;
        distributorCaseWithoutIdentificationNum.Contact_Id__c = contact.ID__c;
        distributorCaseWithoutIdentificationNum.Customer_Contract__c = customerContract.Id;
        distributorCaseWithoutIdentificationNum.Identification_Number__c = null;
        insert new List<Case>{homeCase,homeCase1, homeCase2, homeCase3, homeCase4, contCase, distributorCase, distributorCaseWithRelation, distributorCaseWithoutAccount, distributorCaseWithoutIdentificationNum};

        Request_Per_Meter__c reqPerMeter1 = new Request_Per_Meter__c();
        reqPerMeter1.Short_Number__c = '4567';
        reqPerMeter1.KVA__c = 1;
        reqPerMeter1.Meter_Type__c = 'Main';
        reqPerMeter1.voltage__c = 'Low';
        reqPerMeter1.Name = '111222333444';
        reqPerMeter1.Meter__c = meter.Id;
        reqPerMeter1.Request__c = homeCase.Id;
        reqPerMeter1.MeterTypePicklist__c = 'Main';
        reqPerMeter1.Status_Reason__c = 'After First Check in Shoval';
        
        Request_Per_Meter__c reqPerMeter2 = reqPerMeter1.clone();
        reqPerMeter2.Name = '111222333445';
        reqPerMeter2.Request__c = contCase.Id;
        
        Request_Per_Meter__c reqPerMeter3 = reqPerMeter1.clone();
        reqPerMeter3.Name = '111222333446';
        reqPerMeter3.Request__c = homeCase3.Id;
        
        Request_Per_Meter__c reqPerMeter4 = reqPerMeter1.clone();
        reqPerMeter4.Name = '111222333447';
        reqPerMeter4.Request__c = homeCase4.Id;       
        
        Request_Per_Meter__c reqPerMeter5 = reqPerMeter1.clone();
        reqPerMeter5.Name = '111222333448';
        reqPerMeter5.MulFactorHistoricalDis__c = 1;
        reqPerMeter5.Meter__c = null;
        reqPerMeter5.Status_Reason__c = null;
        reqPerMeter5.Request__c = distributorCase.Id;       
        System.debug('###reqPerMeter5==> '+ reqPerMeter5);

        Request_Per_Meter__c reqPerMeter6 = reqPerMeter5.clone();
        reqPerMeter6.Request__c = distributorCaseWithRelation.Id;

        insert new List<Request_Per_Meter__c>{reqPerMeter1, reqPerMeter2, reqPerMeter3, reqPerMeter4, reqPerMeter5, reqPerMeter6};
        
        System.debug('###RelevantCaseForRPM==> ' + [SELECT Id, Comments__c FROM Case WHERE Comments__c = 'THIS CASE' LIMIT 1]);
        System.debug('###CasesAfterInsert==> ' + [SELECT Id, Comments__c, Customer_Contract__c, Contract_Number__c, HistoricalDistributorID__c FROM Case WHERE HistoricalDistributorID__c = 'RYFH' LIMIT 5]);
        System.debug('###NeededRPM==> ' + [SELECT Id, Name, Request__c FROM Request_Per_Meter__c WHERE Name = '111222333448' LIMIT 1]);
        
        Contact_Details_Supplier_and_customer_Re__c cdsacr = new Contact_Details_Supplier_and_customer_Re__c();
        cdsacr.Supplier__c = contCase.AccountId;
        cdsacr.Customer__c = customer.Id;
        cdsacr.Contact_Details__c = contDet.Id;
        insert cdsacr;
        
        Contact_Details_Supplier_and_customer_Re__c cdsacrForDist = cdsacr.clone();
        cdsacrForDist.Supplier__c = distributorCaseWithRelation.AccountId;
        insert cdsacrForDist;
        
        Contact_Details_Supplier_and_customer_Re__c cdsacrBasic = cdsacr.clone();
        cdsacrBasic.Supplier__c = homeCase4.AccountId;
        cdsacrBasic.Customer__c = customer.Id;
        cdsacrBasic.Contact_Details__c = contDet.Id;
        insert cdsacrBasic;

        }

        @isTest
    public static void testUpdateContactAfterS3() {
        // Call the setup method to create test data
        makeEdditionalDataForSetup();

        // Query the necessary records created in setup
        Contact contact = [SELECT Id, ID__c FROM Contact WHERE FirstName = 'contFirst' LIMIT 1];
        Case testCase = [SELECT Id, Contact_Id__c, S3_Succeeded__c, Customer_Contact_From_Shoval__c 
                        FROM Case 
                        WHERE Contact_Id__c = '234345197' AND Subject = 'cDSaCReBasicKeySetTest' LIMIT 1];



        // Test the positive case: S3_Succeeded__c changes from false to true, contact exists
        Test.startTest();
        testCase.S3_Succeeded__c = true; 
        update testCase;
        Test.stopTest();

        // Verify the results
        Case updatedCase = [SELECT Id, Customer_Contact_From_Shoval__c 
                            FROM Case 
                            WHERE Id = :testCase.Id LIMIT 1];
        System.assertEquals(contact.Id, updatedCase.Customer_Contact_From_Shoval__c, 
            'Customer_Contact_From_Shoval__c should be populated with the Contact Id');
    }
    
    @isTest 
	Public static void testUpdateContractFields() {
    Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
    makeEdditionalDataForSetup();
    Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
    Id endDealRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('End_Deal').getRecordTypeId();
    Contract__c ContractMobility=[SELECT id FROM Contract__c WHERE Name = 'RYFH-34521' LIMIT 1 ];
    Contract__c ContractEndDeal=[SELECT id FROM Contract__c WHERE Name = 'Test End Deal' LIMIT 1 ];   
	Case caseMobility = [SELECT Id, Status FROM Case WHERE Consumer_Type__c = 'Home' LIMIT 1];
    Case caseEndDeal = [SELECT Id, Status FROM Case WHERE Contact_Email__c = 'test@mail.com' LIMIT 1];
   	

    List<Case> cases = [SELECT Id, Status FROM Case WHERE Status = 'Approved' AND Contact_Email__c = 'test@mail.com' ];
    for (Case c : cases) {
            c.Status = 'Close';
        }
        
    Test.startTest();
	update cases;
    Test.stopTest();

    Contract__c updatedContractMobility = [SELECT ID_BN_of_Future_Supplier__c, Future_Mobility_Date__c, Future_End_Deal_Date__c FROM Contract__c WHERE Status__c = 'Active'];
    Contract__c updatedContractEndDeal = [SELECT ID_BN_of_Future_Supplier__c, Future_Mobility_Date__c, Future_End_Deal_Date__c FROM Contract__c WHERE Name = 'Test End Deal'];
    System.assertEquals(null, updatedContractEndDeal.ID_BN_of_Future_Supplier__c);
    System.assertEquals(null, updatedContractEndDeal.Future_End_Deal_Date__c);
}
    
    @isTest
    public static void shovalUpdateDataTest(){
		Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        makeEdditionalDataForSetup();
        List<Case> csList = [SELECT Id, Status FROM Case];
        for(Case cs : csList){
            System.debug('@@@cs.Status ' + cs.Status);
        	cs.Status = 'Approved';
        }
        Test.startTest();        
        	update csList;
        Test.stopTest();
    }
   @isTest 
    static void testOwnerAssociationWithQueueId() {
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        makeEdditionalDataForSetup();
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
		Contract__c Contract=[SELECT id FROM Contract__c WHERE Status__c = 'Active' LIMIT 1 ];
        Account acct = [SELECT Id, Name, ID_BN__c,SupplierQueueId__c FROM Account WHERE Name='TestAcc Test'];
        Supplier_in_Settlement__c supInSet = [SELECT id FROM Supplier_in_Settlement__c WHERE Hanam_ID__c = 'RYFH' LIMIT 1 ];
        System.debug('AccOwner: ' + acct);
        

        
        Case TestCase = TestDataFactory.createCase('In Process', Date.today());
        TestCase.Contact_Email__c = 'dif134@mail.com';
        TestCase.Customer_Contract__c = Contract.Id;
        TestCase.RecordTypeId = mobilityRecordTypeId;

    
        Case TestCase2 = TestDataFactory.createCase('In Process', Date.today());
        TestCase2.Contact_Email__c = 'g134@mail.com';
        TestCase2.Customer_Contract__c = Contract.Id;
        TestCase2.RecordTypeId = mobilityRecordTypeId;
        TestCase2.Supplier_in_Settlement__c =supInSet.id ;

        Test.startTest();
        insert new List<Case>{TestCase, TestCase2};
        Test.stopTest();

        List<Case> caseAfterInsertLst = [SELECT id, OwnerId,Supplier_in_Settlement__c FROM Case];
        System.debug('caseAfterInsertLst: ' + caseAfterInsertLst);
        
        for(Case cs : caseAfterInsertLst){
            if(cs.Supplier_in_Settlement__c == null){
				System.assertEquals(Label.PELE_Automation_ID, cs.OwnerId, 'OwnerId should be set to PELE_Automation_ID');
            }else{
                System.assertEquals(acct.SupplierQueueId__c, cs.OwnerId, 'OwnerId should be set to the supplier');
            }
        }

    }
    @isTest
    public static void updateRelatedRequestsOnCaseStatusChangeTest(){
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        makeEdditionalDataForSetup();
        List<Case> csList = [SELECT Id, Status, StatusReason__c, Record_Type_Name__c 
                                       FROM Case 
                                       WHERE Subject = 'cDSaCReBasicKeySetTest' LIMIT 1];

        for(Case cs : csList){
            cs.StatusReason__c = 'Contact was not found';
            }

        Test.startTest();
            update csList;
        Test.stopTest();
        for(Request_Per_Meter__c rpm : [SELECT Id, Status_Reason__c, Status__c FROM Request_Per_Meter__c WHERE Request__c IN : csList]) {
            System.assertEquals('Contract Request Failed', rpm.Status_Reason__c, 'Status reason was not updated correctly');
            System.assertEquals('Rejected', rpm.Status__c, 'Status was not updated correctly');
        }

    }
    
    @isTest
    public static void contactDetailsCheckTest(){
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        makeEdditionalDataForSetup();
        List<Case> caseToUpdateList = [SELECT Id, Status, StatusReason__c, Record_Type_Name__c 
                                       FROM Case 
                                       WHERE Contact_First_Name__c = 'Adir' 
                                       OR Subject = 'noContactTest'
                                       OR Subject = 'cDSaCReBasicKeySetTest'];

        System.debug('caseToUpdateList: ' + caseToUpdateList);
        
        for(Case cs : caseToUpdateList){
            cs.StatusReason__c = 'Data Submitted Successfully';
            System.debug('caseToUpdate.RecType: ' + cs.Record_Type_Name__c);
        }
        Test.startTest();
            update caseToUpdateList;
        Test.stopTest();
        
        List<Contact_Details_Supplier_and_customer_Re__c> cdsacrForAssertList = [SELECT Id, Contact_Details__c FROM Contact_Details_Supplier_and_customer_Re__c];
        Case caseWithContactForAssert = [SELECT Id, Customer_Contact_Details_From_Shoval__c, Status FROM Case WHERE Contact_First_Name__c = 'Adir' LIMIT 1];
        Case caseWithoutContactForAssert = [SELECT Id, Subject, StatusReason__c FROM Case WHERE Subject = 'noContactTest'];
        Case caseWithBasicContactForAssert = [SELECT Id, Subject, StatusReason__c FROM Case WHERE Subject = 'cDSaCReBasicKeySetTest'];
        System.assertEquals(cdsacrForAssertList[0].Contact_Details__c, caseWithContactForAssert.Customer_Contact_Details_From_Shoval__c, 'Case status wasn\'t changed.');        
        System.assertEquals('Invalid Customer Details', caseWithoutContactForAssert.StatusReason__c, 'Case status reason wasn\'t changed.');
        //System.assertEquals('Contact Details Under Review', caseWithBasicContactForAssert.StatusReason__c, 'Case status reason wasn\'t changed.');
    }
    
    // @isTest
    // public static void createRelatedRecordsForHistoricalDistributorTest(){
    //     List<Case> casesToUpdateList = [SELECT Id, HistoricalDistributorID__c, HistoricalDistributor__c, StatusReason__c, Status, CaseNumber, Comments__c, Customer_Contract__c, Contract_Number__c FROM Case WHERE HistoricalDistributorID__c = 'RYFH'];

    //     System.debug('###BEFOREcasesToUpdateListFromTest==>' + casesToUpdateList);
    //     for(Case cs : casesToUpdateList){
    //         cs.Status = 'In Process';
    //     }
        
    //     Test.startTest();
    //     update casesToUpdateList;
    //     Test.stopTest();
    //     System.debug('###AFTERcasesToUpdateListFromTest==>' + casesToUpdateList);

    //     Set<String> casesNamesSet = new Set<String>{'hisDistCase1', 'hisDistCase2', 'hisDistCase3'};
    //     Map<String, Case> caseNameToCaseMap = new Map<String, Case>();
    //     Map<String, Contract__c> contractNameToContractMap = new Map<String, Contract__c>();

    //     for (Contract__c contr : [SELECT Id, Name, Status__c FROM Contract__c WHERE Name = 'RYFH-34521' LIMIT 3]) {
    //         contractNameToContractMap.put(contr.Name, contr);
    //     }
    //     for (Case cs : [SELECT Id, AccountId, CaseNumber, Comments__c, StatusReason__c, Customer_Contract__c, Contract_Number__c, HistoricalDistributorID__c, HistoricalDistributor__c FROM Case WHERE Comments__c IN: casesNamesSet LIMIT 5]) {
    //         caseNameToCaseMap.put(cs.Comments__c, cs);
    //     }

    //     System.debug('###contractNameToContractMap==> ' + ContractNameToContractMap);
    //     System.debug('###caseNameToCaseMap==> ' + caseNameToCaseMap);
    //     // System.assertEquals(contractNameToContractMap.get('RYFH-34521').Id, caseNameToCaseMap.get('hisDistCase1').Customer_Contract__c);
    //     System.assertEquals('Data Submitted Successfully', caseNameToCaseMap.get('hisDistCase1').StatusReason__c);
    //     System.assertEquals('Data Submitted Successfully', caseNameToCaseMap.get('hisDistCase2').StatusReason__c);
    //     System.assertEquals('Contact Details Under Review', caseNameToCaseMap.get('hisDistCase3').StatusReason__c);
    // }
}