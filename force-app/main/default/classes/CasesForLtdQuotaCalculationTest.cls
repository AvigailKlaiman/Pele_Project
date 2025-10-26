@isTest
public with sharing class CasesForLtdQuotaCalculationTest {

    @TestSetup
    static void setup(){
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();

        


        Account supplierAcc = TestDataFactory.createAccount('Supplier', 'TestAcc1', 'Test1');
        supplierAcc.ID_BN__c = '546785434';
        insert supplierAcc;

        Contract__c customerContract = new Contract__c();
        customerContract.Status__c = 'Active';
        customerContract.Private__c = true;
        insert customerContract;

        Contract__c customerContract2 = new Contract__c();
        customerContract2.Status__c = 'Active';
        customerContract.Private__c = false;
        insert customerContract2;

        Meter__c meter = new Meter__c();
        meter.Name = 'testMeter';
        meter.Meter_Type__c = 'Main';
        meter.KVA__c = 10;
        meter.Customer_Contract__c = customerContract.Id;
        meter.Meter_Code__c = '1234';
        meter.ShortNumber__c = '12345678';
        meter.MultiplyingFactor__c = 1;
        meter.Voltage__c = 'High';

        Meter__c meter1 = meter.clone();
        meter1.Name = 'testMeter1';
        Meter__c meter2 = meter.clone();
        meter2.Name = 'testMeter2';
        Meter__c meter3 = meter.clone();
        meter3.Name = 'testMeter3';
        Meter__c meter4 = meter.clone();
        meter4.Name = 'testMeter4';
        Meter__c meter5 = meter.clone();
        meter5.Name = 'testMeter51';
        List<Meter__c> meteToInsertList = new List<Meter__c>{meter, meter1, meter2, meter3, meter4, meter5};
        insert meteToInsertList;
        Settlement__c settlement = new Settlement__c();
        settlement.Name = 'testSettlement';
        settlement.StartDate__c = Date.today();
        settlement.EndDate__c = Date.today().addYears(9);
        settlement.Private_Limit__c = 20;
        settlement.Business_Limit__c = 20;
        insert settlement;
        
        Supplier_in_Settlement__c supInSet = new Supplier_in_Settlement__c();
        supInSet.Settlement__c = settlement.Id;
        supInSet.Supplier__c = supplierAcc.Id;
        supInSet.Hanam_ID__c = 'tesssst1';
        insert supInSet;

        Case homeCase1 = TestDataFactory.createCase('In Process', Date.today());
        homeCase1.Customer_Contract__c = customerContract.Id;
        homeCase1.Supplier_in_Settlement__c = supInSet.Id;
        homeCase1.RecordTypeId = mobilityRecordTypeId;
        homeCase1.StatusReason__c = 'Tests 7 Days Before Mobility Completed Successfully';
//        homeCase1.Requested_Mobility_Date__c = subDate.Mobility_Date__c;
        homeCase1.Consumer_Type__c = 'Home';

        Case homeCase2 = homeCase1.clone();
        Case homeCase3 = homeCase1.clone();
        Case businessCase1 = homeCase1.clone();
        businessCase1.Consumer_Type__c = 'Business';
        businessCase1.Customer_Contract__c = customerContract2.Id;
        Case businessCase2 = businessCase1.clone();
        Case businessCase3 = businessCase1.clone();
        
        List<Case> caseToInsertList = new List<Case>{homeCase1, homeCase2, homeCase3, businessCase1, businessCase2, businessCase3};
        insert caseToInsertList;

        Request_Per_Meter__c reqPerMeter1 = new Request_Per_Meter__c();
        reqPerMeter1.Name = '111222333444';
        reqPerMeter1.Meter__c = meter.Id;
        reqPerMeter1.Request__c = homeCase1.Id;
        Request_Per_Meter__c reqPerMeter2 = reqPerMeter1.clone();
        reqPerMeter2.Request__c = homeCase2.Id;
        reqPerMeter2.Meter__c = meter1.Id;
        Request_Per_Meter__c reqPerMeter3 = reqPerMeter1.clone();
        reqPerMeter3.Request__c = homeCase3.Id;
        reqPerMeter3.Meter__c = meter2.Id;
        Request_Per_Meter__c reqPerMeter4 = reqPerMeter1.clone();
        reqPerMeter4.Request__c = businessCase1.Id;
        reqPerMeter4.Meter__c = meter3.Id;
        Request_Per_Meter__c reqPerMeter5 = reqPerMeter1.clone();
        reqPerMeter5.Request__c = businessCase2.Id;
        reqPerMeter5.Meter__c = meter4.Id;
        Request_Per_Meter__c reqPerMeter6 = reqPerMeter1.clone();
        reqPerMeter6.Request__c = businessCase3.Id;
        reqPerMeter6.Meter__c = meter5.Id;
        List<Request_Per_Meter__c> reqPerMeterToInsertList = new List<Request_Per_Meter__c>{reqPerMeter1, reqPerMeter2, reqPerMeter3, reqPerMeter4, reqPerMeter5, reqPerMeter6};
        insert reqPerMeterToInsertList;


        Integer minutesToAdd = -10;
        for(Case cs : caseToInsertList){
            Test.setCreatedDate(cs.Id, System.now().addMinutes(minutesToAdd));

            minutesToAdd--;
        }
    }
    
    @isTest
    public static void updateCaseStatusReason(){
        


        Test.startTest();
		Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        CasesForLtdQuotaCalculation.updateCaseStatusReason();
        Test.stopTest();



        List<Case> caseList = [SELECT Id, Requested_Mobility_Date__c, StatusReason__c, Status FROM Case ORDER BY CreatedDate ASC];
        Settlement__c stlmnt = [SELECT Id, Reached_the_General_limit__c, Reached_the_home_limit__c FROM Settlement__c LIMIT 1];

        // System.assert(caseList[0].StatusReason__c == 'Approved to mobility', 'Request StatusReason was not updated');
        // System.assert(caseList[1].StatusReason__c == 'Approved to mobility', 'Request StatusReason was not updated');
        // System.assert(caseList[2].Status == 'Close', 'Request satatus was not changed');
        // System.assert(caseList[2].StatusReason__c == 'quota reached to maximum', 'Request satatus was not changed');
        // System.assert(caseList[3].StatusReason__c == 'Approved to mobility', 'Request StatusReason was not updated');
        // System.assert(caseList[4].StatusReason__c == 'Approved to mobility', 'Request StatusReason was not updated');
        // System.assert(caseList[5].Status == 'Close', 'Request satatus was not changed');
        // System.assert(caseList[5].StatusReason__c == 'quota reached to maximum', 'Request satatus was not changed');
        // System.assert(stlmnt.Reached_the_General_limit__c == true, 'stlmnt.Reached_the_General_limit__c was not updated');
        // System.assert(stlmnt.Reached_the_home_limit__c == true, 'stlmnt.Reached_the_home_limit__c was not updated');
        
    }
}