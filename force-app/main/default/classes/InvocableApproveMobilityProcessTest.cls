@isTest
private class InvocableApproveMobilityProcessTest {
@testSetup public static void createTestCases() {
   
    Account acc1 = TestDataFactory.createBusinessAccount('Supplier', 'TestAccFirst1', 'TestAccLast1', '234323456');
    insert acc1;
   
    Settlement__c settl = TestDataFactory.createSettlement('testSettlement');
        insert settl;
       
    List<Supplier_in_Settlement__c> suppsList = new List<Supplier_in_Settlement__c>();
       
        Supplier_in_Settlement__c supp1 = TestDataFactory.createSupplierInSettlement('testSupp1', acc1.Id, settl.Id, 'IECIL');
        suppsList.add(supp1);
        Supplier_in_Settlement__c supp2 = TestDataFactory.createSupplierInSettlement('testSupp3', acc1.Id, settl.Id, 'BOBR');
        suppsList.add(supp2);
        insert suppsList;
 
    Supplier_Application__c supplApp = new Supplier_Application__c(
            Request_Type__c = 'Mobility',
            Supplier__c = acc1.Id,
            Request_Date__c = System.now(),
            Supplier_in_Settlement__c = supp2.Id);
        insert supplApp;
     
       Contract__c contr5 = TestDataFactory.createCustomContract('12345678914', supp2.Id);
       contr5.CustomerExchangeRangeEndDate__c =  System.today().addDays(-1);  
       insert contr5;
 
        Meter__c meter = TestDataFactory.createMeter(contr5.Id, 'testMeter');
        meter.MeterSettlementType__c = '195';
        meter.MeterReadType__c = '1';
        meter.Status__c = 'Valid';
        meter.Meter_Type__c = 'Main';
        insert meter;
   
   
         Case cs = new Case(
          Comments__c= 'TestCase',
          Status= 'On Hold',
          StatusReason__c = 'Customer exchange or Contract Termination',
          Supplier_in_Settlement__c = supp1.Id,
          Customer_Contract__c = contr5.Id,
          Mobility_Due_Customer_Exchange__c = false
           );
         insert cs;

           Request_Per_Meter__c rpm = new Request_Per_Meter__c();
            rpm.Name = 'rpm';
            rpm.MeterSettlementType__c = '195';
            rpm.Status__c = 'In Process';
            rpm.Request__c = cs.Id;
            rpm.Meter__c = meter.Id;
            insert rpm;
 }

@isTest
static void testProcessCasesWithValidCases() {

List<Case> testCase = 
[SELECT Id, Comments__c, Status, StatusReason__c, Supplier_in_Settlement__c, Supplier_in_Settlement__r.Supplier__r.ID_BN__c, Supplier_in_Settlement__r.Settlement__c,
LastPOADay__c, Requested_Mobility_Date__c, Update_Date_Check_7_Days_Before_Mobility__c, Customer_Contract__r.Future_Mobility_Date__c, Customer_Contract__r.Supplier_License__c,
Customer_Contract__c, Customer_Contract__r.InCustomerExchangeProcessToSupplier__c, Today_Is_7_Days_Before_Mobility__c,
Date_Mobility_Updated_in_Pele__c, POASignatureDateTime__c, Customer_Contract__r.POASignatureDateTime__c, Mobility_Due_Customer_Exchange__c, ManuallyUpdated__c,X103_Request__c
FROM Case 
WHERE Comments__c='TestCase'];

InvocableApproveMobilityProcess.FlowInput flowInput = new InvocableApproveMobilityProcess.FlowInput();
flowInput.CaseList = testCase;

List<InvocableApproveMobilityProcess.FlowInput> flowInputList = new List<InvocableApproveMobilityProcess.FlowInput>{ flowInput };
       
Test.startTest();
 InvocableApproveMobilityProcess.processCases(flowInputList);
 Test.stopTest();
 System.assertEquals('Approved', testCase[0].Status, 'Case status should be updated by the batch');
 }

}