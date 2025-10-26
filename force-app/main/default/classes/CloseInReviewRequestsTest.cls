@isTest
public class CloseInReviewRequestsTest {
    
    @testSetup
    static void makeData(){
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
         Account testAccount = TestDataFactory.createBusinessAccount('Supplier', 'TestAcc1', 'Test1', '234323456');
        insert testAccount;
        Contact testContact = TestDataFactory.createContact(testAccount.Id, '6437637');
        insert testContact;
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
        Id infoRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Information').getRecordTypeId();

        Power_of_Attorney__c powerOfAttorney = new Power_of_Attorney__c(
            Last_Date_to_Sign__c = Date.today().addDays(-2)
        );
        insert powerOfAttorney;

        Case testCase = new Case(
            Status = 'In Review',
            StatusReason__c = 'Contact Details Under Review',
            RecordTypeId = mobilityRecordTypeId,
            MaximumApprovalDealDate__c = Date.today().addDays(-2),
            ContactId = testContact.Id,
            AccountId = testAccount.Id,
            Comments__c = 'cs1'
        );
        
        Case testCase2 = new Case(
            Status = 'In Process',
            RecordTypeId = mobilityRecordTypeId,
            Power_of_Attorney__c = powerOfAttorney.Id,
            ContactId = testContact.Id,
            AccountId = testAccount.Id,
            EndDateforManualReevaluation__c = Date.today().addDays(-2),
            S3_Succeeded__c = false,
            Comments__c = 'cs3'
        );
        
        Case testCase3 = new Case(
            Status = 'In Review',
            RecordTypeId = InfoRecordTypeId,
            CreatedDate = Date.today().addDays(-51),
            ContactId = testContact.Id,
            AccountId = testAccount.Id,
            Comments__c = 'cs4'
        );
       	insert new List<Case>{testCase, testCase2, testCase3};
            
       	Request_Per_Meter__c testRPM = new Request_Per_Meter__c(
            Request__c = testCase3.Id,
            Status__c = 'In Review'
        );
        
       	insert new List<Request_Per_Meter__c>{testRPM};
        
    }

    @isTest  
    static void testBatch() {
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
               
        Test.startTest();
        Database.executeBatch(new CloseInReviewRequests_Batch(),200);
        Test.stopTest();
        
        Case testCase = [SELECT Id, Status, StatusReason__c FROM Case WHERE  Comments__c = 'cs1'];  
        Case testCase2 = [SELECT Id, Status, StatusReason__c FROM Case WHERE  Comments__c = 'cs3'];
        Case testCase3 = [SELECT Id, Status, StatusReason__c,Reject_Requests_In_Review__c FROM Case WHERE  Comments__c = 'cs4'];   

        System.assertEquals('Close', testCase.Status);
        System.assertEquals('Invalid Customer Details', testCase.StatusReason__c);
        System.assertEquals('Close', testCase2.Status);
        System.assertEquals('Rejected Due To Interface Non Answer', testCase2.StatusReason__c);

        Request_Per_Meter__c updatedRPM = [SELECT Id, Status__c, Status_Reason__c FROM Request_Per_Meter__c LIMIT 1];
        System.assertEquals('Rejected', updatedRPM.Status__c);
    }

    @isTest
    public static void testSchedulable() {

        String jobId = System.schedule(
            'CloseInReviewRequests_Batch', 
            '0 0 0 * * ?',              
             new CloseInReviewRequests_Batch()
        );
        System.assertNotEquals(null, jobId, 'Job ID should not be null');
    }
}