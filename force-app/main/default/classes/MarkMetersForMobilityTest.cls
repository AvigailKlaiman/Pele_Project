/*
Task: R-02407,R-02634
Last Modified By:Avigail Klaiman
Last Modified Date: 04/03/2025
Created By: Dana
*/
@isTest
public class MarkMetersForMobilityTest {

    @testSetup 
    private static void setup() {
        // Setup Meter with related Request_per_meter__c
        Account acc1 = TestDataFactory.createAccount('Supplier', 'Dana', 'Cohen');
        acc1.ID_BN__c = '336650486';
        insert acc1;
        
        Contact cont = TestDataFactory.createContact(acc1.Id, '123658749');
        cont.FirstName = 'contFirst';
        insert cont;
    }
    
    @isTest
    static void makeEdditionalDataForSetup() {
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
        Date today = Date.today();
        //Date nextMonth = today.addMonths(3);
        Account acc1 = [SELECT Id, Name, ID_BN__c FROM Account WHERE Name='Dana Cohen'];
        Contact cont = [SELECT Id, Name, ID__c FROM Contact WHERE FirstName='contFirst'];
        
        // Create a new instance of the custom setting
        Business_Days_Calculation__c  customSetting = new Business_Days_Calculation__c ();
        
        // Set the SetupOwnerId to the organization's ID for default org-level values
        customSetting.SetupOwnerId = UserInfo.getOrganizationId();
        
        // Populate the fields with test data
        customSetting.Today_is_a_Business_Day__c = true;
        customSetting.My_Developer_Name__c='What_a_Wonder';
        
        // Insert the custom setting
        insert customSetting;

        Settlement__c settl = TestDataFactory.createSettlement('testSettlement');
        insert settl;
        
        Supplier_in_Settlement__c supp1 = TestDataFactory.createSupplierInSettlement('testSupp1', acc1.Id, settl.Id, 'IECIL');
        insert supp1;
        
        // Assuming you have a custom object named Contract__c which is required for Meter__c
        Contract__c contr1 = TestDataFactory.createCustomContract('12345678910', supp1.Id);
        insert contr1;
        
        Meter__c meter = new Meter__c();
        meter.Name = 'Test Meter';
        meter.Meter_Type__c = 'Main';
        meter.KVA__c = 10;
        meter.Meter_Code__c = '1234';
        meter.ShortNumber__c = '12345678';
        meter.MultiplyingFactor__c = 1;
        meter.Voltage__c = 'High';
        meter.Status__c = 'Valid';
        meter.Customer_Contract__c = contr1.Id;
        
        
        Meter__c meter2 = new Meter__c();
        meter2.Name = 'Test Meter';
        meter2.Meter_Type__c = 'Error';
        meter2.KVA__c = 10;
        meter2.Meter_Code__c = '1234';
        meter2.ShortNumber__c = '12345678';
        meter2.MultiplyingFactor__c = 1;
        meter2.Voltage__c = 'High';
        meter2.Status__c = 'Valid';
        meter2.Customer_Contract__c = contr1.Id;
        insert new Meter__c[] {meter, meter2};

        

        Supplier_Application__c supplApp = new Supplier_Application__c(Request_Type__c = 'Mobility', Application_Contact_Reference__c = cont.Id, Supplier__c = acc1.Id, 
         Request_Date__c = System.now(),Supplier_in_Settlement__c = supp1.Id );
      
        insert supplApp;
        System.debug('###SA==> ' + supplApp);
        System.debug('###SADate==> ' + supplApp.Submission_Date__c);

		Case caseTest = TestDataFactory.createCase('In Process', Date.today());
        caseTest.RecordTypeId = mobilityRecordTypeId;
        caseTest.Supplier_Application__c = supplApp.Id;
        caseTest.Basic_Approval_Date__c = Date.today().addDays(1);
        insert caseTest;
        Case caseTestReloaded = [SELECT Id, Supplier_Application__c, Supplier_Application__r.Request_Type__c, Supplier_Application__r.Submission_Date__c 
                                FROM Case 
                                WHERE Id = : caseTest.Id];
		//System.debug('###CaseTest==> ' + CaseTestReloaded.getSObject('Supplier_Application__r').get('Submission_Date__c')); 
        //System.debug('###CaseTest==> ' + CaseTestReloaded.getSObject('Supplier_Application__r').get('Request_Type__c'));
        System.debug('###CaseTest.Supplier_Application__c ==> ' + 		caseTestReloaded.Supplier_Application__c);
        System.debug('###CaseTest.Supplier_Application__r.Request_Type__c ==> ' + 		caseTestReloaded.Supplier_Application__r.Request_Type__c);
        System.debug('###CaseTest.Supplier_Application__r.Submission_Date__c ==> ' + 	caseTestReloaded.Supplier_Application__r.Submission_Date__c);
        
        Request_Per_Meter__c reqPerMeter1 = new Request_Per_Meter__c();
        reqPerMeter1.Name = 'RPMTest';
        reqPerMeter1.Meter__c = meter.Id;
        reqPerMeter1.Request__c = CaseTest.Id;
        reqPerMeter1.Status__c='New';
        reqPerMeter1.StartofMeterTestsRange__c = today.addDays(-15);
        
        Request_Per_Meter__c reqPerMeter2 = new Request_Per_Meter__c();
        reqPerMeter2.Name = 'RPMTest2';
        reqPerMeter2.Meter__c = meter2.Id;
        reqPerMeter2.Request__c = CaseTest.Id;
        reqPerMeter2.Status__c='New';
        reqPerMeter2.StartofMeterTestsRange__c = today.addDays(-15);
        insert new Request_Per_Meter__c [] {reqPerMeter1, reqPerMeter2};
        System.debug('###rpm==> ' + reqPerMeter1);   
    }

    @isTest 
    public static void testMarkMetersForMobility() { 
        makeEdditionalDataForSetup();
        System.debug('###CaseTest==> ' + [SELECT Supplier_Application__c,Supplier_Application__r.Request_Type__c FROM Case LIMIT 1]);
        // Instantiate and execute the batch class
        MarkMetersForMobility batchInstance = new MarkMetersForMobility();
        Test.startTest();
        String jobId = System.schedule('MarkMetersForMobility_Test', '0 10 15 * * ?', batchInstance);
        Database.executeBatch(batchInstance);
        Test.stopTest();

        // Query the data again to see the updates
        Set<String> MHTSet = new Set<String>{'RPMTest', 'RPMTest2'};
        List<Request_per_meter__c> updatedRPMsList = [SELECT Id,Name,Status_First_Check__c,InMeterTestRange__c,Status__c FROM Request_per_meter__c WHERE Name IN: MHTSet ];
        System.debug('###updatedRPMs==> ' + updatedRPMsList);
        List<Submission_Date__c> sDList = [SELECT Id,Name FROM Submission_Date__c LIMIT 1];
        System.debug('###SDList==> ' + sDList);
        
        // Create a map of RPMs using the updatedRPMs list for assertions
        Map<string, Request_per_meter__c> nameToRPMMap = new Map<string, Request_per_meter__c>();
        for (Request_per_meter__c rpm : updatedRPMsList) {
            nameToRPMMap.put(rpm.Name, rpm);
        }

        System.debug('###nameToRPMMap==> ' + nameToRPMMap);

		System.assert(nameToRPMMap.get('RPMTest').Status_First_Check__c == 'Valid', 'Status_First_Check__c field should be valid');
        System.assert(nameToRPMMap.get('RPMTest2').Status_First_Check__c == null, 'Status_First_Check__c field should be null');  
    }
}