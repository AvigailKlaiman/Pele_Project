@isTest
public with sharing class HistoricDistributorInfoForCase_BatchTest {

    @TestSetup
    static void Setup(){
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
        Id caseInformationRTId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Information').getRecordTypeId();
        Id businessContactRTId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Business_Customer_Contact').getRecordTypeId();
        Id contPrivateRTId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Private_Customer_Contact').getRecordTypeId();

        Account acct = TestDataFactory.createBusinessAccount('Supplier', 'TestAcc', 'Test', '234545676');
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
        insert contact;
        
        Contact cont1 = TestDataFactory.createContact(customer.Id, '330759226');
        cont1.RecordTypeId = contPrivateRTId;
        cont1.FirstName = 'cont1First';
        cont1.LastName = 'cont1Last';
        cont1.Email = 'cont1Test@testmail.com';
        cont1.MobilePhone = '0547425578';
        insert cont1;
        
        Contact_Details__c contDet = new Contact_Details__c();
        contDet.Contact__c = contact.Id;
        contDet.Email__c = 'dif12234@mail.com';
        contDet.Mobile__c = '0546310067';
        contDet.Contact_Record_ID__c = contact.Id;
        insert contDet;

        Contract__c customerContract = new Contract__c();
        customerContract.Name = 'RYFH-34521';
        customerContract.Status__c = 'Active';
        insert customerContract;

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

        Meter__c meterDistributor = meter.clone();
        meterDistributor.Name = '111222333448';
        meterDistributor.HistoricalDistributor__c = supInSet.Id;
        meterDistributor.ShortNumber__c = '4567';
        
        Meter__c meterDistributorNew = meter.clone();
        meterDistributorNew.Name = 'newTestMeter';
        meterDistributorNew.ShortNumber__c = '4567';
        insert new List<Meter__c>{meter, meterDistributor, meterDistributorNew};

        Case homeCase = TestDataFactory.createCase('In Process', Date.today());
        homeCase.Contact_Email__c = 'dif12234@mail.com';
        homeCase.Customer_Contract__c = customerContract.Id;
        homeCase.RecordTypeId = mobilityRecordTypeId;
        homeCase.StatusReason__c = 'After Approved Power of Attorney';
        homeCase.Consumer_Type__c = 'Home';

        Case contCase = homeCase.clone();
        contCase.Contact_Id__c = '234345197';
        contCase.AccountId = acct.Id;
        contCase.ContactId = contact.Id;
        contCase.Identification_Number__c = customer.ID_BN__c;
        contCase.Contact_First_Name__c = 'Adir';
        contCase.Contact_Last_Name__c = 'Miller';
        contCase.Contact_Mobile_Phone__c = '0546310067';

        Case distributorCase = TestDataFactory.createCase('In Process', Date.today());
        distributorCase.RecordTypeId = mobilityRecordTypeId;
        distributorCase.Consumer_Type__c = 'Home';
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
        
        Case distributorCaseWithRelation = distributorCase.clone();
        //TestDataFactory.createCase('In Process', Date.today());
        distributorCaseWithRelation.Comments__c = 'hisDistCase2';
        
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
        insert new List<Case>{homeCase, contCase, distributorCase, distributorCaseWithRelation, distributorCaseWithoutAccount, distributorCaseWithoutIdentificationNum};  
        
        Request_Per_Meter__c reqPerMeter1 = new Request_Per_Meter__c();
        reqPerMeter1.Short_Number__c = '4167';
        reqPerMeter1.KVA__c = 1;
        reqPerMeter1.Meter_Type__c = 'Main';
        reqPerMeter1.voltage__c = 'Low';
        reqPerMeter1.Name = '111222333448';
        reqPerMeter1.MulFactorHistoricalDis__c = 1;
        reqPerMeter1.Meter__c = null;
        reqPerMeter1.Status_Reason__c = null;
        reqPerMeter1.Request__c = distributorCase.Id;
        reqPerMeter1.MeterTypePicklist__c = 'Main';
        reqPerMeter1.Status_Reason__c = 'After First Check in Shoval';
        System.debug('###reqPerMeter5==> '+ reqPerMeter1);

        Request_Per_Meter__c reqPerMeter2 = reqPerMeter1.clone();
        reqPerMeter2.Request__c = distributorCaseWithRelation.Id;

        insert new List<Request_Per_Meter__c>{reqPerMeter1, reqPerMeter2};
        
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
        System.debug('###cdsacrForDist==> ' + cdsacrForDist);
        
        // Contact_Details_Supplier_and_customer_Re__c cdsacrBasic = cdsacr.clone();
        // cdsacrBasic.Supplier__c = homeCase4.AccountId;
        // cdsacrBasic.Customer__c = customer.Id;
        // cdsacrBasic.Contact_Details__c = contDet.Id;
        // insert cdsacrBasic;
    }

    @isTest
    public static void HistoricDistributorInfoForCaseTest() {

        Test.startTest();
        Id batchJobId = Database.executeBatch(new HistoricalDistributorInfoForCases_Batch());
        Test.stopTest();

        Set<String> casesNamesSet = new Set<String>{'hisDistCase1', 'hisDistCase2', 'hisDistCase3'};
        Map<String, Case> caseNameToCaseMap = new Map<String, Case>();
        Map<String, Contract__c> contractNameToContractMap = new Map<String, Contract__c>();

        for (Contract__c contr : [SELECT Id, Name, Status__c FROM Contract__c WHERE Name = 'RYFH-34521' LIMIT 3]) {
            contractNameToContractMap.put(contr.Name, contr);
        }
        for (Case cs : [SELECT Id, AccountId, CaseNumber, Comments__c, StatusReason__c, Customer_Contract__c, Contract_Number__c, HistoricalDistributorID__c, HistoricalDistributor__c FROM Case WHERE Comments__c IN: casesNamesSet LIMIT 5]) {
            caseNameToCaseMap.put(cs.Comments__c, cs);
        }

        System.debug('###contractNameToContractMap==> ' + ContractNameToContractMap);
        System.debug('###caseNameToCaseMap==> ' + caseNameToCaseMap);
        // System.assertEquals(contractNameToContractMap.get('RYFH-34521').Id, caseNameToCaseMap.get('hisDistCase1').Customer_Contract__c);
        System.assertEquals('Data Submitted Successfully', caseNameToCaseMap.get('hisDistCase1').StatusReason__c);
        System.assertEquals('Data Submitted Successfully', caseNameToCaseMap.get('hisDistCase2').StatusReason__c);
        System.assertEquals('Contact Details Under Review', caseNameToCaseMap.get('hisDistCase3').StatusReason__c);
    }
}