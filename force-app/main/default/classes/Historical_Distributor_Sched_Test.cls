@isTest
public with sharing class Historical_Distributor_Sched_Test { 
    
    @isTest
    static void testExecute() {
        Account acc1 = TestDataFactory.createAccount('Supplier', 'TestAccFirst1', 'TestAccLast1');
        acc1.ID_BN__c = 'S123456789';
        acc1.send_meter_data__c = false;
        insert acc1;
        
        Settlement__c settl = TestDataFactory.createSettlement('testSettlement');
        insert settl;

        Supplier_in_Settlement__c supp1 = TestDataFactory.createSupplierInSettlement('testSupp1', acc1.Id, settl.Id, 'IECIL');
        supp1.Status__c = 'Commercially Active';
        supp1.Hanam_ID__c = '123456';
        insert supp1;

        Case caseObj = new Case(
            Subject = 'Test Case ',
            CreatedDate = Date.today(),
            HistoricalDistributor__c = supp1.Id,
            HistoricalDistributorId__c = '123456',
            Supplier_in_Settlement__c = supp1.Id,
            Status = 'In Process'
        );
        insert caseObj;

        Request_Per_Meter__c rpm = new Request_Per_Meter__c(
            Request__c = caseObj.Id,
            Short_Number__c = '12345678'
        );
        insert rpm;

        // Schedule the job
        Test.startTest();
        String cronExp = '0 0 0 1 1 ?'; // Schedule to run on January 1st at 12:00 AM
        System.schedule('Test Historical Distributor Scheduler', cronExp, new Historical_Distributor_Sched());
        Test.stopTest();

        // Verify the changes
        List<Account> updatedSupplierList = [
            SELECT Id, Related_Meters_Short_Num__c, send_meter_data__c
            FROM Account
        ];
        System.assertEquals(1, updatedSupplierList.size());

        for (Account acc : updatedSupplierList) {
            System.debug('sis.Related_Meters_Short_Num__c ---> ' + acc.Related_Meters_Short_Num__c);
            System.assertEquals('12345678', acc.Related_Meters_Short_Num__c);
            //System.assertEquals(true, sis.send_meter_data__c);
        }
    }
}