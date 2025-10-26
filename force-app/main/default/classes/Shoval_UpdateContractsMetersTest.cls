@isTest
public with sharing class Shoval_UpdateContractsMetersTest {

    @TestSetup
    static void testSetup(){

        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
        Id informationRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Information').getRecordTypeId();
        Id privateRTId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Private_Customer_Contact').getRecordTypeId();
        
        Account acct = TestDataFactory.createBusinessAccount('Private', 'TestAcc', 'Test', '333873768');
        Account acct1 = TestDataFactory.createBusinessAccount('Supplier', 'TestAcc1', 'Test1', '229219738');
        insert new List<Account>{acct, acct1};
            
        Contract__c customerContract = new Contract__c();
        customerContract.Status__c = 'Active';
        
        Contract__c oldContract = customerContract.clone();
        oldContract.Customer__c = acct.Id;
        oldContract.Name = '123556789937654325';
        oldContract.Old_Customer_Contract_Number__c = '123456';
        insert new List<Contract__c>{customerContract, oldContract};
            
        Contact contact = new Contact(AccountId = acct.Id, ID__c = '333873768', FirstName = 'testFirstName', LastName = 'testLastName', Email = 'test333873768@test.com');
        Contact contact1 = new Contact(AccountId = acct.Id, ID__c = '854698523', FirstName = 'testFirstName1', LastName = 'testLastName1', Email = 'test854698523@test.com');
        insert new List<Contact>{contact, contact1};

        Meter__c meter = new Meter__c();
        meter.Name = 'TestMeter';
        meter.Meter_Type__c = 'Main';
        meter.KVA__c = 10;
        meter.Customer_Contract__c = customerContract.Id;
        meter.Meter_Code__c = '1234';
        meter.ShortNumber__c = '12345678';
        meter.MultiplyingFactor__c = 1;
        meter.Voltage__c = 'High';
        
        Meter__c meter2 = meter.clone();
        meter2.Customer_Contract__c = oldContract.Id;
        meter2.Name = '123456789987654322';
        meter2.Meter_Code__c = '1235';
        meter2.ShortNumber__c = '87654322';
        meter2.Status__c = 'Valid';
        meter2.MultiplyingFactor__c = 22;
        meter2.Voltage__c = null;
        
        //Meter__c meter3 = meter2.clone();
        //meter3.Name = '123456789987654327';
        //meter3.ShortNumber__c = '87654335';
        insert new List<Meter__c>{meter, meter2};

        
        Case homeCase = TestDataFactory.createCase('In Process', Date.today());
//        homeCase.Customer_Contract__c = customerContract.Id;
        homeCase.Contact_First_Name__c = 'TestName';
        homeCase.Contact_Last_Name__c = 'TestLast';
        homeCase.Contact_Email__c = 'testNL@test.com';
        homeCase.Contact_Id__c = '232086074';
        homeCase.Contract_Number__c = '123456789987654321';
        homeCase.RecordTypeId = mobilityRecordTypeId;
        homeCase.StatusReason__c = 'Data Submitted Successfully';
        homeCase.Consumer_Type__c = 'Home';
        
        Case homeCase2 = homeCase.clone();
        homeCase2.Contact_Id__c = '333873768';
        homeCase2.Customer_Contract__c = customerContract.Id;
        homeCase2.Status = 'In Process';
        
        Case homeCase3 = homeCase2.clone();
        //homeCase3.Contact_Id__c = '854698523';
        homeCase3.RecordTypeId = informationRecordTypeId;
        homeCase3.Customer_Contract__c = oldContract.Id;
        homeCase3.Contract_Number__c = '123556789937654325';
        insert new List<Case>{homeCase, homeCase2, homeCase3};

        Request_Per_Meter__c reqPerMeter1 = new Request_Per_Meter__c();
        reqPerMeter1.Name = '123456789987654321';
        reqPerMeter1.Meter__c = meter.Id;
        reqPerMeter1.Request__c = homeCase.Id;
        reqPerMeter1.Status_Reason__c = 'After First Check in Shoval';
        
        Request_Per_Meter__c rpm2 = reqPerMeter1.clone();
        rpm2.Name = '123556789937654325';
        rpm2.Historical_Info_Data_Without_Meters__c = true;
        
        //Request_Per_Meter__c rpm3 = rpm2.clone();
        //rpm3.Name = '123456789987654321';
        //rpm3.Short_Number__c = '15059750';
        //rpm3.Request__c = homeCase3.Id;
        insert new List<Request_Per_Meter__c>{reqPerMeter1, rpm2};
        
        AccountContactRelation accContactRelation = new AccountContactRelation();
        accContactRelation.ContactId = contact.Id;
        accContactRelation.AccountId = acct1.Id;
        insert accContactRelation;
        
    }

    @isTest
    public static void updateContractMetersDataTest(){
        Inbound_Shoval_UpdateData.FullRequest fullReq = new Inbound_Shoval_UpdateData.FullRequest();
        fullReq.genRequest = createGeneralRequest(false);

        Test.startTest();
        Inbound_Shoval_UpdateData.GeneralResponse resp = Shoval_UpdateContractsMetersData.updateContractMetersData(fullReq);
        Test.stopTest();
    }
    
    @isTest
    public static void updateContractMetersDataTestIsPrivate(){
        Inbound_Shoval_UpdateData.FullRequest fullReq = new Inbound_Shoval_UpdateData.FullRequest();
        fullReq.genRequest = createGeneralRequest(true);

        Test.startTest();
        Inbound_Shoval_UpdateData.GeneralResponse resp = Inbound_Shoval_UpdateData.updateContractMetersData(fullReq);
        //Inbound_Shoval_UpdateData.GeneralResponse resp = Shoval_UpdateContractsMetersData.updateContractMetersData(fullReq);
        Test.stopTest();
    }

    private static Inbound_Shoval_UpdateData.Account createAcc(){
        Inbound_Shoval_UpdateData.Account acc = new Inbound_Shoval_UpdateData.Account();

        acc.firstName = 'Test';
        acc.lastName = 'Testovich';
        acc.mobilePhone = '0546233193';
        acc.email = 'thebestcustomer@testmail.com';
        acc.customerID  = '333873768';
        acc.customerIDType = 'ID';   
        return acc;
    }

    private static List<Inbound_Shoval_UpdateData.Meter> createMeterList(){
        List<Inbound_Shoval_UpdateData.Meter> meterList = new List<Inbound_Shoval_UpdateData.Meter>();
        Inbound_Shoval_UpdateData.Meter meter = new Inbound_Shoval_UpdateData.Meter();
        Inbound_Shoval_UpdateData.Meter meter2 = new Inbound_Shoval_UpdateData.Meter();
        Inbound_Shoval_UpdateData.Meter meter3 = new Inbound_Shoval_UpdateData.Meter();

        meter.voltage = 'Low';
        meter.voltageChangeDate = Date.today();
        //meter.multiplyingFactor = 22;
        meter.multiplyingFactorChangeDate = System.now();
        meter.longMeterNumber = '123456789987654321';
        meter.longNumber = '1234';
        meter.shortNumber = '87654321';
        meter.meterInstallationDate = System.now().addMonths(-2);
        meter.replacingToSmartMeter = false;
        meter.meterType = 'Main';
        meter.kva = 200;
        meter.kvaChangeDate = Date.today().addDays(-10);
        meter.continuousRegistration = 'Valid';
        meter.maorRechovot = false;
        meter.unifiedTariff = false;
        meter.port = false;
        meter.status = 'Not Valid';
        meterList.add(meter);
        
        meter2.voltage = 'Low';
        meter2.voltageChangeDate = Date.today();
        //meter2.multiplyingFactor = 22;
        meter2.multiplyingFactorChangeDate = System.now();
        meter2.longMeterNumber = '123456789987654322';
        meter2.longNumber = '1235';
        meter2.shortNumber = '87654322';
        meter2.meterInstallationDate = System.now().addMonths(-2);
        meter2.replacingToSmartMeter = false;
        meter2.meterType = 'Neto';
        meter2.kva = 200;
        meter2.kvaChangeDate = Date.today().addDays(-10);
        meter2.continuousRegistration = 'Valid'; 
        meter2.maorRechovot = false;
        meter2.unifiedTariff = false;
        meter2.port = false;
        meterList.add(meter2);


//meter3 not in use - can remove        
        meter3.voltage = 'Low';
        meter3.voltageChangeDate = Date.today();
        //meter3.multiplyingFactor = 22;
        meter3.multiplyingFactorChangeDate = System.now();
        meter3.longMeterNumber = '123456789987654327';
        meter3.longNumber = '1237';
        //meter3.shortNumber = '87654335';
        meter3.meterInstallationDate = System.now().addMonths(-2);
        meter3.replacingToSmartMeter = false;
        meter3.meterType = 'Neto';
        meter3.kva = 200;
        meter3.kvaChangeDate = Date.today().addDays(-10);
        meter3.continuousRegistration = 'Valid'; 
        meter3.maorRechovot = false;
        meter3.unifiedTariff = false;
        meter3.port = false;
        meterList.add(meter3);
        return meterList;
    }
    
    private static List<Inbound_Shoval_UpdateData.RequestPerMeter> createRequestPerMeterList(){
        List<Inbound_Shoval_UpdateData.RequestPerMeter> rpmList = new List<Inbound_Shoval_UpdateData.RequestPerMeter>();
        Inbound_Shoval_UpdateData.RequestPerMeter rpm = new Inbound_Shoval_UpdateData.RequestPerMeter();
        Inbound_Shoval_UpdateData.RequestPerMeter rpm2 = new Inbound_Shoval_UpdateData.RequestPerMeter();
        
        rpm.meterManagementSystem = 'MDM';
        //rpm.multiplyingFactor = '';
        //rpm.meterRemovalDate = '';
        //rpm.meterInstallationDate = '';
        rpm.meterCode = '4635';
        rpm.shortNumber = '15059750';
		rpmList.add(rpm);
        
        rpm2.meterManagementSystem = 'MDM';
        //rpm.multiplyingFactor = '';
        //rpm.meterRemovalDate = '';
        //rpm.meterInstallationDate = '';
        rpm2.meterCode = '4636';
        rpm2.shortNumber = '15059751';
		rpmList.add(rpm2);
        return rpmList;
    }

    private static List<Inbound_Shoval_UpdateData.Contract> createContractList(Boolean isPrivate){
        List<Inbound_Shoval_UpdateData.Contract> contractList = new List<Inbound_Shoval_UpdateData.Contract>();
        Inbound_Shoval_UpdateData.Contract contract = new Inbound_Shoval_UpdateData.Contract();
        Inbound_Shoval_UpdateData.Contract contract2 = new Inbound_Shoval_UpdateData.Contract();

        contract.contractNumber = '123456'; //Key
        contract.status = 'Inactive';
        contract.contractEndDate = Date.today().addYears(1);
        contract.isPossibleToMobility = false;
        contract.currentMobilityStatus = 'Statusss';        
        contract.isPrivate = isPrivate;
        contract.subFrequency = false;
        contract.voluntaryDropping = false;
        contract.entitledToSocialRate = true;
        contract.concentratedDeal = false;
        contract.dieselGeneratorArrangement = false;
        contract.dieselGeneratorMeter = '1234567898';
        contract.subParentArrangement = false;
        contract.taoz = false;
        contract.pvMeterExist = false;
        contract.meters = createMeterList();
        contractList.add(contract);
        
        contract2.contractNumber = '123556789937654325';
        contract2.isPrivate = isPrivate;
        contract2.requestsPerMeter = createRequestPerMeterList();
        contractList.add(contract2);
        return contractList;
    }

    private static Inbound_Shoval_UpdateData.CustomerAuthorized createCustomerAuthorized(){
        Inbound_Shoval_UpdateData.CustomerAuthorized custAuth = new Inbound_Shoval_UpdateData.CustomerAuthorized();

        custAuth.id = '320987175';
        custAuth.firstName = 'Jack';
        custAuth.lastName = 'Daniels';
        custAuth.authorizedSignature = true;
        custAuth.mobilePhone = '0547673456';
        custAuth.email = 'jackdaniels@testmail.com';
        return custAuth;
    }
    
    private static List<Inbound_Shoval_UpdateData.GeneralRequest> createGeneralRequest(Boolean isPrivate){
        List<Inbound_Shoval_UpdateData.GeneralRequest> genReqList = new List<Inbound_Shoval_UpdateData.GeneralRequest>();
        Inbound_Shoval_UpdateData.GeneralRequest genReq = new Inbound_Shoval_UpdateData.GeneralRequest();
        genReq.contact = createAcc();
        genReq.contract = createContractList(isPrivate);
        genReq.customerAuthorized = createCustomerAuthorized();
        genReqList.add(genReq);
        return genReqList;
    }  
}