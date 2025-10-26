@isTest
public class CaseHistoryErrorsLogProcess_BatchTest {

    @testSetup 
    private static void setup() {

        //Setup Contract for Meter_Historical_Tracking__c
        Account acc1 = TestDataFactory.createAccount('Supplier', 'TestAccFirst1', 'TestAccLast1');
        acc1.ID_BN__c = 'S123456789';
        insert acc1;

        Settlement__c settl = TestDataFactory.createSettlement('testSettlement');
        insert settl;

        Supplier_in_Settlement__c supp1 = TestDataFactory.createSupplierInSettlement('testSupp1', acc1.Id, settl.Id, 'IECIL');
        insert supp1;
        
        Contract__c contr1 = TestDataFactory.createCustomContract('12345678910', supp1.Id);
        insert contr1;

        Meter__c meter1 = TestDataFactory.createMeter(contr1.Id, 'testMeter');
        meter1.MeterSettlementType__c = '171';
        insert meter1;


        //Normal
        Meter_Historical_Tracking__c TestNormal= new Meter_Historical_Tracking__c();
        TestNormal.CreatedDate = DateTime.now();
        TestNormal.Consumer_Name__c= 'MHT-1';
        TestNormal.Long_Meter_Number__c='1234';
        TestNormal.Old_Meter_Long_Number__c= '12';
        TestNormal.Meter_Removal_Date__c=Date.newInstance(2023, 12, 3);
        TestNormal.Meter_Installation_Date__c = Date.newInstance(2023, 12, 1);
        TestNormal.POD__c = '1';
        TestNormal.Meter_Management_System__c = 'ITF';
        TestNormal.Voltage_Change_Date__c=Date.newInstance(2023, 12, 12);
        TestNormal.Multiplying_factor__c = 2;
        TestNormal.Multiplying_Factor_Change_Date__c=Date.newInstance(2023, 12, 12);
        //TestNormal.Meter_Installation_Date__c = Date.newInstance(2023, 12, 12);
        TestNormal.Customer_Contract__c = contr1.Id;
        TestNormal.Meter_Type__c = 'Main'; 
        TestNormal.KVA__c = 1;
        TestNormal.Meter__c = meter1.Id;
        TestNormal.KVA_Change_Date__c=Date.newInstance(2023, 12, 1);
        TestNormal.Meter_Code__c = '875';
        TestNormal.Voltage__c = 'Top';
        System.debug('###TestNormal==> ' + TestNormal);

        //Setup MHT with missing fields
        Meter_Historical_Tracking__c TestMissingFields= TestNormal.clone();
        TestMissingFields.POD__c = null;
        TestMissingFields.Consumer_Name__c= 'MHT-2';


        //Setup MHT with missing Values+Missing fields
        Meter_Historical_Tracking__c TestMissingValues= TestMissingFields.clone();
        TestMissingValues.Consumer_Name__c= 'MHT-3';
        TestMissingValues.KVA__c = null;

        //Setup MHT with Missing Changed Date
        Meter_Historical_Tracking__c TestMissingChangeDate= TestNormal.clone();
        TestMissingChangeDate.Consumer_Name__c= 'MHT-4';
        TestMissingChangeDate.Meter_Removal_Date__c = null;

        //Setup MHT with wrong time
        Meter_Historical_Tracking__c TestMissingWrongTime= TestNormal.clone();
        TestMissingWrongTime.Consumer_Name__c= 'MHT-5';
        TestMissingWrongTime.Meter_Installation_Date__c = Date.newInstance(2023, 9, 14);
        TestMissingWrongTime.Removal_Date__c = Date.newInstance(2023, 9, 13);
        //TestMissingWrongTime.Multiplying_Factor_Change_Date__c = DateTime.newInstance(2023, 9, 13, 0, 0, 0);

        //Setup MHT with wrong time 0:00
        Meter_Historical_Tracking__c TestMissingWrongTime2= TestNormal.clone();
        TestMissingWrongTime2.Consumer_Name__c= 'MHT-7';
        TestMissingWrongTime2.Multiplying_Factor_Change_Date__c = DateTime.newInstance(2023, 9, 13, 0, 0, 0);

        //Setup MHT with not matching voltage level
        Meter_Historical_Tracking__c TestMissingMismatchVoltage= TestNormal.clone();
        TestMissingMismatchVoltage.Consumer_Name__c= 'MHT-6';
        TestMissingMismatchVoltage.Voltage__c = 'Low';

        List<Meter_Historical_Tracking__c> meterRecords = new List<Meter_Historical_Tracking__c>{TestNormal, TestMissingFields, TestMissingValues, TestMissingChangeDate, TestMissingWrongTime,TestMissingWrongTime2, TestMissingMismatchVoltage};
        insert meterRecords;
        
    }

    @isTest 
    public static void test() {           
            // Instantiate and execute the batch class
            CaseHistoryErrorsLogProcess_Batch batch = new CaseHistoryErrorsLogProcess_Batch();
        	Test.startTest();
            Database.executeBatch(batch);
        	Test.stopTest();
            
            // Query the data again to see the updates
            Set<String> MHTSet = new Set<String>{'MHT-1', 'MHT-2', 'MHT-3', 'MHT-4', 'MHT-5','MHT-7','MHT-6'};
            List<Meter_Historical_Tracking__c> meterRecords = [SELECT Id, Current_Errors__c, Consumer_Name__c FROM Meter_Historical_Tracking__c WHERE Consumer_Name__c IN: MHTSet];
            System.debug('###meterRecords==> ' + meterRecords);

            //Create a map of MHT using the meterRecords list
            Map<String, Meter_Historical_Tracking__c> NameToMHTMap = new Map<String, Meter_Historical_Tracking__c>();
            for (Meter_Historical_Tracking__c MHT : meterRecords) {
                NameToMHTMap.put(MHT.Consumer_Name__c, MHT);
            }
        System.debug('###NameToMHTMap==> ' + NameToMHTMap);
        // add debug statements before your assertions
        System.debug('###MHT-1 Current_Errors__c==> ' + NameToMHTMap.get('MHT-1'));
        System.debug('###MHT-2 Current_Errors__c==> ' + NameToMHTMap.get('MHT-2').Current_Errors__c);
        System.debug('###MHT-3 Current_Errors__c==> ' + NameToMHTMap.get('MHT-3').Current_Errors__c);
        System.debug('###MHT-4 Current_Errors__c==> ' + NameToMHTMap.get('MHT-4').Current_Errors__c);
        System.debug('###MHT-5 Current_Errors__c==> ' + NameToMHTMap.get('MHT-5').Current_Errors__c);
        System.debug('###MHT-6 Current_Errors__c==> ' + NameToMHTMap.get('MHT-6').Current_Errors__c);
 
        
        // Perform assertions to ensure the Current_Errors__c field is set correctly
        System.assert(NameToMHTMap.get('MHT-1').Current_Errors__c == null, 'Current_Errors__c field should be null');
        System.assert(NameToMHTMap.get('MHT-2').Current_Errors__c.contains('Mandatory Fields Are Missing'), 'Mandatory fields error not set correctly');
        System.assert(NameToMHTMap.get('MHT-3').Current_Errors__c.contains('Mandatory Fields Are Missing'), 'Mandatory fields error not set correctly');
        System.assert(NameToMHTMap.get('MHT-3').Current_Errors__c.contains('Missing Value'), 'Missing Values error not set correctly');
        System.assert(NameToMHTMap.get('MHT-4').Current_Errors__c.contains('Missing Changed Date'), 'Missing change date not set correctly');
        System.assert(NameToMHTMap.get('MHT-5').Current_Errors__c.contains('Wrong Time'), 'Wrong Time');
        System.assert(NameToMHTMap.get('MHT-7').Current_Errors__c.contains('Wrong Time'), 'Wrong Time 0:00');
        System.assert(NameToMHTMap.get('MHT-6').Current_Errors__c.contains('The Voltage Level Does Not Match'), 'The Voltage Level Does Not Match');
                                                                                                                                  
    }

}