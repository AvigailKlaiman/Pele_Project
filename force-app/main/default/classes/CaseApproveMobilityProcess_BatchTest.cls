/*
Task: R-02909
Last Modified By: Chana Erlich
Last Modified Date: 07/09/2025
Created By: Maxim Taran
*/

@isTest
public with sharing class CaseApproveMobilityProcess_BatchTest {

    @TestSetup
    static void setup() {
        Account acc1 = TestDataFactory.createBusinessAccount('Supplier', 'TestAccFirst1', 'TestAccLast1', '234323456');
        insert acc1;
        
        Contact cont1 = TestDataFactory.createContact(acc1.Id, '123658749');
        cont1.Noga_Username__c = 'noga@noemail.com';
        cont1.Portal_User__c = true;
        insert cont1;
    }
    
    @isTest
    static void makeEdditionalDataForSetup() {

        // Create test data
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
        Account acc1 = [SELECT Id, Name FROM Account WHERE Name='TestAccFirst1 TestAccLast1'];
        Settlement__c settl = TestDataFactory.createSettlement('testSettlement');
        insert settl;
            
        Supplier_in_Settlement__c supp1 = TestDataFactory.createSupplierInSettlement('testSupp1', acc1.Id, settl.Id, 'IECIL');
        Supplier_in_Settlement__c supp2 = TestDataFactory.createSupplierInSettlement('testSupp2', acc1.Id, System.Label.New_Settlement_ID, 'DORADS');
        Supplier_in_Settlement__c supp3 = TestDataFactory.createSupplierInSettlement('testSupp3', acc1.Id, settl.Id, 'BOBR');
        
        List<Supplier_in_Settlement__c> supList = new List<Supplier_in_Settlement__c>{supp1, supp2, supp3};
        insert supList;
        
        Supplier_Application__c supplApp = new Supplier_Application__c(
            Request_Type__c = 'Mobility', 
            Supplier__c = acc1.Id,
            Request_Date__c = System.now(), 
            Supplier_in_Settlement__c = supp3.Id);
        insert supplApp;
        
        // Contracts of IEC Supplier
        Contract__c contr1 = TestDataFactory.createCustomContract('12345678910', supp1.Id);
        Contract__c contr2 = TestDataFactory.createCustomContract('12345678911', supp1.Id);
        contr2.Private__c = false;

        // Contracts of Other Suppliers
        Contract__c contr3 = TestDataFactory.createCustomContract('12345678912', supp2.Id);
        contr3.Private__c = false;
        
        Contract__c contr4 = TestDataFactory.createCustomContract('12345678913', supp3.Id);
        
        Contract__c contr5 = TestDataFactory.createCustomContract('12345678914', supp3.Id);
        contr5.CustomerExchCompleted__c = false;
        contr5.CERangeEndDateNewContract__c = System.today().addDays(1);
              
        Contract__c contr6 = TestDataFactory.createCustomContract('12345677714', supp2.Id);
        contr6.POASignatureDateTime__c = System.now().addDays(1);

        Contract__c contr7 = TestDataFactory.createCustomContract('123412314', supp2.Id);
        contr7.Future_Mobility_Date__c = System.today().addDays(1);
        contr7.ContainsSmartMeters__c = false;

        Contract__c contr8 = TestDataFactory.createCustomContract('12345678918', null);

        List<Contract__c> contrList = new List<Contract__c>{contr1, contr2, contr3, contr4, contr5, contr6, contr7,contr8}; 
        insert contrList;

        /*בקשת ניוד עבור חוזה המשוייך כבר לאותו מספק*/
        
        Meter__c meter1 = TestDataFactory.createMeter(contr4.Id, 'meter1');
        meter1.MeterSettlementType__c = '171';
        meter1.MeterReadType__c = '2';
        meter1.Status__c = 'Valid';
        meter1.Meter_Type__c = 'Main';
        
        Case cs1 = new Case(
            Comments__c = 'cs1',
            RecordTypeId = mobilityRecordTypeId,
            Status = 'In Process',
            StatusReason__c = 'After Approved Power of Attorney',    
            Supplier_in_Settlement__c = supp3.Id,
            Mobility_Sign_Check__c = 'Win',
            MinimumApprovalDealDate__c = Date.today(),
            MaximumApprovalDealDate__c = Date.today().addDays(1),
            Basic_Approval_Date__c = Date.today(),
            Customer_Contract__c = contr4.Id,
            Requested_Mobility_Date__c = Date.today().addDays(-2));
              
        /*בקשת ניוד המאושרת לניוד*/
           
        Meter__c meter2 = meter1.clone(false, true, false, false);
           meter2.Name = 'meter2';
           meter2.MeterSettlementType__c = '195';
           meter2.MeterReadType__c = '1';
           meter2.Status__c = 'Valid';
           meter2.Customer_Contract__c = contr2.Id;

        
        Case cs2 = cs1.clone(false, true, false, false);
           cs2.Comments__c = 'cs2';
           cs2.Supplier_in_Settlement__c = supp2.Id;
           cs2.Customer_Contract__c = contr2.Id;
           cs2.MaximumApprovalDealDate__c = Date.today();
           cs2.Requested_Mobility_Date__c = system.today().addDays(-2);
           cs2.Mobility_Due_Customer_Exchange__c = false;
           cs2.ManuallyUpdated__c = false;


        /*בקשת ניוד עבור מונה עם אי תאימות בסוג אסדרה*/

        //if (rpm.Request__r.Supplier_in_Settlement__c != System.Label.ID_IECIL && rpm.MeterSettlementType__c != rpm.MeterSettlementTypeFromMeter__c && rpm.Request__r.Supplier_in_Settlement__r.Settlement__c == System.Label.New_Settlement_ID &&
        // (rpm.MeterSettlementType__c == '195' || rpm.MeterSettlementTypeFromMeter__c == '195') && cs.Customer_Contract__r.Supplier_License__c != null && cs.Customer_Contract__r.Supplier_License__c != System.Label.ID_IECIL ) {

        Meter__c meter3 = meter1.clone(false, true, false, false);
            meter3.MeterSettlementType__c = null;
            meter3.MeterReadType__c = '1';
            meter3.Status__c = 'Valid';
            meter3.Customer_Contract__c = contr8.Id;
            meter3.Supplier_in_Settlement__c = null;
        
        Case cs3 = cs1.clone(false, true, false, false);
           cs3.Comments__c = 'cs3';
           cs3.Supplier_in_Settlement__c = supp2.Id;

        /*נחתם ייפוי כוח מאוחר יותר למספק אחר*/ 
        //if ((rpm.Request__r.POASignatureDateTime__c < rpm.Request__r.Customer_Contract__r.POASignatureDateTime__c) || (rpm.Request__r.Power_of_Attorney__r.Signature_Date__c < rpm.Request__r.Customer_Contract__r.POASignatureDateTime__c) ) {

        Meter__c meter4 = meter2.clone(false, true, false, false);
          meter4.Name = 'meter4';
          meter4.MeterReadType__c = null;
          meter4.Customer_Contract__c = contr6.Id;
          meter4.Meter_Type__c = 'Main';

        Case cs4 = cs2.clone(false, true, false, false);
          cs4.Comments__c = 'cs4';
          cs4.Supplier_in_Settlement__c = supp3.Id;
          cs4.Customer_Contract__c = contr6.Id;
          cs4.POASignatureDateTime__c = System.now();
        
        //בקשת ניוד  עקב החלפת לקוחות עם מספק לא תקין  
        //if (cs.Mobility_Due_Customer_Exchange__c == true && cs.Supplier_in_Settlement__c != cs.PreviousContract__r.Supplier_License__c)*/
        
        Meter__c meter5 = meter2.clone(false, true, false, false);
          meter5.Name = 'meter5';
          meter5.Customer_Contract__c = contr5.Id;

        Case cs5 = cs4.clone(false, true, false, false);
          cs5.Comments__c = 'cs5';
          cs5.Supplier_in_Settlement__c = supp1.Id;
          cs5.Customer_Contract__c = contr5.Id;
          cs5.PreviousContract__c = contr3.Id;
          cs5.Mobility_Due_Customer_Exchange__c = true;

        /*בקשה עבור מונה בסיסי ללא קריאה*/
       // if (MeterReadType== '2' && (rpm.Meter__r.PredealReadDate__c == null || rpm.Meter__r.PredealFailurereason__c != null)) 
        
        Meter__c meter6 = meter1.clone(false, true, false, false);
          meter6.Name = 'meter6';
          meter6.MeterReadType__c = '2';
          meter6.Customer_Contract__c = contr3.Id;
          meter6.PredealReadDate__c = null;
          meter6.MeterSettlementType__c = '195';

        Case cs6 = cs4.clone(false, true, false, false);
          cs6.Comments__c = 'cs6';
          cs6.Supplier_in_Settlement__c = supp3.Id;
          cs6.Customer_Contract__c = contr3.Id;
        

        /*בקשת ניוד שאינה החלפת לקוחות עבור חוזה שנמצא בתהליך החלפת לקוחות*/
       /* if(rpm.Request__r.Mobility_Due_Customer_Exchange__c == false && rpm.Request__r.Customer_Contract__r.CustomerExchCompleted__c == false && rpm.Request__r.Deal_Start_Date__c <= rpm.Request__r.Customer_Contract__r.CustomerExchangeRangeEndDate__c
             && (( runNumber == 1 || runNumber == 2 && runTime <= rpm.Request__r.Customer_Contract__r.CustomerExchangeRangeEndDate__c)))*/
       Meter__c meter7 = meter1.clone(false, true, false, false);
          meter7.Name = 'meter7';
          meter7.MeterReadType__c = '1';
          meter7.Customer_Contract__c = contr5.Id;
          meter7.MeterSettlementType__c = '195';


        Case cs7 = cs4.clone(false, true, false, false);
          cs7.Comments__c = 'cs7';
          cs7.Supplier_in_Settlement__c = supp1.Id;
          cs7.Customer_Contract__c = contr5.Id;
          cs7.Deal_Start_Date__c =  System.today();
                
        /*Private Customer With Other Meter*/   
        //if (MeterReadType == '3') 
    
        Meter__c meter8 = meter1.clone(false, true, false, false);
        meter8.MeterSettlementType__c = '195';
        meter8.Name = 'meter8';
        meter8.MeterReadType__c = '3';
        meter8.Customer_Contract__c = contr7.Id;
        
        Case cs8 = cs4.clone(false, true, false, false);
        cs8.Comments__c = 'cs8';
        cs8.Supplier_in_Settlement__c = supp3.Id;
        cs8.Customer_Contract__c = contr7.Id;
        cs8.MinimumApprovalDealDate__c = Date.today();
        cs8.MaximumApprovalDealDate__c = Date.today();
        cs8.Was_Basic_In_The_Past__c = false;


        /*מונה לא קיים*/   
        /*if (MeterReadType == '1' && rpm.Meter__r.Meter_Type__c == 'Main' && !((rpm.Meter__r.Status__c == 'Not Valid' && rpm.Status_First_Check__c == 'Valid') || 
                rpm.Meter__r.Status__c == 'Valid'))*/
    
        Meter__c meter9 = meter1.clone(false, true, false, false);
        meter9.Name = 'meter9';
        meter9.MeterSettlementType__c = '195';
        meter9.Customer_Contract__c = contr8.Id;
        meter9.MeterReadType__c = '1';
        meter9.Status__c = 'Not Valid';
        meter9.Meter_Type__c = 'Main';
        meter9.Supplier_in_Settlement__c = null;
       
        Case cs9 = cs4.clone(false, true, false, false);
        cs9.Comments__c = 'cs9';
        cs9.Supplier_in_Settlement__c = supp2.Id;
        cs9.Customer_Contract__c = contr8.Id;
                
        //Insert Data
        
        List<Case> caseList = new List<Case>{cs1, cs2, cs3,cs4,cs5, cs6, cs7, cs8 ,cs9};
        insert caseList;

        List<Meter__c> meterList = new List<Meter__c>{meter1, meter2, meter3, meter4, meter5, meter6, meter7,meter8, meter9};
        insert meterList;

        //Create All RPMs

        /*בקשת ניוד עבור חוזה המשוייך כבר לאותו מספק*/
        Request_Per_Meter__c rpm1 = new Request_Per_Meter__c(
           Name = 'rpm1',
           MeterSettlementType__c = '195',
           Request__c = cs1.Id,
           Meter__c = meter1.Id);

        /*בקשת ניוד המאושרת לניוד*/
        Request_Per_Meter__c rpm2 = rpm1.clone(false, true, false, false);
           rpm2.Name = 'rpm2';
           rpm2.MeterSettlementType__c = '195';
           rpm2.Status__c = 'In Process';
           rpm2.Request__c = cs2.Id;
           rpm2.Meter__c = meter2.Id;

        /*בקשת ניוד עבור מונה עם אי תאימות בסוג אסדרה*/
        Request_Per_Meter__c rpm3 = rpm1.clone(false, true, false, false);
           rpm3.Name = 'rpm3';
           rpm3.MeterSettlementType__c = '195';
           rpm3.Status__c = 'In Process';
           rpm3.Request__c = cs3.Id;
           rpm3.Meter__c = meter3.Id;

        /*נחתם ייפוי כוח מאוחר יותר למספק אחר*/ 
        Request_Per_Meter__c rpm4 = new Request_Per_Meter__c();
            rpm4.Name = 'rpm4';
            rpm4.MeterSettlementType__c = '195';
            rpm4.Status__c = 'In Process';
            rpm4.Request__c = cs4.Id;
            rpm4.Meter__c = meter4.Id;

        /*בקשת ניוד עקב החלפת לקוחות עם מספק לא תקין*/
        Request_Per_Meter__c rpm5 = new Request_Per_Meter__c();
            rpm5.Name = 'rpm5';
            rpm5.Meter_Read_Type_After_Preliminary_Test__c = '1';
            rpm5.MeterSettlementType__c = '195';
            rpm5.Status__c = 'In Process';
            rpm5.Request__c = cs5.Id;
            rpm5.Meter__c = meter5.Id;

        /*בקשה עבור מונה בסיסי ללא קריאה*/
        Request_Per_Meter__c rpm6 = new Request_Per_Meter__c();
            rpm6.Name = 'rpm6';
            rpm6.MeterSettlementType__c = '195';
            rpm6.Status__c = 'In Process';
            rpm6.Request__c = cs6.Id;
            rpm6.Meter__c = meter6.Id;
    
        /*בקשת ניוד שאינה החלפת לקוחות עבור חוזה שנמצא בתהליך החלפת לקוחות*/
        Request_Per_Meter__c rpm7 = new Request_Per_Meter__c();
            rpm7.Name = 'rpm7';
            rpm7.MeterSettlementType__c = '195';
            rpm7.Status__c = 'In Process';
            rpm7.Request__c = cs7.Id;
            rpm7.Meter__c = meter7.Id;

        /*Private Customer With Other Meter*/   
        Request_Per_Meter__c rpm8 = new Request_Per_Meter__c();
            rpm8.Name = 'rpm8';
            rpm8.MeterSettlementType__c = '195';
            rpm8.Status__c = 'In Process';
            rpm8.Request__c = cs8.Id;
            rpm8.Meter__c = meter8.Id;

        /*מונה לא קיים*/
        Request_Per_Meter__c rpm9 = new Request_Per_Meter__c();
            rpm9.Name = 'rpm9';
            rpm9.MeterSettlementType__c = '195';
            rpm9.Status__c = 'In Process';
            rpm9.Request__c = cs9.Id;
            rpm9.Meter__c = meter9.Id;
            rpm9.Status_First_Check__c = null;
       
        List<Request_Per_Meter__c> rpmList = new List<Request_Per_Meter__c>{rpm1,rpm2, rpm3, rpm4, rpm5, rpm6, rpm7, rpm8, rpm9};
        insert rpmList;
                            
    }

    @isTest
    public static void CaseApproveMobilityTestRunNumber1(){
        makeEdditionalDataForSetup();
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());

        Business_Days_Calculation__c businessDaysCalc = new Business_Days_Calculation__c();
        businessDaysCalc.My_Developer_Name__c = 'TestDevName';
        businessDaysCalc.Initial_Mobility_Date__c = Date.newInstance(Date.today().addMonths(1).year(), Date.today().addMonths(1).month(), 1);
        insert businessDaysCalc;

        Set<String> casesNamesSet = new Set<String>{'cs1','cs2','cs3','cs4','cs5','cs6','cs7','cs8','cs9'};
        Set<String> rpmNamesSet = new Set<String>{'rpm1', 'rpm2', 'rpm3', 'rpm4', 'rpm5', 'rpm6', 'rpm7', 'rpm8', 'rpm9'};
        Set<String> meterNameSet = new Set<String>{'meter1', 'meter2','meter3', 'meter4', 'meter5','meter6', 'meter7', 'meter8', 'meter9'};
        Set<String> contractNameSet = new Set<String>{'12345678911','123412314'};
        Map<String, Case> caseNameToCaseMap = new Map<String, Case>();
        Map<String, Request_Per_Meter__c> rpmNameToRpmMap = new Map<String, Request_Per_Meter__c>();
        Map<String, Meter__c> meterNameToMeterMap = new Map<String, Meter__c>();
        Map<String, Contract__c> contractNameToContractMap = new Map<String, Contract__c>();

        // Debug queries before running the batch
            System.debug('=== Initial State of Meters and RPMs ===');
            List<Meter__c> initialMeters = [
                SELECT Id, Name, Private__c, Meter_Type__c, MeterReadType__c, 
                    Status__c, Customer_Contract__r.Name
                FROM Meter__c 
                WHERE Name IN :meterNameSet
            ];
            for(Meter__c m : initialMeters) {
                System.debug('Meter: ' + m.Name 
                    + ', Private__c: ' + m.Private__c 
                    + ', Meter_Type__c: ' + m.Meter_Type__c 
                    + ', MeterReadType__c: ' + m.MeterReadType__c
                    + ', Customer_Contract__c: ' + m.Customer_Contract__r.Name);
            }

            List<Request_Per_Meter__c> initialRPMs = [
                SELECT Id, Name, Status__c, Status_Reason__c, 
                    Meter__r.Private__c, Meter__r.Meter_Type__c, 
                    Meter__r.MeterReadType__c, Request__r.x103_Request__c,Request__r.Comments__c
                FROM Request_Per_Meter__c 
                WHERE Name IN :rpmNamesSet
            ];
            for(Request_Per_Meter__c rpm : initialRPMs) {
                System.debug('RPM: ' + rpm.Name 
                    + ', Meter Private__c: ' + rpm.Meter__r.Private__c 
                    + ', Meter Type: ' + rpm.Meter__r.Meter_Type__c 
                    + ', MeterReadType: ' + rpm.Meter__r.MeterReadType__c 
                    + ', x103_Request: ' + rpm.Request__r.x103_Request__c
                    + ', Request: ' + rpm.Request__r.Comments__c);
            }

        Test.startTest();
        update initialMeters;
        update initialRPMs;
        Database.executeBatch(new CaseApproveMobilityProcess_Batch(1));
        Test.stopTest();

        for (Case cs : [SELECT Status, StatusReason__c, Comments__c, Today_Is_7_Days_Before_Mobility__c FROM Case WHERE Comments__c IN: casesNamesSet]) {
            caseNameToCaseMap.put(cs.Comments__c, cs);
        }
        for (Request_Per_Meter__c rpm : [SELECT Status__c, Status_Reason__c, Name ,Meter__r.Private__c, Meter__r.Meter_Type__c  FROM Request_Per_Meter__c WHERE Name IN: rpmNamesSet]) {
            rpmNameToRpmMap.put(rpm.Name, rpm);
        }
        for (Contract__c contr : [SELECT Id, Name, ContainsSmartMeters__c , Future_Mobility_Date__c FROM Contract__c WHERE Name IN: contractNameSet]) {
            contractNameToContractMap.put(contr.Name, contr);
        }
 
        //Assert Case
        System.assertEquals('Contract exists for this supplier', caseNameToCaseMap.get('cs1').StatusReason__c);
        System.assertEquals('Least one of meters an incompatibility was found in type of meter assembly', caseNameToCaseMap.get('cs3').StatusReason__c);
        System.assertEquals('Invalid Supplier', caseNameToCaseMap.get('cs5').StatusReason__c);
        System.assertEquals('After Approved Power of Attorney', caseNameToCaseMap.get('cs6').StatusReason__c);
        System.assertEquals('Contract in CE', caseNameToCaseMap.get('cs7').StatusReason__c);
        System.assertEquals('Later POA Was Signed to Another Supplier', caseNameToCaseMap.get('cs4').StatusReason__c);
        System.assertEquals('At least 1 Meter is Not Exist', caseNameToCaseMap.get('cs9').StatusReason__c);

        //Assert RPM
        System.assertEquals('Incompatibility in the meter configuration type', rpmNameToRpmMap.get('rpm3').Status_Reason__c);
        System.assertEquals('Contract Request Failed', rpmNameToRpmMap.get('rpm5').Status_Reason__c);

        //Assert Contract Approved for Mobility
         System.assertEquals(businessDaysCalc.Initial_Mobility_Date__c, contractNameToContractMap.get('12345678911').Future_Mobility_Date__c, 'Future_Mobility_Date__c should match Initial_Mobility_Date__c from businessDaysCalculation.');   
         System.assertEquals(System.today().addDays(1), contractNameToContractMap.get('123412314').Future_Mobility_Date__c, 'Future_Mobility_Date__c should match the value set on the contract.');
         System.assertEquals(false, contractNameToContractMap.get('123412314').ContainsSmartMeters__c, 'ContainsSmartMeters__c should be false');

    }

    @isTest
    public static void CaseApproveMobilityTestRunNumber2(){
        makeEdditionalDataForSetup();
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());

        Set<String> casesNamesSet = new Set<String>{'cs6','cs8'};
        Map<String, Case> caseNameToCaseMap = new Map<String, Case>();

        Test.startTest();
        Database.executeBatch(new CaseApproveMobilityProcess_Batch(2));
        Test.stopTest();

        for (Case cs : [SELECT Status, StatusReason__c, Comments__c, Update_Date_Check_7_Days_Before_Mobility__c FROM Case WHERE Comments__c IN: casesNamesSet]) {
            caseNameToCaseMap.put(cs.Comments__c, cs);
        }

        System.assertEquals('Invalid Read Before Deal Date', caseNameToCaseMap.get('cs6').StatusReason__c); 
        System.assertEquals('Private Customer With Other Meter', caseNameToCaseMap.get('cs8').StatusReason__c);
                        
    }

    @isTest
    public static void testSchedulableExecute() {
        Integer runNumber = 1;
        CaseApproveMobilityProcess_Batch schedulableBatch = new CaseApproveMobilityProcess_Batch(runNumber);

        String jobId = System.schedule(
            'CaseApproveMobilityProcess_Batch', 
            '0 0 0 * * ?',              
            schedulableBatch
        );
        System.assertNotEquals(null, jobId, 'Job ID should not be null');
    }
       
}