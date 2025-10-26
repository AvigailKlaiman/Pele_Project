@isTest
public with sharing class AccountTriggerHelperTest {

    @TestSetup
    static void setup(){
        Account acc1 = TestDataFactory.createBusinessAccount('Supplier', 'TestAcc1', 'Test1', '234323456');
        Account acc2 = TestDataFactory.createBusinessAccount('Supplier', 'TestAcc2', 'Test2', '234565476');
        Account acc3 = TestDataFactory.createBusinessAccount('Supplier', 'TestAcc3', 'Test3', '456544234');
        insert new List<Account>{acc1,acc2,acc3};
            
        Contact con = TestDataFactory.createContact(acc1.Id, '6437637');
        con.Noga_Username__c = 'noga@noemail.com';
        con.Portal_User__c = true;
    	insert con;
    }

    @isTest
    public static void makeAccountAsPartnerTest(){
        Account acct = TestDataFactory.createBusinessAccount('Supplier', 'TestAcc', 'Test', '454346543');
        insert acct;
        Account newAcct = [SELECT Id, IsPartner FROM Account LIMIT 1];
        System.assertEquals(newAcct.IsPartner, true);
    }


}